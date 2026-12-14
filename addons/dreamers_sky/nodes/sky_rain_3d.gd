# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/SkyTime/SkyRain3D.gd
@tool
class_name SkyRain3D
extends GPUParticles3D

@export var height_offset: float = 12.0
@export var use_automatic_collision_box: bool = true
@export var collision_y: float = 0.0

var _collision_box: GPUParticlesCollisionBox3D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	emitting = false

	if has_node("SkyRainSplash3D"):
		sub_emitter = NodePath("SkyRainSplash3D")

	if use_automatic_collision_box:
		_collision_box = GPUParticlesCollisionBox3D.new()
		_collision_box.size = Vector3(60.0, 2.0, 60.0)
		add_child(_collision_box)


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return

	var camera := get_viewport().get_camera_3d()
	if camera:
		global_position = camera.global_position + Vector3(0.0, height_offset, 0.0)

	if _collision_box:
		_collision_box.global_position = Vector3(global_position.x, collision_y, global_position.z)

	var manager := SkyTimeManager.current
	if manager:
		var intensity: float = manager.get_weather_value("rain_intensity", 0.0)
		amount_ratio = intensity
		emitting = intensity > 0.01
