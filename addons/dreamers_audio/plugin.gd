# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/dj_audio/plugin.gd
@tool
extends EditorPlugin

const AUTOLOAD := "Audio"
const MANAGER := "res://addons/dreamers_audio/core/audio_manager.gd"
const DOCK := preload("res://addons/dreamers_audio/editor/audio_dock.gd")

var _dock: Control


func _enable_plugin() -> void:
	if not ProjectSettings.has_setting("autoload/" + AUTOLOAD):
		add_autoload_singleton(AUTOLOAD, MANAGER)


func _disable_plugin() -> void:
	if ProjectSettings.has_setting("autoload/" + AUTOLOAD):
		remove_autoload_singleton(AUTOLOAD)


func _enter_tree() -> void:
	if not ProjectSettings.has_setting("autoload/" + AUTOLOAD):
		add_autoload_singleton(AUTOLOAD, MANAGER)
	if not ProjectSettings.has_setting(AudioLibrary.SETTING):
		ProjectSettings.set_setting(AudioLibrary.SETTING, AudioLibrary.DEFAULT_PATH)
	ProjectSettings.set_initial_value(AudioLibrary.SETTING, AudioLibrary.DEFAULT_PATH)
	ProjectSettings.add_property_info({"name": AudioLibrary.SETTING, "type": TYPE_STRING, "hint": PROPERTY_HINT_FILE, "hint_string": "*.tres,*.res"})
	_dock = DOCK.new()
	_dock.name = "Audio"
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, _dock)


func _exit_tree() -> void:
	if _dock:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
