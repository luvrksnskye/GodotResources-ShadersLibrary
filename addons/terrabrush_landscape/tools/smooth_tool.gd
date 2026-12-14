# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/smooth_tool.gd
@tool
extends LandscapeTool


func _init() -> void:
	id = &"smooth"
	title = "Smooth"
	icon_path = "res://addons/terrabrush/Assets/Icons/map_smooth.png"
	hint = "Blur the heights. Kernel size sets how wide the averaging is."
	super()


func options() -> Array:
	return [
		{"key": "kernel", "label": "Filter Kernel Size", "type": "int", "min": 1, "max": 16, "step": 1, "default": 3},
		{"key": "detail", "label": "Detail Smooth", "type": "float", "min": 0.0, "max": 1.0, "step": 0.05, "default": 0.0},
	]


func margin() -> int:
	return int(settings.kernel) + 1


func dab(rect: Rect2i, mask: PackedFloat32Array, _grid: Vector2, _invert: bool) -> void:
	var d := data()
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var w := rect.size.x
	var hh := rect.size.y
	var blurred := box_blur(h, w, hh, 2, 0, int(settings.kernel))
	if settings.detail > 0.0:
		var fine := box_blur(h, w, hh, 2, 0, 1)
		for i in blurred.size():
			blurred[i] += (h[i * 2] - fine[i]) * settings.detail
	var s := clampf(brush().strength * 1.5, 0.0, 1.0)
	for i in mask.size():
		h[i * 2] = lerpf(h[i * 2], blurred[i], mask[i] * s)
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
