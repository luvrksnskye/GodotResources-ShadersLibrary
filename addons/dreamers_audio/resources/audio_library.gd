# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/resources/audio_library.gd
@tool
class_name AudioLibrary
extends Resource

const SETTING := "audio/dreamers_audio/library_path"
const DEFAULT_PATH := "res://audio/audio_library.tres"

@export var entries: Dictionary[StringName, AudioEntry] = {}


static func path() -> String:
	return str(ProjectSettings.get_setting(SETTING, DEFAULT_PATH))


static func load_default() -> AudioLibrary:
	var p := path()
	if ResourceLoader.exists(p):
		var lib := load(p) as AudioLibrary
		if lib:
			return lib
	return AudioLibrary.new()


func entry(id: StringName) -> AudioEntry:
	return entries.get(id)


func has(id: StringName) -> bool:
	return entries.has(id)


func ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for k: StringName in entries:
		out.append(k)
	out.sort()
	return out


func with_tag(tag: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for k: StringName in entries:
		if entries[k] and entries[k].has_tag(tag):
			out.append(k)
	out.sort()
	return out


func add(id: StringName, e: AudioEntry) -> void:
	entries[id] = e
	emit_changed()


func remove(id: StringName) -> void:
	entries.erase(id)
	emit_changed()
