# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Weather/weather_director.gd
class_name WeatherDirector
extends Node

signal weather_changed(weather: StringName)

const ORDER: Array[StringName] = [&"clear", &"cloudy", &"drizzle", &"rain", &"storm"]
const LABELS := {&"clear": "Clear", &"cloudy": "Cloudy", &"drizzle": "Drizzle", &"rain": "Rain", &"storm": "Storm"}
const WEATHERS := {
	&"clear": {"grey": 0.0, "rain": 0.0, "cover": 0.0, "shade": 0.0, "cirrus": 0.0, "glow": 1.0, "wind": 1.0, "sun": 1.0},
	&"cloudy": {"grey": 0.3, "rain": 0.0, "cover": 0.18, "shade": 0.15, "cirrus": 0.2, "glow": 0.6, "wind": 1.3, "sun": 0.72},
	&"drizzle": {"grey": 0.5, "rain": 0.35, "cover": 0.22, "shade": 0.22, "cirrus": 0.3, "glow": 0.45, "wind": 1.2, "sun": 0.58},
	&"rain": {"grey": 0.72, "rain": 0.75, "cover": 0.28, "shade": 0.3, "cirrus": 0.35, "glow": 0.3, "wind": 1.7, "sun": 0.45},
	&"storm": {"grey": 0.9, "rain": 1.0, "cover": 0.34, "shade": 0.42, "cirrus": 0.4, "glow": 0.18, "wind": 2.8, "sun": 0.32},
}
const NEXT := {
	&"clear": {&"clear": 2.0, &"cloudy": 3.0, &"drizzle": 1.0},
	&"cloudy": {&"clear": 2.5, &"drizzle": 2.0, &"rain": 1.2},
	&"drizzle": {&"cloudy": 2.0, &"rain": 2.0, &"clear": 1.0},
	&"rain": {&"drizzle": 2.0, &"storm": 1.2, &"cloudy": 1.5},
	&"storm": {&"rain": 3.0, &"drizzle": 1.0},
}
const ADD_PARAMS := {"cumulus_coverage": "cover", "cumulus_shade": "shade", "cirrus_strength": "cirrus"}
const DIM_PARAMS: Array[String] = ["star_brightness", "milky_way_strength", "sun_bloom_strength", "god_rays_strength", "sparkle_brightness", "moon_bloom_strength", "aurora_strength", "horizon_bands_strength", "light_reflection_strength", "airglow_strength", "star_trail_brightness", "star_trail_glow", "cloud_rim_night_strength"]
const SOFT_DIM_PARAMS: Array[String] = ["cumulus_silver", "cumulus_top_rim"]
const SKY_COLORS: Array[String] = ["zenith", "upper", "mid", "lower", "horizon", "below_near", "below_far"]
const SKY_PHASES: Array[String] = ["dawn", "noon", "dusk", "night", "deep_night"]
const CLOUD_LIT: Array[String] = ["cloud_lit_day", "cloud_lit_twilight", "cloud_lit_night", "cumulus_lit_day"]
const CLOUD_SHADE: Array[String] = ["cloud_shade_day", "cloud_shade_twilight", "cloud_shade_night", "cumulus_shade_day"]
const BAND_COLORS: Array[String] = ["band_color_1", "band_color_2", "band_color_3", "band_color_4", "sun_color_core", "sun_color_inner", "sun_color_mid", "sun_color_outer", "cloud_rim_night", "cloud_night_glow"]

@export var automatic: bool = true
@export var start_weather: StringName = &"clear"
@export var transition_seconds: float = 45.0
@export var hold_phases_min: float = 0.6
@export var hold_phases_max: float = 1.4
@export var lightning_every_min: float = 5.0
@export var lightning_every_max: float = 16.0
@export var overcast_tint: Color = Color(0.9, 0.88, 1.0)
@export var overcast_desaturate: float = 0.8
@export var overcast_darken: float = 0.5
@export var cloud_grey: Color = Color(0.66, 0.65, 0.75)
@export var cloud_grey_shade: Color = Color(0.32, 0.31, 0.43)

var weather: StringName = &"clear"
var _from: Dictionary = {}
var _to: Dictionary = {}
var _blend: float = 1.0
var _hold: float = 0.0
var _sky_mat: ShaderMaterial
var _sky_base: Dictionary = {}
var _color_base: Dictionary = {}
var _grey_applied: float = -1.0
var _rain_nodes: Array = []
var _rain_wind: Dictionary = {}
var _scan: float = 0.0
var _next_flash: float = 8.0
var _flash: OmniLight3D
var _flash_t: float = -1.0
var _suspended_by: Node = null

static var current: WeatherDirector


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	weather = start_weather if WEATHERS.has(start_weather) else &"clear"
	_from = WEATHERS[weather].duplicate()
	_to = _from.duplicate()
	_hold = _hold_seconds()


func label(w: StringName = weather) -> String:
	return tr(String(LABELS.get(w, String(w))))


func set_automatic(on: bool) -> void:
	automatic = on
	_hold = _hold_seconds()


func suspend(who: Node) -> void:
	_suspended_by = who
	if SkyTimeManager.current:
		SkyTimeManager.current.clear_weather_overrides()
	if _sky_mat:
		_restore_sky()
	_sky_mat = null
	_sky_base.clear()
	_color_base.clear()
	_rain_nodes.clear()
	if _flash and is_instance_valid(_flash):
		_flash.visible = false
	_flash_t = -1.0


func resume(who: Node) -> void:
	if _suspended_by == who:
		_suspended_by = null
		_scan = 0.0


func is_suspended() -> bool:
	return _suspended_by != null and is_instance_valid(_suspended_by)


func force(w: StringName, instant: bool = false) -> void:
	if not WEATHERS.has(w):
		return
	automatic = false
	_go(w)
	if instant:
		_blend = 1.0


func values() -> Dictionary:
	var out := {}
	var t: float = smoothstep(0.0, 1.0, _blend)
	for k: String in _to:
		out[k] = lerpf(float(_from.get(k, 0.0)), float(_to[k]), t)
	return out


func _go(w: StringName) -> void:
	_from = values()
	_to = WEATHERS[w].duplicate()
	_blend = 0.0
	if w != weather:
		weather = w
		weather_changed.emit(weather)
	_hold = _hold_seconds()


func _hold_seconds() -> float:
	var minutes: float = SkyTimeManager.current.minutes_per_phase if SkyTimeManager.current else 10.0
	return maxf(minutes, 1.0) * 60.0 * randf_range(hold_phases_min, hold_phases_max)


func _roll() -> StringName:
	var options: Dictionary = NEXT[weather]
	var total: float = 0.0
	for k: StringName in options:
		total += float(options[k])
	var r: float = randf() * total
	for k: StringName in options:
		r -= float(options[k])
		if r <= 0.0:
			return k
	return weather


func _process(delta: float) -> void:
	if is_suspended():
		return
	if automatic:
		_hold -= delta
		if _hold <= 0.0:
			_go(_roll())
	_blend = minf(_blend + delta / maxf(transition_seconds, 0.01), 1.0)
	var now: Dictionary = values()
	var sky := SkyTimeManager.current
	if sky:
		sky.set_weather_override("rain_intensity", float(now["rain"]))
		sky.set_weather_override("sun_dim", float(now.get("sun", 1.0)))
		sky.set_weather_override("sky_grey", float(now.get("grey", 0.0)))
	_scan -= delta
	if _scan <= 0.0:
		_scan = 2.0
		_find_targets()
	_drive_sky(now)
	_drive_wind(now)
	_drive_lightning(delta, now)


func _find_targets() -> void:
	var env: Environment = null
	var vp := get_viewport()
	if vp and vp.world_3d:
		env = vp.world_3d.environment
	if env == null:
		for n: Node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
			env = (n as WorldEnvironment).environment
			break
	var mat: ShaderMaterial = null
	if env and env.sky and env.sky.sky_material is ShaderMaterial:
		mat = env.sky.sky_material
	if mat != _sky_mat:
		if _sky_mat:
			_restore_sky()
		_sky_mat = mat
		_sky_base.clear()
		_color_base.clear()
		_grey_applied = -1.0
		if _sky_mat:
			for p: String in ADD_PARAMS:
				_keep_base(p)
			for p: String in DIM_PARAMS + SOFT_DIM_PARAMS:
				_keep_base(p)
			for p: String in _color_params():
				_keep_color(p)
	_rain_nodes.clear()
	for n: Node in get_tree().get_nodes_in_group(&"landscape_listeners"):
		var sc: Script = n.get_script()
		if sc and sc.get_global_name() == &"LandscapeRain":
			_rain_nodes.append(n)


func _keep_base(p: String) -> void:
	var v: Variant = _sky_mat.get_shader_parameter(p)
	if v is float or v is int:
		_sky_base[p] = float(v)


func _color_params() -> Array[String]:
	var out: Array[String] = []
	for ph: String in SKY_PHASES:
		for c: String in SKY_COLORS:
			out.append("%s_%s" % [ph, c])
	out.append_array(CLOUD_LIT)
	out.append_array(CLOUD_SHADE)
	out.append_array(BAND_COLORS)
	return out


func _keep_color(p: String) -> void:
	var v: Variant = _sky_mat.get_shader_parameter(p)
	if v == null and _sky_mat.shader:
		v = RenderingServer.shader_get_parameter_default(_sky_mat.shader.get_rid(), p)
	if v is Color:
		_color_base[p] = v
	elif v is Vector3:
		_color_base[p] = Color((v as Vector3).x, (v as Vector3).y, (v as Vector3).z)


func _restore_sky() -> void:
	for p: String in _sky_base:
		_sky_mat.set_shader_parameter(p, _sky_base[p])
	for p: String in _color_base:
		_sky_mat.set_shader_parameter(p, _color_base[p])


func _drive_sky(now: Dictionary) -> void:
	if _sky_mat == null:
		return
	for p: String in ADD_PARAMS:
		if _sky_base.has(p):
			_sky_mat.set_shader_parameter(p, clampf(float(_sky_base[p]) + float(now[ADD_PARAMS[p]]), 0.0, 1.0))
	for p: String in DIM_PARAMS:
		if _sky_base.has(p):
			_sky_mat.set_shader_parameter(p, float(_sky_base[p]) * float(now["glow"]))
	for p: String in SOFT_DIM_PARAMS:
		if _sky_base.has(p):
			_sky_mat.set_shader_parameter(p, float(_sky_base[p]) * lerpf(1.0, float(now["glow"]), 0.7))
	var grey: float = float(now.get("grey", 0.0))
	if absf(grey - _grey_applied) > 0.002:
		_grey_applied = grey
		_overcast(grey)


func _overcast(k: float) -> void:
	for p: String in _color_base:
		var c: Color = _color_base[p]
		var lum: float = c.r * 0.299 + c.g * 0.587 + c.b * 0.114
		var out: Color
		if p in CLOUD_LIT:
			out = c.lerp(cloud_grey * maxf(lum, 0.35), 0.85 * k)
		elif p in CLOUD_SHADE:
			out = c.lerp(cloud_grey_shade * maxf(lum, 0.35), 0.85 * k)
		else:
			out = c.lerp(Color(lum, lum, lum) * overcast_tint, overcast_desaturate * k) * (1.0 - overcast_darken * k)
		out.a = c.a
		_sky_mat.set_shader_parameter(p, out)


func _drive_wind(now: Dictionary) -> void:
	for item: Variant in _rain_nodes:
		if not is_instance_valid(item):
			continue
		var n := item as Node
		var m: ShaderMaterial = n.get(&"material")
		if m == null:
			continue
		if not _rain_wind.has(m):
			var w: Variant = m.get_shader_parameter(&"wind")
			_rain_wind[m] = w if w is Vector2 else Vector2(1.2, 0.4)
		m.set_shader_parameter(&"wind", (_rain_wind[m] as Vector2) * float(now["wind"]))


func _drive_lightning(delta: float, now: Dictionary) -> void:
	if _flash_t >= 0.0:
		_flash_t += delta
		var k: float = _flash_t / 0.55
		if k >= 1.0:
			_flash_t = -1.0
			_flash.visible = false
		else:
			var flicker: float = maxf(1.0 - absf(k - 0.08) / 0.08, 0.0) + 0.7 * maxf(1.0 - absf(k - 0.32) / 0.1, 0.0) + 0.25 * (1.0 - k)
			_flash.light_energy = 9.0 * flicker
		return
	var storm: float = smoothstep(0.85, 1.0, float(now["rain"])) * smoothstep(1.8, 2.6, float(now["wind"]))
	if storm <= 0.01:
		return
	_next_flash -= delta * storm
	if _next_flash > 0.0:
		return
	_next_flash = randf_range(lightning_every_min, lightning_every_max)
	var cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() else null
	if cam == null:
		return
	if _flash == null or not is_instance_valid(_flash):
		_flash = OmniLight3D.new()
		_flash.omni_range = 160.0
		_flash.omni_attenuation = 0.4
		_flash.shadow_enabled = false
		_flash.light_specular = 0.2
		get_tree().root.add_child(_flash)
	var a: float = randf() * TAU
	_flash.global_position = cam.global_position + Vector3(cos(a) * 45.0, 38.0, sin(a) * 45.0)
	var top: Color = SkyTimeManager.current.current_sky_top if SkyTimeManager.current else Color(0.7, 0.6, 1.0)
	_flash.light_color = top.lerp(Color(0.92, 0.86, 1.0), 0.7)
	_flash.visible = true
	_flash_t = 0.0
