# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/ambience_director.gd
class_name AmbienceDirector
extends Node

@export var default_fade: float = 1.5

var _players: Array[AudioStreamPlayer] = []
var _active: int = 0
var _current: AudioStream = null
var _fade_tween: Tween = null
var _zones: Array[AmbienceZone] = []

static var current: AmbienceDirector


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	for i in range(2):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = &"Ambience"
		player.volume_db = -80.0
		add_child(player)
		_players.append(player)


func register_zone(zone: AmbienceZone) -> void:
	if zone == null or _zones.has(zone):
		return
	_zones.append(zone)
	_refresh()


func unregister_zone(zone: AmbienceZone) -> void:
	_zones.erase(zone)
	_refresh()


func _refresh() -> void:
	_prune_invalid_zones()

	var top: AmbienceZone = null
	for zone in _zones:
		if top == null or zone.zone_priority > top.zone_priority:
			top = zone

	var target: AudioStream = null
	var volume: float = 0.0
	var fade: float = default_fade
	if top != null:
		target = top.stream
		volume = top.volume_db
		if top.fade_time > 0.0:
			fade = top.fade_time

	_play_bed(target, volume, fade)


func _prune_invalid_zones() -> void:
	var alive: Array[AmbienceZone] = []
	for zone in _zones:
		if is_instance_valid(zone):
			alive.append(zone)
	_zones = alive


func _play_bed(stream: AudioStream, volume_db: float, fade: float) -> void:
	if stream == _current:
		return
	_current = stream

	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()

	var outgoing: AudioStreamPlayer = _players[_active]
	_active = 1 - _active
	var incoming: AudioStreamPlayer = _players[_active]

	if stream == null:
		incoming.stop()
		_fade_tween = create_tween()
		_fade_tween.tween_property(outgoing, "volume_db", -80.0, fade)
		_fade_tween.tween_callback(outgoing.stop)
		return

	incoming.stream = stream
	incoming.volume_db = -80.0
	incoming.play()

	_fade_tween = create_tween()
	_fade_tween.set_parallel(true)
	_fade_tween.tween_property(incoming, "volume_db", volume_db, fade)
	_fade_tween.tween_property(outgoing, "volume_db", -80.0, fade)
	_fade_tween.chain().tween_callback(outgoing.stop)
