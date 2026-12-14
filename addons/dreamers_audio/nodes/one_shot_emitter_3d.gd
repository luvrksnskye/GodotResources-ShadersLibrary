# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/nodes/one_shot_emitter_3d.gd
@tool
class_name OneShotEmitter3D
extends AudioStreamPlayer3D

@export var effect: SoundEffect:
	set(value):
		effect = value
		_apply_effect()

@export var play_on_ready: bool = true
@export var free_on_finish: bool = true

@export var preview: bool = false:
	set(value):
		if not Engine.is_editor_hint():
			preview = value
			return
		if value and is_inside_tree():
			_apply_effect()
			if stream != null:
				stop()
				play()


func _ready() -> void:
	_apply_effect()
	if Engine.is_editor_hint():
		return
	if free_on_finish:
		finished.connect(queue_free)
	if play_on_ready and stream != null:
		play()


func _apply_effect() -> void:
	if effect == null:
		return
	stream = effect.stream
	bus = effect.bus
	volume_db = effect.volume_db
	pitch_scale = effect.get_random_pitch()
	max_distance = effect.max_distance
	unit_size = effect.unit_size
	attenuation_model = effect.attenuation
