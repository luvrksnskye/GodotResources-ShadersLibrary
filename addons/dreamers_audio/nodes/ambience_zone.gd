# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/nodes/ambience_zone.gd
class_name AmbienceZone
extends Area3D

@export var stream: AudioStream
@export_range(-60.0, 24.0) var volume_db: float = 0.0
@export_range(0.0, 12.0) var fade_time: float = 1.5
@export var zone_priority: int = 0
@export var player_group: StringName = &"player"

var _registered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _exit_tree() -> void:
	_set_registered(false)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group(player_group):
		_set_registered(true)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group(player_group):
		_set_registered(false)


func _set_registered(value: bool) -> void:
	if _registered == value:
		return
	_registered = value
	var director: AmbienceDirector = _find_director()
	if director == null:
		return
	if value:
		director.register_zone(self)
	else:
		director.unregister_zone(self)


func _find_director() -> AmbienceDirector:
	return AmbienceDirector.current
