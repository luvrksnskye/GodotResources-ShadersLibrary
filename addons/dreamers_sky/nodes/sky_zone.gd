# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/SkyTime/SkyZone.gd
@tool
class_name SkyZone
extends Area3D

@export var preset: SkyPreset
@export var transition_duration: float = 3.0
@export var is_global: bool = false
@export var player_group: StringName = &"player"


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if is_global:
		activate_zone()
	else:
		body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group(player_group):
		activate_zone()


func activate_zone() -> void:
	if preset:
		var manager := SkyTimeManager.current
		if manager:
			manager.transition_to_preset(preset, transition_duration)
