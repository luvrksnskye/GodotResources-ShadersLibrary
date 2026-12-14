# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/resources/audio_entry.gd
@tool
class_name AudioEntry
extends Resource

@export var clips: Array[AudioStream] = []
@export var output: StringName = &"SFX"
@export_range(-60.0, 24.0) var volume_db: float = 0.0
@export_range(0.1, 4.0) var pitch_min: float = 1.0
@export_range(0.1, 4.0) var pitch_max: float = 1.0
@export var loop: bool = false
@export var tags: PackedStringArray = []
@export_range(0.0, 2.0) var cooldown: float = 0.0
@export_range(0, 32) var max_voices: int = 0
@export_range(0, 10) var priority: int = 5

@export_group("Spatial")
@export var max_distance: float = 25.0
@export_range(0.0, 50.0) var unit_size: float = 10.0
@export var attenuation: AudioStreamPlayer3D.AttenuationModel = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE

var _last := -1


func pick() -> AudioStream:
	if clips.is_empty():
		return null
	if clips.size() == 1:
		return clips[0]
	var i := randi() % clips.size()
	if i == _last:
		i = (i + 1 + randi() % (clips.size() - 1)) % clips.size()
	_last = i
	return clips[i]


func pitch() -> float:
	return randf_range(minf(pitch_min, pitch_max), maxf(pitch_min, pitch_max))


func has_tag(tag: String) -> bool:
	return tags.has(tag)
