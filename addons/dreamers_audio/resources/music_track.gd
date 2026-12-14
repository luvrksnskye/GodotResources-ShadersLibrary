# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/resources/music_track.gd
class_name MusicTrack
extends Resource

@export var stream: AudioStream
@export_range(-60.0, 24.0) var volume_db: float = 0.0
@export_range(0.0, 12.0) var fade_time: float = 2.0
