# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/kit/dynamic_music.gd
class_name DynamicMusic
extends RefCounted

var stems: Array = []
var levels: Array[float] = []
var fade_time := 1.0


static func of(list: Array) -> DynamicMusic:
	var d := DynamicMusic.new()
	d.stems = list.duplicate()
	for i in list.size():
		d.levels.append(1.0 if i == 0 else 0.0)
	return d


func fade(seconds: float) -> DynamicMusic:
	fade_time = seconds
	return self


func layer(i: int, on: bool, seconds: float = -1.0) -> DynamicMusic:
	return level(i, 1.0 if on else 0.0, seconds)


func level(i: int, linear: float, seconds: float = -1.0) -> DynamicMusic:
	if i < 0 or i >= levels.size():
		return self
	levels[i] = linear
	if is_playing():
		AudioKit.current.music.set_stem(i, linear, fade_time if seconds < 0.0 else seconds)
	return self


func play() -> DynamicMusic:
	if AudioKit.current == null:
		return self
	var streams: Array[AudioStream] = []
	for s: Variant in stems:
		var r := Music.of(s).resolve()
		if r.is_empty():
			return self
		streams.append(r[0])
	AudioKit.current.music.play_stems(streams, levels, fade_time, self)
	return self


func stop(seconds: float = -1.0) -> void:
	if AudioKit.current:
		AudioKit.current.music.stop(fade_time if seconds < 0.0 else seconds, self)


func is_playing() -> bool:
	return AudioKit.current != null and AudioKit.current.music.owner_ref == self
