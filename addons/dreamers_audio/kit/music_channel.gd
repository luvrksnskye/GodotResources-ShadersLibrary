# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/kit/music_channel.gd
class_name MusicChannel
extends Node

signal track_finished

const SILENT := -60.0

var active := false
var owner_ref: RefCounted
var _players: Array[AudioStreamPlayer] = []
var _stems: Array[AudioStreamPlayer] = []
var _current := 0
var _looping := false
var _tweens := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = &"Music"
		p.volume_db = SILENT
		add_child(p)
		p.finished.connect(_on_finished.bind(p))
		_players.append(p)


func play_stream(stream: AudioStream, volume_db: float, fade: float, from: float, loop: bool, who: RefCounted) -> void:
	_stop_stems(fade)
	owner_ref = who
	_looping = loop
	var old := _players[_current]
	_current = 1 - _current
	var p := _players[_current]
	p.stream = stream
	p.volume_db = SILENT if fade > 0.0 else volume_db
	p.play(from)
	_fade(p, volume_db, fade, false)
	if old.playing:
		_fade(old, SILENT, fade, true)
	_set_active(true)


func play_stems(streams: Array[AudioStream], levels: Array[float], fade: float, who: RefCounted) -> void:
	for p: AudioStreamPlayer in _players:
		if p.playing:
			_fade(p, SILENT, fade, true)
	_stop_stems(0.0)
	owner_ref = who
	for i in streams.size():
		var p := AudioStreamPlayer.new()
		p.bus = &"Music"
		p.stream = streams[i]
		add_child(p)
		_stems.append(p)
		p.finished.connect(p.play.bind(0.0))
	for i in _stems.size():
		_stems[i].volume_db = SILENT
		_stems[i].play()
		_fade(_stems[i], linear_to_db(maxf(levels[i], 0.0001)) if levels[i] > 0.0 else SILENT, fade, false)
	_set_active(true)


func set_stem(i: int, level: float, fade: float) -> void:
	if i < 0 or i >= _stems.size():
		return
	_fade(_stems[i], linear_to_db(level) if level > 0.001 else SILENT, fade, false)


func stop(fade: float, who: RefCounted = null) -> void:
	if who != null and who != owner_ref:
		return
	for p: AudioStreamPlayer in _players:
		if p.playing:
			_fade(p, SILENT, fade, true)
	_stop_stems(fade)
	owner_ref = null
	_set_active(false)


func position() -> float:
	return _players[_current].get_playback_position() if _players[_current].playing else 0.0


func _stop_stems(fade: float) -> void:
	for p: AudioStreamPlayer in _stems:
		if fade > 0.0:
			var tw := create_tween()
			tw.tween_property(p, ^"volume_db", SILENT, fade)
			tw.tween_callback(p.queue_free)
		else:
			p.queue_free()
	_stems.clear()


func _fade(p: AudioStreamPlayer, to_db: float, fade: float, stop_after: bool) -> void:
	if _tweens.has(p) and (_tweens[p] as Tween).is_valid():
		(_tweens[p] as Tween).kill()
	if fade <= 0.0:
		p.volume_db = to_db
		if stop_after:
			p.stop()
		return
	var tw := create_tween()
	tw.tween_property(p, ^"volume_db", to_db, fade)
	if stop_after:
		tw.tween_callback(p.stop)
	_tweens[p] = tw


func _on_finished(p: AudioStreamPlayer) -> void:
	if p != _players[_current]:
		return
	if _looping:
		p.play(0.0)
	else:
		track_finished.emit()


func _set_active(on: bool) -> void:
	if active == on:
		return
	active = on
	if MusicDirector.current:
		MusicDirector.current.set_suppressed(on)
