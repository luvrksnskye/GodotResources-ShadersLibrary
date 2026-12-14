# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/visibility_tool.gd
@tool
extends LandscapeTool


func _init() -> void:
	id = &"visibility"
	title = "Visibility"
	icon_path = "res://addons/terrabrush/Assets/Icons/holes_add.png"
	hint = "Paint holes. Hold Shift to make the ground visible again."
	super()


func options() -> Array:
	return [
		{"key": "threshold", "label": "Brush Threshold", "type": "float", "min": 0.05, "max": 1.0, "step": 0.05, "default": 0.35},
	]


func dab(rect: Rect2i, mask: PackedFloat32Array, _grid: Vector2, invert: bool) -> void:
	var d := data()
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var t: float = settings.threshold
	for i in mask.size():
		if mask[i] >= t:
			h[i * 2 + 1] = 0.0 if invert else 1.0
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
