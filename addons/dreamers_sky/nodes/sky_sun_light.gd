# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), World/Sky/Scripts/SkySunLight.gd
@tool
class_name SkySunLight
extends DirectionalLight3D


enum Role { SUN, MOON }

@export var role: Role = Role.SUN

@export var follow_sky: bool = true

@export_group("Energy")
@export var max_energy: float = 1.15
@export_range(0.0, 1.5) var dawn_energy: float = 0.72
@export_range(0.0, 1.5) var noon_energy: float = 0.75
@export_range(0.0, 1.5) var dusk_energy: float = 0.72

@export_group("Moon")
@export var moon_color: Color = Color(0.62, 0.72, 1.00)
@export var moon_energy_scale: float = 0.25

@export_group("Fallback")
@export var fallback_direction: Vector3 = Vector3(0.3, 0.85, 0.2)


func _process(_delta: float) -> void:
	if not follow_sky:
		return

	var sky := SkyTimeManager.current
	if sky == null:
		_orient(fallback_direction)
		return

	if role == Role.SUN:
		_update_sun(sky)
	else:
		_update_moon(sky)


func _update_sun(sky: SkyTimeManager) -> void:
	var dir: Vector3 = sky.current_sun_dir
	if dir.length() < 0.001:
		dir = fallback_direction
	_orient(dir)

	var above: float = sky.get_sun_above_factor()
	light_color = sky.current_sun_color
	var w: Vector4 = sky.get_phase_weights()
	var calm: float = (dawn_energy * w.x + noon_energy * w.y + dusk_energy * w.z + w.w) / maxf(w.x + w.y + w.z + w.w, 0.0001)
	light_energy = max_energy * above * calm * float(sky.get_weather_value("sun_dim", 1.0))


func _update_moon(sky: SkyTimeManager) -> void:
	var dir: Vector3 = sky.current_moon_dir
	if dir.length() < 0.001:
		dir = -fallback_direction
	_orient(dir)

	var above: float = sky.get_moon_above_factor()
	var night: float = sky.current_night_strength
	light_color = moon_color
	light_energy = max_energy * moon_energy_scale * above * night * float(sky.get_weather_value("sun_dim", 1.0))


func _orient(astro_dir: Vector3) -> void:
	var normalized_dir: Vector3 = astro_dir.normalized()
	if normalized_dir.length() < 0.001:
		return

	var travel: Vector3 = -normalized_dir
	var up: Vector3 = Vector3.UP
	if absf(travel.dot(up)) > 0.99:
		up = Vector3.RIGHT

	var b: Basis = Basis.looking_at(travel, up)
	global_transform = Transform3D(b, global_transform.origin)
