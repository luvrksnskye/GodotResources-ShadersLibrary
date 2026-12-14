# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/nodes/ambient_emitter_3d.gd
@tool
class_name AmbientEmitter3D
extends AudioStreamPlayer3D

@export var effect: SoundEffect:
	set(value):
		effect = value
		_apply_effect()
		if Engine.is_editor_hint() and preview_in_editor:
			_restart_preview()

@export var autoplay_on_ready: bool = true

@export var preview_in_editor: bool = false:
	set(value):
		preview_in_editor = value
		if not Engine.is_editor_hint():
			return
		if preview_in_editor:
			_restart_preview()
		else:
			stop()


func _ready() -> void:
	_apply_effect()
	if Engine.is_editor_hint():
		if preview_in_editor and stream != null:
			play()
		return
	if autoplay_on_ready and stream != null:
		play()


func _apply_effect() -> void:
	if effect == null:
		return
	stream = effect.stream
	bus = effect.bus
	volume_db = effect.volume_db
	pitch_scale = effect.pitch_scale
	max_distance = effect.max_distance
	unit_size = effect.unit_size
	attenuation_model = effect.attenuation


func _restart_preview() -> void:
	if not is_inside_tree():
		return
	_apply_effect()
	if stream != null:
		stop()
		play()
