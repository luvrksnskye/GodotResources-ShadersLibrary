# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/resources/sound_bank.gd
class_name SoundBank
extends Resource

@export var effects: Dictionary[StringName, SoundEffect] = {}


func get_effect(id: StringName) -> SoundEffect:
	if effects.has(id):
		return effects[id]
	return null


func has_effect(id: StringName) -> bool:
	return effects.has(id)
