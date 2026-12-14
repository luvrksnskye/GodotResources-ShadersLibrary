# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/kit/music.gd
class_name Music
extends RefCounted

var id := &""
var stream: AudioStream
var gain := 1.0
var fade_time := 1.0
var start_at := 0.0
var looping := true


static func of(what: Variant) -> Music:
	var m := Music.new()
	if what is AudioStream:
		m.stream = what
	else:
		m.id = StringName(what)
	return m


func volume(linear: float) -> Music:
	gain = linear
	return self


func fade(seconds: float) -> Music:
	fade_time = seconds
	return self


func from(seconds: float) -> Music:
	start_at = seconds
	return self


func loop(on: bool = true) -> Music:
	looping = on
	return self


func play() -> Music:
	var s := resolve()
	if s.is_empty():
		return self
	AudioKit.current.music.play_stream(s[0], s[1], fade_time, start_at, looping, self)
	return self


func stop(seconds: float = -1.0) -> void:
	if AudioKit.current:
		AudioKit.current.music.stop(fade_time if seconds < 0.0 else seconds, self)


func is_playing() -> bool:
	return AudioKit.current != null and AudioKit.current.music.owner_ref == self


func resolve() -> Array:
	if AudioKit.current == null:
		return []
	var e: AudioEntry = AudioKit.current.library.entry(id) if id != &"" and AudioKit.current.library else null
	var st: AudioStream = stream if stream else (e.pick() if e else null)
	if st == null:
		return []
	return [st, (e.volume_db if e else 0.0) + linear_to_db(maxf(gain, 0.0001))]
