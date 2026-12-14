# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/sculpt_tool.gd
@tool
extends LandscapeTool


func _init() -> void:
	id = &"sculpt"
	title = "Sculpt"
	icon_path = "res://addons/terrabrush/Assets/Icons/map_add.png"
	hint = "Raise. Hold Shift to lower."
	super()


func options() -> Array:
	return [
		{"key": "speed", "label": "Tool Speed", "type": "float", "min": 0.05, "max": 4.0, "step": 0.05, "default": 1.0},
	]


func dab(rect: Rect2i, mask: PackedFloat32Array, _grid: Vector2, invert: bool) -> void:
	var d := data()
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var amount: float = brush().strength * settings.speed * (0.4 + brush().radius() * 0.02)
	if invert:
		amount = -amount
	for i in mask.size():
		h[i * 2] += amount * mask[i]
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
