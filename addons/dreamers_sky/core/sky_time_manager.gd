# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/SkyTime/SkyTimeManager.gd
@tool
class_name SkyTimeManager
extends Node

signal phase_changed(phase_name: String, subphase_name: String)
signal subphase_changed(phase_name: String, subphase_name: String)
signal milestone_reached(milestone_name: String)
signal day_completed(day_count: int)
signal time_changed(day_time: float)
signal hour_changed(hour: int)

const GROUP := &"sky_time"

static var current: SkyTimeManager

@export var default_preset: SkyPreset:
	set(val):
		default_preset = val
		if Engine.is_editor_hint() and default_preset:
			apply_preset_instant(default_preset)

@export_range(0.0, 1.0) var start_time: float = 0.0:
	set(val):
		start_time = val
		if _fsm and not time_flowing:
			_fsm.set_from_day_time(start_time)
		_dirty = true

@export var time_flowing: bool = false:
	set(val):
		time_flowing = val
		_dirty = true

@export var time_scale: float = 1.0:
	set(val):
		time_scale = val
		_dirty = true

@export var flow_in_game: bool = true
@export_range(0.0, 120.0, 0.5) var minutes_per_phase: float = 10.0
@export var materials: Array[ShaderMaterial] = []:
	set(val):
		materials = val
		_dirty = true

@export var preview_in_editor: bool = true:
	set(val):
		preview_in_editor = val
		_dirty = true

@export_group("Sun Path")
@export_range(-180.0, 180.0) var sun_azimuth_degrees: float = 0.0:
	set(val):
		sun_azimuth_degrees = val
		_dirty = true

@export_range(0.0, 89.0) var latitude_degrees: float = 32.0:
	set(val):
		latitude_degrees = val
		_dirty = true

@export_range(-23.5, 23.5) var sun_declination_degrees: float = 0.0:
	set(val):
		sun_declination_degrees = val
		_dirty = true

@export_group("Cloud Shadows")
@export_range(0.0, 1.0) var cloud_shadow_strength: float = 0.35
@export_range(0.001, 0.1) var cloud_shadow_scale: float = 0.012
@export_range(0.0, 10.0) var cloud_shadow_speed: float = 2.5
@export_range(0.0, 1.0) var cloud_shadow_coverage: float = 0.42

@export_group("Star Rotation")
@export_range(0.0, 10.0) var star_trail_exposure: float = 2.5:
	set(val):
		star_trail_exposure = val
		_dirty = true

@export_range(0.0, 0.2) var star_trail_min_arc: float = 0.006
@export_range(0.01, 1.0) var star_trail_full_arc: float = 0.08

@export_group("Star Trail Carousel")
@export_range(0.0, 1.0) var trail_angular_speed: float = 0.015:
	set(val):
		trail_angular_speed = val
		_dirty = true

@export_range(0.5, 3.0) var trail_speed_curve: float = 1.3:
	set(val):
		trail_speed_curve = val
		_dirty = true

@export_range(0.5, 12.0) var trail_speed_max: float = 6.0:
	set(val):
		trail_speed_max = val
		_dirty = true

@export_range(0.0, 1.0) var trail_max_intensity: float = 1.0:
	set(val):
		trail_max_intensity = val
		_dirty = true

@export_range(1.0, 60.0) var trail_streak_min_scale: float = 3.0:
	set(val):
		trail_streak_min_scale = maxf(val, 1.0)
		_dirty = true

var active_preset: SkyPreset

var current_dawn_duration: float = 5400.0
var current_noon_duration: float = 5400.0
var current_dusk_duration: float = 5400.0
var current_night_duration: float = 5400.0
var current_deep_night_duration: float = 5400.0

var current_sky_top_dawn: Color = Color(0.65, 0.55, 0.85)
var current_sky_horizon_dawn: Color = Color(1.00, 0.78, 0.72)
var current_sun_color_dawn: Color = Color(1.00, 0.82, 0.68)

var current_sky_top_noon: Color = Color(0.32, 0.62, 0.92)
var current_sky_horizon_noon: Color = Color(0.85, 0.93, 1.00)
var current_sun_color_noon: Color = Color(1.00, 0.97, 0.90)

var current_sky_top_dusk: Color = Color(0.45, 0.30, 0.65)
var current_sky_horizon_dusk: Color = Color(1.00, 0.58, 0.55)
var current_sun_color_dusk: Color = Color(1.00, 0.55, 0.40)

var current_sky_top_night: Color = Color(0.04, 0.10, 0.34)
var current_sky_horizon_night: Color = Color(0.20, 0.46, 0.92)
var current_sun_color_night: Color = Color(0.55, 0.75, 1.00)

var current_sky_top_deep_night: Color = Color(0.02, 0.05, 0.22)
var current_sky_horizon_deep_night: Color = Color(0.12, 0.33, 0.78)
var current_sun_color_deep_night: Color = Color(0.40, 0.50, 0.95)

var current_sky_contribution: float = 0.0
var current_desaturate: float = 0.35
var current_horizon_bias: float = 0.5
var current_ambient_energy_day: float = 1.0
var current_ambient_energy_night: float = 0.4

var current_sun_dir: Vector3 = Vector3(0.0, 1.0, 0.0)
var current_moon_dir: Vector3 = Vector3(0.0, -1.0, 0.0)
var current_sun_color: Color = Color(1, 1, 1, 1)
var current_sky_top: Color = Color(0.3, 0.6, 0.9, 1.0)
var current_sky_horizon: Color = Color(0.8, 0.9, 1.0, 1.0)
var current_night_strength: float = 0.0
var current_trail_angle: float = 0.0
var current_trail_active: float = 0.0
var current_deep_night_weight: float = 0.0
var current_meteor_intensity: float = 0.3
var day_time: float = 0.0

var weather_overrides: Dictionary = {}

var current_hour: float = 6.0
var _last_hour: int = -1
var _fsm: SkyPhaseStateMachine = null
var _proxy_for: SkyTimeManager = null
var _bound: Array[ShaderMaterial] = []
var _uniform_cache: Dictionary = {}
var _globals: Dictionary = {}
var _light_owner: Node = null
var current_star_angle: float = 0.0
var current_star_axis: Vector3 = Vector3.UP
var current_star_arc: float = 0.0
var _prev_star_angle: float = 0.0
var _star_spin: float = 0.0
var _has_prev_star: bool = false
var _dirty: bool = true
var _editor_last_usec: int = 0

var _target_preset: SkyPreset
var _transition_duration: float = 0.0
var _transition_time: float = 0.0
var _is_transitioning: bool = false

var _transition_start_dawn_duration: float
var _transition_start_noon_duration: float
var _transition_start_dusk_duration: float
var _transition_start_night_duration: float
var _transition_start_deep_night_duration: float

var _transition_start_sky_top_dawn: Color
var _transition_start_sky_horizon_dawn: Color
var _transition_start_sun_color_dawn: Color

var _transition_start_sky_top_noon: Color
var _transition_start_sky_horizon_noon: Color
var _transition_start_sun_color_noon: Color

var _transition_start_sky_top_dusk: Color
var _transition_start_sky_horizon_dusk: Color
var _transition_start_sun_color_dusk: Color

var _transition_start_sky_top_night: Color
var _transition_start_sky_horizon_night: Color
var _transition_start_sun_color_night: Color

var _transition_start_sky_top_deep_night: Color
var _transition_start_sky_horizon_deep_night: Color
var _transition_start_sun_color_deep_night: Color

var _transition_start_sky_contribution: float
var _transition_start_desaturate: float
var _transition_start_horizon_bias: float
var _transition_start_ambient_energy_day: float
var _transition_start_ambient_energy_night: float


func _enter_tree() -> void:
	_refresh_globals()
	if Engine.is_editor_hint() and not ProjectSettings.settings_changed.is_connected(_refresh_globals):
		ProjectSettings.settings_changed.connect(_refresh_globals)
	_fsm = SkyPhaseStateMachine.new()
	if default_preset:
		apply_preset_instant(default_preset)
	else:
		_fsm.set_phase_durations([
			current_dawn_duration,
			current_noon_duration,
			current_dusk_duration,
			current_night_duration,
			current_deep_night_duration
		])
	_fsm.set_from_day_time(start_time)

	if Engine.is_editor_hint():
		var st := get_tree()
		if st and not st.process_frame.is_connected(_editor_tick):
			st.process_frame.connect(_editor_tick)
		_editor_last_usec = Time.get_ticks_usec()


func _exit_tree() -> void:
	if current == self:
		current = null
	if ProjectSettings.settings_changed.is_connected(_refresh_globals):
		ProjectSettings.settings_changed.disconnect(_refresh_globals)
	if Engine.is_editor_hint():
		var st := get_tree()
		if st and st.process_frame.is_connected(_editor_tick):
			st.process_frame.disconnect(_editor_tick)


func _ready() -> void:
	var main := _main_manager()
	if main:
		_proxy_for = main
		set_process(false)
		_forward_config()
		return
	add_to_group(GROUP)
	current = self
	if flow_in_game and not Engine.is_editor_hint():
		time_flowing = true
	_dirty = true
	_publish_all(0.0)


func _phase_pace() -> float:
	if minutes_per_phase <= 0.0 or Engine.is_editor_hint() or _fsm == null:
		return 1.0
	var total: float = 0.0
	for d: float in _fsm.phase_durations:
		total += d
	return total / float(maxi(_fsm.phase_durations.size(), 1)) / (minutes_per_phase * 60.0)


func _main_manager() -> SkyTimeManager:
	if not is_inside_tree():
		return null
	var main := get_tree().get_first_node_in_group(GROUP) as SkyTimeManager
	if main == null or main == self:
		return null
	return main


func is_proxy() -> bool:
	return _proxy_for != null


func hand_light_to(who: Node) -> void:
	if _proxy_for:
		_proxy_for.hand_light_to(who)
		return
	_light_owner = who


func take_light_back(who: Node) -> void:
	if _proxy_for:
		_proxy_for.take_light_back(who)
		return
	if _light_owner == who:
		_light_owner = null
		_dirty = true
		_publish_all(0.0)


func has_light_owner() -> bool:
	return _light_owner != null and is_instance_valid(_light_owner)


func get_phase_weights5() -> Array[float]:
	if _fsm == null:
		var noon: Array[float] = [0.0, 1.0, 0.0, 0.0, 0.0]
		return noon
	return _fsm.get_phase_weights()


func _forward_config() -> void:
	if _proxy_for == null or not is_instance_valid(_proxy_for):
		return
	_proxy_for.configure_from(self)


func configure_from(source: SkyTimeManager) -> void:
	for m: ShaderMaterial in source.materials:
		bind_material(m)
	if source.default_preset:
		apply_preset_instant(source.default_preset)
	trail_angular_speed = source.trail_angular_speed
	trail_speed_curve = source.trail_speed_curve
	trail_speed_max = source.trail_speed_max
	trail_max_intensity = source.trail_max_intensity
	trail_streak_min_scale = source.trail_streak_min_scale
	sun_azimuth_degrees = source.sun_azimuth_degrees
	latitude_degrees = source.latitude_degrees
	sun_declination_degrees = source.sun_declination_degrees
	star_trail_exposure = source.star_trail_exposure
	time_scale = source.time_scale
	time_flowing = source.time_flowing
	start_time = source.start_time
	if _fsm:
		_fsm.set_from_day_time(start_time)
	_dirty = true
	_publish_all(0.0)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _proxy_for:
		return
	if _is_transitioning:
		_update_transition(delta)
	if time_flowing:
		_update_time(delta)
	elif _dirty:
		_publish_all(0.0)


func _editor_tick() -> void:
	if not Engine.is_editor_hint():
		return

	var now: int = Time.get_ticks_usec()
	var delta: float = float(now - _editor_last_usec) / 1_000_000.0
	_editor_last_usec = now
	delta = clampf(delta, 0.0, 0.1)

	if _proxy_for:
		if _dirty:
			_dirty = false
			_forward_config()
		return

	if not preview_in_editor:
		if _dirty:
			_publish_all(0.0)
		return

	if _is_transitioning:
		_update_transition(delta)
	if time_flowing:
		_update_time(delta)
	elif _dirty:
		_publish_all(0.0)


func apply_preset_instant(preset: SkyPreset) -> void:
	if not preset:
		return
	active_preset = preset
	current_dawn_duration = preset.dawn_duration
	current_noon_duration = preset.noon_duration
	current_dusk_duration = preset.dusk_duration
	current_night_duration = preset.night_duration
	current_deep_night_duration = preset.deep_night_duration

	current_sky_top_dawn = preset.sky_top_dawn
	current_sky_horizon_dawn = preset.sky_horizon_dawn
	current_sun_color_dawn = preset.sun_color_dawn

	current_sky_top_noon = preset.sky_top_noon
	current_sky_horizon_noon = preset.sky_horizon_noon
	current_sun_color_noon = preset.sun_color_noon

	current_sky_top_dusk = preset.sky_top_dusk
	current_sky_horizon_dusk = preset.sky_horizon_dusk
	current_sun_color_dusk = preset.sun_color_dusk

	current_sky_top_night = preset.sky_top_night
	current_sky_horizon_night = preset.sky_horizon_night
	current_sun_color_night = preset.sun_color_night

	current_sky_top_deep_night = preset.sky_top_deep_night
	current_sky_horizon_deep_night = preset.sky_horizon_deep_night
	current_sun_color_deep_night = preset.sun_color_deep_night

	current_sky_contribution = preset.sky_contribution
	current_desaturate = preset.desaturate
	current_horizon_bias = preset.horizon_bias
	current_ambient_energy_day = preset.ambient_energy_day
	current_ambient_energy_night = preset.ambient_energy_night

	if _fsm:
		_fsm.set_phase_durations([
			current_dawn_duration,
			current_noon_duration,
			current_dusk_duration,
			current_night_duration,
			current_deep_night_duration
		])
	_dirty = true


func transition_to_preset(preset: SkyPreset, duration: float) -> void:
	if not preset:
		return
	if duration <= 0.0:
		apply_preset_instant(preset)
		return

	_target_preset = preset
	_transition_duration = duration
	_transition_time = 0.0
	_is_transitioning = true

	_transition_start_dawn_duration = current_dawn_duration
	_transition_start_noon_duration = current_noon_duration
	_transition_start_dusk_duration = current_dusk_duration
	_transition_start_night_duration = current_night_duration
	_transition_start_deep_night_duration = current_deep_night_duration

	_transition_start_sky_top_dawn = current_sky_top_dawn
	_transition_start_sky_horizon_dawn = current_sky_horizon_dawn
	_transition_start_sun_color_dawn = current_sun_color_dawn

	_transition_start_sky_top_noon = current_sky_top_noon
	_transition_start_sky_horizon_noon = current_sky_horizon_noon
	_transition_start_sun_color_noon = current_sun_color_noon

	_transition_start_sky_top_dusk = current_sky_top_dusk
	_transition_start_sky_horizon_dusk = current_sky_horizon_dusk
	_transition_start_sun_color_dusk = current_sun_color_dusk

	_transition_start_sky_top_night = current_sky_top_night
	_transition_start_sky_horizon_night = current_sky_horizon_night
	_transition_start_sun_color_night = current_sun_color_night

	_transition_start_sky_top_deep_night = current_sky_top_deep_night
	_transition_start_sky_horizon_deep_night = current_sky_horizon_deep_night
	_transition_start_sun_color_deep_night = current_sun_color_deep_night

	_transition_start_sky_contribution = current_sky_contribution
	_transition_start_desaturate = current_desaturate
	_transition_start_horizon_bias = current_horizon_bias
	_transition_start_ambient_energy_day = current_ambient_energy_day
	_transition_start_ambient_energy_night = current_ambient_energy_night


func _update_transition(delta: float) -> void:
	if not _is_transitioning or not _target_preset:
		return

	_transition_time += delta
	var t := clampf(_transition_time / _transition_duration, 0.0, 1.0)

	current_dawn_duration = lerpf(_transition_start_dawn_duration, _target_preset.dawn_duration, t)
	current_noon_duration = lerpf(_transition_start_noon_duration, _target_preset.noon_duration, t)
	current_dusk_duration = lerpf(_transition_start_dusk_duration, _target_preset.dusk_duration, t)
	current_night_duration = lerpf(_transition_start_night_duration, _target_preset.night_duration, t)
	current_deep_night_duration = lerpf(_transition_start_deep_night_duration, _target_preset.deep_night_duration, t)

	current_sky_top_dawn = _transition_start_sky_top_dawn.lerp(_target_preset.sky_top_dawn, t)
	current_sky_horizon_dawn = _transition_start_sky_horizon_dawn.lerp(_target_preset.sky_horizon_dawn, t)
	current_sun_color_dawn = _transition_start_sun_color_dawn.lerp(_target_preset.sun_color_dawn, t)

	current_sky_top_noon = _transition_start_sky_top_noon.lerp(_target_preset.sky_top_noon, t)
	current_sky_horizon_noon = _transition_start_sky_horizon_noon.lerp(_target_preset.sky_horizon_noon, t)
	current_sun_color_noon = _transition_start_sun_color_noon.lerp(_target_preset.sun_color_noon, t)

	current_sky_top_dusk = _transition_start_sky_top_dusk.lerp(_target_preset.sky_top_dusk, t)
	current_sky_horizon_dusk = _transition_start_sky_horizon_dusk.lerp(_target_preset.sky_horizon_dusk, t)
	current_sun_color_dusk = _transition_start_sun_color_dusk.lerp(_target_preset.sun_color_dusk, t)

	current_sky_top_night = _transition_start_sky_top_night.lerp(_target_preset.sky_top_night, t)
	current_sky_horizon_night = _transition_start_sky_horizon_night.lerp(_target_preset.sky_horizon_night, t)
	current_sun_color_night = _transition_start_sun_color_night.lerp(_target_preset.sun_color_night, t)

	current_sky_top_deep_night = _transition_start_sky_top_deep_night.lerp(_target_preset.sky_top_deep_night, t)
	current_sky_horizon_deep_night = _transition_start_sky_horizon_deep_night.lerp(_target_preset.sky_horizon_deep_night, t)
	current_sun_color_deep_night = _transition_start_sun_color_deep_night.lerp(_target_preset.sun_color_deep_night, t)

	current_sky_contribution = lerpf(_transition_start_sky_contribution, _target_preset.sky_contribution, t)
	current_desaturate = lerpf(_transition_start_desaturate, _target_preset.desaturate, t)
	current_horizon_bias = lerpf(_transition_start_horizon_bias, _target_preset.horizon_bias, t)
	current_ambient_energy_day = lerpf(_transition_start_ambient_energy_day, _target_preset.ambient_energy_day, t)
	current_ambient_energy_night = lerpf(_transition_start_ambient_energy_night, _target_preset.ambient_energy_night, t)

	if _fsm:
		_fsm.set_phase_durations([
			current_dawn_duration,
			current_noon_duration,
			current_dusk_duration,
			current_night_duration,
			current_deep_night_duration
		])

	if t >= 1.0:
		active_preset = _target_preset
		_is_transitioning = false
		_target_preset = null

	_dirty = true


func set_weather_override(parameter_name: String, value: Variant) -> void:
	weather_overrides[parameter_name] = value
	_dirty = true


func clear_weather_overrides() -> void:
	weather_overrides.clear()
	_dirty = true


func get_weather_value(parameter_name: String, default_value: Variant) -> Variant:
	if weather_overrides.has(parameter_name):
		return weather_overrides[parameter_name]
	return default_value


func _update_time(delta: float) -> void:
	var prev_day: int = _fsm.current_day
	var triggered: Array[String] = _fsm.advance(delta * time_scale * _phase_pace())

	day_time = _fsm.get_day_time()
	_publish_all(delta)
	_emit_state_signals(triggered)

	if _fsm.current_day != prev_day:
		day_completed.emit(_fsm.current_day)

	time_changed.emit(day_time)


func _emit_state_signals(triggered: Array[String]) -> void:
	var t: Array[bool] = _fsm.consume_transitions()
	var phase_changed_now: bool = t[0]
	var sub_changed_now: bool = t[1]

	if phase_changed_now:
		phase_changed.emit(_fsm.current_phase_name(), _fsm.current_subphase_name())
	if sub_changed_now:
		subphase_changed.emit(_fsm.current_phase_name(), _fsm.current_subphase_name())

	for ms in triggered:
		milestone_reached.emit(ms)


func _phase_weights_v4() -> Vector4:
	var w5: Array[float] = _fsm.get_phase_weights()
	var night_combined: float = w5[3] + w5[4]
	return Vector4(w5[0], w5[1], w5[2], night_combined)


func _blend_color5(w5: Array[float], a: Color, b: Color, c: Color, d: Color, e: Color) -> Color:
	return a * w5[0] + b * w5[1] + c * w5[2] + d * w5[3] + e * w5[4]


func _update_star_rotation(delta: float, sun_angle: float) -> void:
	var day: int = _fsm.current_day if _fsm else 0
	var angle: float = deg_to_rad(sun_angle) + float(day) * TAU / 365.25
	if _has_prev_star and delta > 0.0:
		var step: float = wrapf(angle - _prev_star_angle, -PI, PI)
		_star_spin = lerpf(_star_spin, absf(step) / delta, 1.0 - exp(-6.0 * delta))
	elif not time_flowing:
		_star_spin = 0.0
	_prev_star_angle = angle
	_has_prev_star = true
	current_star_angle = fposmod(angle, TAU)
	current_star_arc = clampf(_star_spin * star_trail_exposure, 0.0, TAU * 0.9)


func _sun_keys() -> Array[Vector2]:
	var d: Array[float] = _fsm.phase_durations
	var total: float = maxf(_fsm.total_cycle_seconds, 0.001)
	var centers: Array[float] = []
	var acc: float = 0.0
	for x in d:
		centers.append((acc + x * 0.5) / total)
		acc += x
	return [Vector2(centers[0], 0.0), Vector2(centers[1], 90.0), Vector2(centers[2], 180.0), Vector2(centers[4], 270.0)]


func sun_angle_for(t: float) -> float:
	var keys := _sun_keys()
	for i in range(keys.size()):
		var a: Vector2 = keys[i]
		var b: Vector2 = keys[(i + 1) % keys.size()]
		var bt: float = b.x if b.x > a.x else b.x + 1.0
		var tt: float = t if t >= a.x else t + 1.0
		if tt >= a.x and tt <= bt:
			var ang_b: float = b.y if b.y > a.y else b.y + 360.0
			return fposmod(lerpf(a.y, ang_b, (tt - a.x) / maxf(bt - a.x, 0.0001)), 360.0)
	return 0.0


func day_time_for_angle(angle: float) -> float:
	var keys := _sun_keys()
	var target: float = fposmod(angle, 360.0)
	for i in range(keys.size()):
		var a: Vector2 = keys[i]
		var b: Vector2 = keys[(i + 1) % keys.size()]
		var ang_b: float = b.y if b.y > a.y else b.y + 360.0
		var tg: float = target if target >= a.y else target + 360.0
		if tg >= a.y and tg <= ang_b:
			var bt: float = b.x if b.x > a.x else b.x + 1.0
			return fposmod(lerpf(a.x, bt, (tg - a.y) / maxf(ang_b - a.y, 0.0001)), 1.0)
	return 0.0


func celestial_pole() -> Vector3:
	var lat: float = deg_to_rad(latitude_degrees)
	return Vector3(0.0, sin(lat), -cos(lat)).rotated(Vector3.UP, deg_to_rad(sun_azimuth_degrees)).normalized()


func _compute_celestial_dirs(delta: float = 0.0) -> void:
	var angle: float = sun_angle_for(day_time)
	var pole: Vector3 = celestial_pole()
	var east: Vector3 = Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(sun_azimuth_degrees))
	var dec: float = deg_to_rad(sun_declination_degrees)
	var start: Vector3 = (east * cos(dec) + pole * sin(dec)).normalized()
	current_sun_dir = start.rotated(pole, -deg_to_rad(angle)).normalized()
	current_moon_dir = -current_sun_dir
	current_star_axis = -pole
	_update_star_rotation(delta, angle)
	current_hour = fposmod(6.0 + angle / 15.0, 24.0)
	var h: int = int(current_hour)
	if h != _last_hour:
		_last_hour = h
		hour_changed.emit(h)


func _publish_all(delta: float) -> void:
	_dirty = false

	if not _fsm:
		return

	if delta <= 0.0:
		var dummy: Array[String] = _fsm.advance(0.0)
		_emit_state_signals(dummy)
		day_time = _fsm.get_day_time()

	var w5: Array[float] = _fsm.get_phase_weights()

	current_sky_top = _blend_color5(w5,
		current_sky_top_dawn, current_sky_top_noon, current_sky_top_dusk,
		current_sky_top_night, current_sky_top_deep_night)
	current_sky_horizon = _blend_color5(w5,
		current_sky_horizon_dawn, current_sky_horizon_noon, current_sky_horizon_dusk,
		current_sky_horizon_night, current_sky_horizon_deep_night)
	current_sun_color = _blend_color5(w5,
		current_sun_color_dawn, current_sun_color_noon, current_sun_color_dusk,
		current_sun_color_night, current_sun_color_deep_night)

	_compute_celestial_dirs(delta)

	current_night_strength = clampf(w5[3] * 1.0 + w5[4] * 1.25 + 0.15 * w5[0], 0.0, 1.0)
	current_deep_night_weight = w5[4]

	current_trail_angle = current_star_angle
	var trail_active: float = smoothstep(star_trail_min_arc, star_trail_full_arc, current_star_arc) * current_night_strength * trail_max_intensity
	current_trail_active = get_weather_value("sky_star_trail_active", trail_active)

	var meteor_intensity := clampf(0.10 + w5[3] * 0.35 + w5[4] * 0.65, 0.0, 1.0)
	current_meteor_intensity = get_weather_value("sky_meteor_intensity", meteor_intensity)

	publish(&"sky_day_time", day_time)
	publish(&"sky_phase_weights", _phase_weights_v4())
	if has_light_owner():
		return
	publish(&"sky_top_color", current_sky_top)
	publish(&"sky_mid_color", current_sky_top.lerp(current_sky_horizon, 0.5))
	publish(&"sky_horizon_color", current_sky_horizon)
	publish(&"sky_sun_color", current_sun_color)
	publish(&"sky_sun_dir", current_sun_dir)
	publish(&"sky_moon_dir", current_moon_dir)
	publish(&"sky_night_strength", current_night_strength)
	publish(&"sky_deep_night_weight", current_deep_night_weight)
	publish(&"sky_star_trail_angle", current_trail_angle)
	publish(&"sky_star_trail_active", current_trail_active)
	publish(&"sky_meteor_intensity", current_meteor_intensity)
	publish(&"sky_star_axis", current_star_axis)
	publish(&"sky_star_trail_arc", current_star_arc)
	publish(&"sky_light_tint", _sky_light_tint())
	var shade_k: float = cloud_shadow_strength * (1.0 - current_night_strength) * smoothstep(0.0, 0.25, current_sun_dir.y)
	publish(&"sky_cloud_shadow", Vector4(shade_k, cloud_shadow_scale, cloud_shadow_speed, cloud_shadow_coverage))


func bind_material(material: ShaderMaterial) -> void:
	if material and not _bound.has(material):
		_bound.append(material)
		_dirty = true


func unbind_material(material: ShaderMaterial) -> void:
	_bound.erase(material)


func publish(param: StringName, value: Variant) -> void:
	if _globals.has(param):
		RenderingServer.global_shader_parameter_set(param, value)
	for list: Array[ShaderMaterial] in [materials, _bound]:
		for m: ShaderMaterial in list:
			if m and _has_uniform(m, param):
				RenderingServer.material_set_param(m.get_rid(), param, value)


func _has_uniform(m: ShaderMaterial, param: StringName) -> bool:
	var sh := m.shader
	if sh == null:
		return false
	if not _uniform_cache.has(sh):
		var names := {}
		for u: Dictionary in sh.get_shader_uniform_list():
			names[StringName(u["name"])] = true
		_uniform_cache[sh] = names
		if not sh.changed.is_connected(_on_shader_changed):
			sh.changed.connect(_on_shader_changed.bind(sh), CONNECT_ONE_SHOT)
	return (_uniform_cache[sh] as Dictionary).has(param)


func _on_shader_changed(sh: Shader) -> void:
	_uniform_cache.erase(sh)
	_dirty = true


func _refresh_globals() -> void:
	_globals.clear()
	for p: Dictionary in ProjectSettings.get_property_list():
		var n: String = p["name"]
		if n.begins_with("shader_globals/"):
			_globals[StringName(n.trim_prefix("shader_globals/"))] = true


func _sky_light_tint() -> Color:
	var amb: Color = current_sky_top.lerp(current_sky_horizon, 0.55)
	var m: float = maxf(amb.r, maxf(amb.g, amb.b))
	var norm: Color = amb / maxf(m, 0.001)
	var tint: Color = Color.WHITE.lerp(norm, lerpf(0.2, 0.9, current_night_strength))
	tint.a = current_night_strength
	return tint


func get_hour() -> float:
	return current_hour


func get_clock_text() -> String:
	var total_minutes: int = int(current_hour * 60.0)
	return "%02d:%02d" % [floori(total_minutes / 60.0), total_minutes % 60]


func set_hour(hour: float) -> void:
	set_day_time(day_time_for_angle((hour - 6.0) * 15.0))


func set_day_time(t: float) -> void:
	if _proxy_for:
		_proxy_for.set_day_time(t)
		return
	if not _fsm:
		return
	_fsm.set_from_day_time(fposmod(t, 1.0))
	_dirty = true
	_publish_all(0.0)


func set_paused(paused: bool) -> void:
	if _proxy_for:
		_proxy_for.set_paused(paused)
		return
	time_flowing = not paused


func get_fsm() -> SkyPhaseStateMachine:
	return _fsm


func get_phase_name() -> String:
	if not _fsm:
		return "Dawn"
	return _fsm.current_phase_name()


func get_full_state_name() -> String:
	if not _fsm:
		return "Dawn/Early"
	return _fsm.current_full_state_name()


func get_phase_progress() -> float:
	if not _fsm:
		return 0.0
	return _fsm.phase_progress


func get_day_factor() -> float:
	return clampf(1.0 - current_night_strength, 0.0, 1.0)


func get_phase_weights() -> Vector4:
	if _fsm == null:
		return Vector4(0.0, 1.0, 0.0, 0.0)
	return _phase_weights_v4()


func get_day_count() -> int:
	if _fsm == null:
		return 0
	return _fsm.current_day


func get_sun_above_factor() -> float:
	return smoothstep(-0.10, 0.15, current_sun_dir.y)


func get_moon_above_factor() -> float:
	return smoothstep(-0.10, 0.15, current_moon_dir.y)


func jump_to_phase(phase_str: String, sub_str: String = "Early") -> void:
	if not _fsm:
		return
	var p: int = SkyPhaseStateMachine.Phase.DAWN
	match phase_str:
		"Dawn":
			p = SkyPhaseStateMachine.Phase.DAWN
		"Noon":
			p = SkyPhaseStateMachine.Phase.NOON
		"Dusk":
			p = SkyPhaseStateMachine.Phase.DUSK
		"Night":
			p = SkyPhaseStateMachine.Phase.NIGHT
		"DeepNight":
			p = SkyPhaseStateMachine.Phase.DEEP_NIGHT
	var s: int = SkyPhaseStateMachine.SubPhase.EARLY
	match sub_str:
		"Early":
			s = SkyPhaseStateMachine.SubPhase.EARLY
		"Mid":
			s = SkyPhaseStateMachine.SubPhase.MID
		"Late":
			s = SkyPhaseStateMachine.SubPhase.LATE
	_fsm.goto_phase(p, s, 0.0)
	_dirty = true
	_publish_all(0.0)
