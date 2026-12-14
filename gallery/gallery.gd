# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
extends Node3D

const ROOT := "res://addons/dreamers_shaders"
const FALLBACK := "res://addons/dreamers_shaders/_template/template_demo.tscn"

var _demos: PackedStringArray = []
var _index := 0
var _current: Node = null

@onready var _label: Label = $UI/Label


func _ready() -> void:
	_scan(ROOT)
	_demos.sort()
	if _demos.is_empty():
		_demos.append(FALLBACK)
	_show(0)


func _scan(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for sub in dir.get_directories():
		if sub.begins_with("_") or sub.begins_with("."):
			continue
		_scan(path.path_join(sub))
	for file in dir.get_files():
		var clean_name := file.trim_suffix(".remap")
		if clean_name.ends_with("_demo.tscn"):
			_demos.append(path.path_join(clean_name))


func _show(i: int) -> void:
	_index = wrapi(i, 0, _demos.size())
	if _current != null:
		_current.queue_free()
		_current = null
	var scene := load(_demos[_index]) as PackedScene
	if scene == null:
		_label.text = "Couldn't load %s" % _demos[_index]
		return
	_current = scene.instantiate()
	add_child(_current)
	var title := _demos[_index].get_file().trim_suffix("_demo.tscn")
	_label.text = "%s   %d / %d   (arrow keys to switch)" % [title, _index + 1, _demos.size()]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right"):
		_show(_index + 1)
	elif event.is_action_pressed("ui_left"):
		_show(_index - 1)
