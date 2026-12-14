# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/music_director.gd
class_name MusicDirector
extends Node

@export var palette: MusicPalette
@export var default_fade: float = 2.0

var _players: Array[AudioStreamPlayer] = []
var _active: int = 0
var _current: MusicTrack = null
var _override_stack: Array[MusicTrack] = []
var _pending_phase: String = ""
var _fade_tween: Tween = null
var _suppressed: bool = false

static var current: MusicDirector


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	for i in range(2):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = &"Music"
		player.volume_db = -80.0
		add_child(player)
		_players.append(player)

	var sky: Node = get_tree().get_first_node_in_group(&"sky_time")
	if sky != null:
		if sky.has_signal("phase_changed"):
			sky.connect("phase_changed", _on_phase_changed)
		if sky.has_method("get_phase_name"):
			_pending_phase = String(sky.call("get_phase_name"))

	if _pending_phase == "":
		_pending_phase = "Dawn"
	_apply_phase(_pending_phase, true)


func push_override(track: MusicTrack) -> void:
	_override_stack.append(track)
	_play_track(track, false)


func pop_override() -> void:
	if _override_stack.is_empty():
		return
	_override_stack.pop_back()
	if _override_stack.is_empty():
		_apply_phase(_pending_phase, false)
		return
	var top: MusicTrack = _override_stack[_override_stack.size() - 1]
	_play_track(top, false)


func clear_overrides() -> void:
	if _override_stack.is_empty():
		return
	_override_stack.clear()
	_apply_phase(_pending_phase, false)


func has_override() -> bool:
	return not _override_stack.is_empty()


func _on_phase_changed(phase_name: String, _subphase_name: String) -> void:
	_pending_phase = phase_name
	if _override_stack.is_empty():
		_apply_phase(phase_name, false)


func _apply_phase(phase_name: String, instant: bool) -> void:
	if palette == null:
		return
	var track: MusicTrack = palette.get_track(phase_name)
	_play_track(track, instant)


func set_suppressed(on: bool) -> void:
	if _suppressed == on:
		return
	_suppressed = on
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if on:
		_fade_tween = create_tween()
		_fade_tween.set_parallel(true)
		for p: AudioStreamPlayer in _players:
			_fade_tween.tween_property(p, "volume_db", -80.0, 0.6)
		return
	var track: MusicTrack = _current
	_current = null
	_play_track(track, false)


func is_suppressed() -> bool:
	return _suppressed


func _play_track(track: MusicTrack, instant: bool) -> void:
	if _suppressed:
		_current = track
		return
	if track == _current:
		return
	_current = track

	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()

	var outgoing: AudioStreamPlayer = _players[_active]
	_active = 1 - _active
	var incoming: AudioStreamPlayer = _players[_active]

	if track == null or track.stream == null:
		incoming.stop()
		_fade_tween = create_tween()
		_fade_tween.tween_property(outgoing, "volume_db", -80.0, default_fade)
		_fade_tween.tween_callback(outgoing.stop)
		return

	var fade: float = default_fade
	if track.fade_time > 0.0:
		fade = track.fade_time

	incoming.stream = track.stream
	incoming.volume_db = -80.0
	incoming.play()

	if instant:
		incoming.volume_db = track.volume_db
		outgoing.stop()
		return

	_fade_tween = create_tween()
	_fade_tween.set_parallel(true)
	_fade_tween.tween_property(incoming, "volume_db", track.volume_db, fade)
	_fade_tween.tween_property(outgoing, "volume_db", -80.0, fade)
	_fade_tween.chain().tween_callback(outgoing.stop)
