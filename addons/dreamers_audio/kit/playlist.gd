# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/kit/playlist.gd
class_name Playlist
extends RefCounted

signal changed(index: int)

var items: Array = []
var index := 0
var shuffled := false
var looping := true
var fade_time := 1.0
var gain := 1.0
var _order: Array[int] = []
var _music: Music


static func of(list: Array) -> Playlist:
	var p := Playlist.new()
	p.items = list.duplicate()
	p._reorder()
	return p


func shuffle(on: bool = true) -> Playlist:
	shuffled = on
	_reorder()
	return self


func loop(on: bool = true) -> Playlist:
	looping = on
	return self


func fade(seconds: float) -> Playlist:
	fade_time = seconds
	return self


func volume(linear: float) -> Playlist:
	gain = linear
	return self


func size() -> int:
	return items.size()


func current() -> Variant:
	return items[_order[index]] if not items.is_empty() else null


func play(at: int = -1) -> Playlist:
	if items.is_empty() or AudioKit.current == null:
		return self
	if at >= 0:
		index = clampi(at, 0, items.size() - 1)
	_music = Music.of(current()).volume(gain).fade(fade_time).loop(false)
	_music.play()
	var ch := AudioKit.current.music
	if not ch.track_finished.is_connected(_on_finished):
		ch.track_finished.connect(_on_finished)
	changed.emit(index)
	return self


func next() -> Playlist:
	if items.is_empty():
		return self
	index = (index + 1) % items.size()
	if index == 0 and shuffled:
		_reorder()
	return play()


func prev() -> Playlist:
	if items.is_empty():
		return self
	index = wrapi(index - 1, 0, items.size())
	return play()


func stop(seconds: float = -1.0) -> void:
	if AudioKit.current and AudioKit.current.music.track_finished.is_connected(_on_finished):
		AudioKit.current.music.track_finished.disconnect(_on_finished)
	if _music:
		_music.stop(seconds)


func is_playing() -> bool:
	return _music != null and _music.is_playing()


func _on_finished() -> void:
	if not is_playing():
		return
	if index == items.size() - 1 and not looping:
		stop(0.0)
		return
	next()


func _reorder() -> void:
	_order.clear()
	for i in items.size():
		_order.append(i)
	if shuffled:
		_order.shuffle()
