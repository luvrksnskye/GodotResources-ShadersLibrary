# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_tester.gd
class_name LandscapeTester
extends Node

const QUALITY_NAMES := ["LOW", "MEDIUM", "HIGH", "ULTRA"]

@export var rain_key := KEY_T
@export var quality_key := KEY_Q
@export var hud_key := KEY_H
@export var splash_key := KEY_B
@export var stars_key := KEY_E
@export var show_hud := true

var _rain := false
var _stars := false
var _label: Label


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(16, 16)
	_label.add_theme_font_size_override("font_size", 15)
	_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	_label.add_theme_constant_override("outline_size", 4)
	layer.add_child(_label)
	_refresh()


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == rain_key:
		_rain = not _rain
		var sky := Landscape.find_sky(self)
		if sky != null and sky.has_method(&"set_weather_override"):
			sky.set_weather_override("rain_intensity", 1.0 if _rain else 0.0)
		for hub in get_tree().get_nodes_in_group(Landscape.HUB_GROUP):
			hub.rain_override = 1.0 if _rain else 0.0
	elif k.keycode == quality_key:
		Landscape.set_quality(get_tree(), (Landscape.get_quality() + 1) % 4)
	elif k.keycode == splash_key:
		var field := LandscapeInteraction.find_in(get_tree())
		var player := _player()
		if field != null and player != null:
			field.impact_at(player.global_position, 1.0)
	elif k.keycode == stars_key:
		_stars = not _stars
		for node in get_tree().root.find_children("*", "LandscapeStarShower", true, false):
			node.force_shower = 1.0 if _stars else 0.0
	elif k.keycode == hud_key:
		show_hud = not show_hud
	_refresh()


func _player() -> Node3D:
	for node in get_tree().get_nodes_in_group(LandscapeInteraction.INTERACTOR_GROUP):
		if node is Node3D:
			return node
	return null


func _process(_delta: float) -> void:
	if show_hud:
		_refresh()


func _refresh() -> void:
	if _label == null:
		return
	_label.visible = show_hud
	var sky := Landscape.find_sky(self)
	var clock: String = sky.get_clock_text() if sky != null and sky.has_method(&"get_clock_text") else "--:--"
	_label.text = "LANDSCAPE TEST   %s\n%s  rain %s   (wet %d%%)\n%s  quality %s\n%s  splash and ripple at the player\n%s  star shower %s\n%s  hide this guide" % [
		clock,
		OS.get_keycode_string(rain_key), "ON" if _rain else "OFF", int(Landscape.wetness_now * 100.0),
		OS.get_keycode_string(quality_key), QUALITY_NAMES[Landscape.get_quality()],
		OS.get_keycode_string(splash_key),
		OS.get_keycode_string(stars_key), "ON" if _stars else "auto",
		OS.get_keycode_string(hud_key),
	]
