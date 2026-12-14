# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/erosion_tool.gd
@tool
extends LandscapeTool

const OFFSETS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


func _init() -> void:
	id = &"erosion"
	title = "Erosion"
	icon_name = "CurveLinear"
	hint = "Steep slopes slide down until they rest at the threshold angle."
	super()


func options() -> Array:
	return [
		{"key": "talus", "label": "Threshold Angle", "type": "float", "min": 0.0, "max": 80.0, "step": 0.5, "default": 30.0},
		{"key": "iterations", "label": "Iterations", "type": "int", "min": 1, "max": 40, "step": 1, "default": 6},
		{"key": "surface", "label": "Surface Thickness", "type": "float", "min": 0.01, "max": 4.0, "step": 0.01, "default": 0.5},
	]


func margin() -> int:
	return 2


func dab(rect: Rect2i, mask: PackedFloat32Array, _grid: Vector2, _invert: bool) -> void:
	var d := data()
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var w := rect.size.x
	var hh := rect.size.y
	var cell := d.cell_size(d.height_size)
	var talus := tan(deg_to_rad(settings.talus)) * cell
	var rate := clampf(brush().strength, 0.0, 1.0) * 0.5
	var limit: float = settings.surface
	var delta := PackedFloat32Array()
	delta.resize(w * hh)
	var diffs := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
	for it in int(settings.iterations):
		delta.fill(0.0)
		for y in range(1, hh - 1):
			for x in range(1, w - 1):
				var i := y * w + x
				var m := mask[i]
				if m <= 0.0:
					continue
				var c := h[i * 2]
				var total := 0.0
				for k in 4:
					var o := OFFSETS[k]
					var diff := c - h[((y + o.y) * w + x + o.x) * 2] - talus
					diffs[k] = maxf(diff, 0.0)
					total += diffs[k]
				if total <= 0.0:
					continue
				var moved := minf(total * 0.5, limit) * rate * m
				delta[i] -= moved
				for k in 4:
					if diffs[k] > 0.0:
						var o := OFFSETS[k]
						delta[(y + o.y) * w + x + o.x] += moved * diffs[k] / total
		for i in delta.size():
			h[i * 2] += delta[i]
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
