# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/retopologize_tool.gd
@tool
extends LandscapeTool


func _init() -> void:
	id = &"retopologize"
	title = "Retopologize"
	icon_name = "GridMap"
	hint = "Evens out stretched slopes without flattening ridges."
	super()


func options() -> Array:
	return [
		{"key": "reach", "label": "Reach", "type": "float", "min": 0.5, "max": 6.0, "step": 0.1, "default": 1.5},
		{"key": "steep_only", "label": "Steep Areas Only", "type": "bool", "default": true},
	]


func margin() -> int:
	return int(ceil(settings.reach)) + 2


func dab(rect: Rect2i, mask: PackedFloat32Array, _grid: Vector2, _invert: bool) -> void:
	var d := data()
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var w := rect.size.x
	var hh := rect.size.y
	var cell := d.cell_size(d.height_size)
	var out := h.duplicate()
	var s := clampf(brush().strength, 0.0, 1.0)
	var reach: float = settings.reach
	for y in range(1, hh - 1):
		for x in range(1, w - 1):
			var i := y * w + x
			var m := mask[i]
			if m <= 0.0:
				continue
			var gx := (h[(i + 1) * 2] - h[(i - 1) * 2]) * 0.5
			var gy := (h[(i + w) * 2] - h[(i - w) * 2]) * 0.5
			var gl := sqrt(gx * gx + gy * gy)
			if gl < 1e-5:
				continue
			var steep := clampf(gl / cell - 0.3, 0.0, 1.0) if settings.steep_only else 1.0
			var ux := gx / gl * reach
			var uy := gy / gl * reach
			var a := sample(h, w, hh, 2, x + ux, y + uy)
			var b := sample(h, w, hh, 2, x - ux, y - uy)
			out[i * 2] = lerpf(h[i * 2], (a + b) * 0.5, m * s * steep)
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, out)
