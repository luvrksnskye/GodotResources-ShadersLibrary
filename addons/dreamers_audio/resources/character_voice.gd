# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/resources/character_voice.gd
class_name CharacterVoice
extends Resource

@export var blip: AudioStream
@export var bus: StringName = &"Voice"
@export_range(-60.0, 24.0) var volume_db: float = 0.0
@export_range(0.1, 4.0) var base_pitch: float = 1.0
@export_range(0.0, 1.0) var pitch_variance: float = 0.15
@export_range(1, 8) var characters_per_blip: int = 2


func get_random_pitch() -> float:
	if pitch_variance <= 0.0:
		return base_pitch
	return base_pitch + randf_range(-pitch_variance, pitch_variance)
