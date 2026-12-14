# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/SkyTime/SkyEnvironmentDriver.gd
@tool
class_name SkyEnvironmentDriver
extends WorldEnvironment

@export var drive_ambient: bool = true
@export var adjust_fog_on_rain: bool = true
@export var max_rain_fog_density: float = 0.05

@export_group("Calm Light")
@export_range(0.0, 1.5) var dawn_ambient: float = 0.72
@export_range(0.0, 1.5) var noon_ambient: float = 0.75
@export_range(0.0, 1.5) var dusk_ambient: float = 0.72
@export_range(0.0, 1.0) var dawn_desaturate: float = 0.62
@export_range(0.0, 1.0) var noon_desaturate: float = 0.6
@export_range(0.0, 1.0) var dusk_desaturate: float = 0.62
@export_range(0.3, 1.5) var dawn_exposure: float = 0.72
@export_range(0.3, 1.5) var noon_exposure: float = 0.74
@export_range(0.3, 1.5) var dusk_exposure: float = 0.72
@export_range(0.3, 1.5) var night_exposure: float = 0.75
@export var base_exposure: float = -1.0

@export_group("Living Fog")
@export var living_fog: bool = true
@export_range(0.0, 1.0) var fog_horizon_tint: float = 0.75
@export_range(0.0, 1.0) var fog_sun_tint: float = 0.35
@export var dawn_density: float = 0.8
@export var noon_density: float = 0.7
@export var dusk_density: float = 0.58
@export var night_density: float = 0.63
@export var dawn_light: float = 0.7
@export var noon_light: float = 0.85
@export var dusk_light: float = 0.7
@export var night_light: float = 0.2
@export var twilight_scatter: float = 0.85
@export var noon_scatter: float = 0.3
@export var night_scatter: float = 0.15
@export_range(0.0, 1.0) var day_sky_affect: float = 0.06
@export_range(0.0, 1.0) var twilight_sky_affect: float = 0.16
@export_range(0.0, 1.0) var night_sky_affect: float = 0.05
@export var night_glow_color: Color = Color(0.72, 0.5, 0.95)
@export_range(0.0, 2.0) var night_glow_energy: float = 0.06
@export_range(0.0, 1.0) var daily_variation: float = 0.3
@export_range(1.0, 48.0) var drift_hours: float = 5.0

var _base: Dictionary = {}
var _noise: FastNoiseLite


func _process(_delta: float) -> void:
	if environment == null:
		return

	var sky := SkyTimeManager.current
	if sky == null:
		return
	if environment.sky and environment.sky.sky_material is ShaderMaterial:
		sky.bind_material(environment.sky.sky_material as ShaderMaterial)

	if living_fog and not Engine.is_editor_hint():
		_drive_fog(sky)

	if not drive_ambient:
		return

	var w: Vector4 = sky.get_phase_weights()
	var top: Color = sky.current_sky_top
	var hor: Color = sky.current_sky_horizon

	var tone: Color = top.lerp(hor, sky.current_horizon_bias)
	var lum: float = tone.get_luminance()
	tone = tone.lerp(Color(lum, lum, lum), maxf(sky.current_desaturate, _phase(w, dawn_desaturate, noon_desaturate, dusk_desaturate, 0.0)))
	var dim: float = float(sky.get_weather_value("sun_dim", 1.0))
	tone = tone.lerp(Color(lum, lum, lum), float(sky.get_weather_value("sky_grey", 0.0)) * 0.7) * lerpf(1.0, dim, 0.5)

	var day: float = sky.get_day_factor()
	var rain: float = sky.get_weather_value("rain_intensity", 0.0)

	environment.ambient_light_color = tone
	var energy := lerpf(sky.current_ambient_energy_night, sky.current_ambient_energy_day, day)
	environment.ambient_light_energy = energy * (1.0 - rain * 0.4) * _phase(w, dawn_ambient, noon_ambient, dusk_ambient, 1.0)
	if base_exposure < 0.0:
		base_exposure = environment.tonemap_exposure
	environment.tonemap_exposure = base_exposure * _phase(w, dawn_exposure, noon_exposure, dusk_exposure, night_exposure)
	environment.ambient_light_sky_contribution = sky.current_sky_contribution

	if adjust_fog_on_rain:
		if rain > 0.01:
			environment.fog_enabled = true
			environment.fog_density = lerpf(0.0, max_rain_fog_density, rain)
			environment.fog_light_color = tone * lerpf(1.0, dim, 0.6)
		elif rain <= 0.01 and environment.fog_enabled and not Engine.is_editor_hint() and not living_fog:
			environment.fog_enabled = false

	if environment.sky and environment.sky.sky_material is ShaderMaterial:
		var mat := environment.sky.sky_material as ShaderMaterial
		for param: String in sky.weather_overrides:
			mat.set_shader_parameter(param, sky.weather_overrides[param])


func _capture_base() -> void:
	var env: Environment = environment
	_base = {
		"color": env.fog_light_color,
		"energy": env.fog_light_energy,
		"density": env.fog_density,
		"vol_density": env.volumetric_fog_density,
		"vol_albedo": env.volumetric_fog_albedo,
	}
	_noise = FastNoiseLite.new()
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 1.0
	_noise.seed = 7


func _phase(w: Vector4, dawn: float, noon: float, dusk: float, night: float) -> float:
	var total: float = maxf(w.x + w.y + w.z + w.w, 0.0001)
	return (dawn * w.x + noon * w.y + dusk * w.z + night * w.w) / total


func _drive_fog(sky: SkyTimeManager) -> void:
	if _base.is_empty():
		_capture_base()
	var env: Environment = environment
	var w: Vector4 = sky.get_phase_weights()
	var twilight: float = clampf(w.x + w.z, 0.0, 1.0)
	var rain: float = sky.get_weather_value("rain_intensity", 0.0)

	var hours: float = float(sky.get_day_count()) * 24.0 + sky.get_hour()
	var drift: float = _noise.get_noise_1d(hours / drift_hours)
	var drift_tint: float = _noise.get_noise_1d(hours / drift_hours + 97.0)
	var vary: float = 1.0 + drift * daily_variation

	var horizon: Color = sky.current_sky_horizon
	var sun: Color = sky.current_sun_color
	var tint: Color = (_base.color as Color).lerp(horizon, fog_horizon_tint)
	tint = tint.lerp(tint * sun, fog_sun_tint * twilight)
	tint = tint.lerp(night_glow_color, drift_tint * 0.12 * daily_variation + w.w * 0.25)

	var density: float = _phase(w, dawn_density, noon_density, dusk_density, night_density) * vary
	var light: float = _phase(w, dawn_light, noon_light, dusk_light, night_light)
	var affect: float = _phase(w, twilight_sky_affect, day_sky_affect, twilight_sky_affect, night_sky_affect)

	env.fog_light_color = tint
	env.fog_light_energy = (_base.energy as float) * light * lerpf(1.0, float(sky.get_weather_value("sun_dim", 1.0)), 0.6)
	env.fog_sun_scatter = _phase(w, twilight_scatter, noon_scatter, twilight_scatter, night_scatter)
	env.fog_sky_affect = affect
	if rain <= 0.01:
		env.fog_density = (_base.density as float) * density

	env.volumetric_fog_density = (_base.vol_density as float) * density * (1.0 + rain)
	env.volumetric_fog_albedo = (_base.vol_albedo as Color).lerp(tint, 0.6)
	env.volumetric_fog_emission = night_glow_color
	env.volumetric_fog_emission_energy = night_glow_energy * w.w
	env.volumetric_fog_sky_affect = affect
	sky.publish(&"sky_fog_color", Color(tint.r, tint.g, tint.b, light))
	sky.publish(&"sky_fog_params", Vector4(density, night_glow_energy * w.w, rain, 1.0))
	sky.publish(&"sky_fog_glow", night_glow_color)
