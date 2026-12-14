# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/kit/sound.gd
class_name Sound
extends RefCounted

var id := &""
var stream: AudioStream
var gain := 1.0
var pitch_scale := -1.0
var pitch_range := Vector2.ZERO
var fade_in_time := 0.0
var fade_out_time := 0.0
var position3d: Variant = null
var position2d: Variant = null
var follow_target: Node
var spatial := false
var looping := -1
var bus := &""
var delay_time := 0.0
var start_at := 0.0
var done: Callable
var voice: Node


static func of(what: Variant) -> Sound:
	var s := Sound.new()
	if what is AudioStream:
		s.stream = what
	else:
		s.id = StringName(what)
	return s


func volume(linear: float) -> Sound:
	gain = linear
	return self


func pitch(p: float) -> Sound:
	pitch_scale = p
	return self


func random_pitch(lo: float, hi: float) -> Sound:
	pitch_range = Vector2(lo, hi)
	return self


func fade_in(seconds: float) -> Sound:
	fade_in_time = seconds
	return self


func fade_out(seconds: float) -> Sound:
	fade_out_time = seconds
	return self


func at(pos: Vector3) -> Sound:
	position3d = pos
	spatial = true
	return self


func at_2d(pos: Vector2) -> Sound:
	position2d = pos
	return self


func follow(target: Node) -> Sound:
	follow_target = target
	spatial = target is Node3D
	return self


func loop(on: bool = true) -> Sound:
	looping = 1 if on else 0
	return self


func output(bus_name: StringName) -> Sound:
	bus = bus_name
	return self


func delay(seconds: float) -> Sound:
	delay_time = seconds
	return self


func from(seconds: float) -> Sound:
	start_at = seconds
	return self


func on_complete(callback: Callable) -> Sound:
	done = callback
	return self


func play() -> Sound:
	if AudioKit.current:
		voice = AudioKit.current.play_sound(self)
	return self


func stop(seconds: float = -1.0) -> void:
	if is_instance_valid(voice) and AudioKit.current:
		AudioKit.current.stop_voice(voice, fade_out_time if seconds < 0.0 else seconds)


func pause() -> void:
	if is_instance_valid(voice):
		voice.set(&"stream_paused", true)


func resume() -> void:
	if is_instance_valid(voice):
		voice.set(&"stream_paused", false)


func is_playing() -> bool:
	return is_instance_valid(voice) and bool(voice.get(&"playing")) and AudioKit.current != null and AudioKit.current.voice_owner(voice) == self
