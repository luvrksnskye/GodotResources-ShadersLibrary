# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/resources/sound_effect.gd
class_name SoundEffect
extends Resource

@export var stream: AudioStream
@export var bus: StringName = &"SFX"
@export_range(-60.0, 24.0) var volume_db: float = 0.0
@export_range(0.1, 4.0) var pitch_scale: float = 1.0
@export_range(0.0, 1.0) var pitch_variance: float = 0.0

@export_group("3D")
@export var max_distance: float = 25.0
@export_range(0.0, 50.0) var unit_size: float = 10.0
@export var attenuation: AudioStreamPlayer3D.AttenuationModel = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE


func get_random_pitch() -> float:
	if pitch_variance <= 0.0:
		return pitch_scale
	return pitch_scale + randf_range(-pitch_variance, pitch_variance)
