# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), World/Sky/Scripts/shooting_star_spawner.gd
class_name ShootingStarSpawner
extends GPUParticles3D

@export var min_night_strength: float = 0.35
@export var burst_chance_per_second: float = 0.25
@export var burst_amount: int = 1

var _accum: float = 0.0


func _ready() -> void:
	emitting = false
	one_shot = false
	process_priority = -10


func _process(delta: float) -> void:
	var sky := SkyTimeManager.current
	if sky == null:
		return

	var night: float = sky.current_night_strength

	emitting = night >= min_night_strength

	_accum += delta
	if _accum > 1.0:
		_accum = 0.0
		if night >= min_night_strength and randf() < burst_chance_per_second:
			emit_burst(burst_amount)


func emit_burst(count: int) -> void:
	var prev_amount: int = amount
	amount = maxi(prev_amount, count)
	restart()
