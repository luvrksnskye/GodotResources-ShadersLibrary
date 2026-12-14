# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/resources/music_palette.gd
class_name MusicPalette
extends Resource

@export var dawn: MusicTrack
@export var noon: MusicTrack
@export var dusk: MusicTrack
@export var night: MusicTrack
@export var deep_night: MusicTrack


func get_track(phase_name: String) -> MusicTrack:
	match phase_name:
		"Dawn":
			return dawn
		"Noon":
			return noon
		"Dusk":
			return dusk
		"Night":
			return night
		"DeepNight":
			return deep_night
	return null
