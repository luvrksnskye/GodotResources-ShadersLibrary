# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/noise_tool.gd
@tool
extends LandscapeTool

var _noise := FastNoiseLite.new()


func _init() -> void:
	id = &"noise"
	title = "Noise"
	icon_name = "NoiseTexture2D"
	hint = "Adds stable fractal noise. Hold Shift to subtract."
	super()


func options() -> Array:
	return [
		{"key": "mode", "label": "Noise Mode", "type": "enum", "items": ["Both", "Raise", "Lower"], "default": 0},
		{"key": "scale", "label": "Noise Scale", "type": "float", "min": 1.0, "max": 512.0, "step": 0.5, "default": 48.0},
		{"key": "amplitude", "label": "Amplitude", "type": "float", "min": 0.01, "max": 64.0, "step": 0.01, "default": 2.0},
		{"key": "octaves", "label": "Octaves", "type": "int", "min": 1, "max": 8, "step": 1, "default": 4},
		{"key": "seed", "label": "Seed", "type": "int", "min": 0, "max": 9999, "step": 1, "default": 7},
	]


func begin_stroke(_grid: Vector2, _invert: bool) -> void:
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_noise.fractal_octaves = int(settings.octaves)
	_noise.seed = int(settings.seed)
	_noise.frequency = 1.0 / maxf(settings.scale, 0.001)


func dab(rect: Rect2i, mask: PackedFloat32Array, _grid: Vector2, invert: bool) -> void:
	var d := data()
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var cell := d.cell_size(d.height_size)
	var amount: float = settings.amplitude * brush().strength * 0.15 * (-1.0 if invert else 1.0)
	var i := 0
	for y in rect.size.y:
		for x in rect.size.x:
			var m := mask[i]
			if m > 0.0:
				var n := _noise.get_noise_2d((rect.position.x + x) * cell, (rect.position.y + y) * cell)
				if settings.mode == 1:
					n = n * 0.5 + 0.5
				elif settings.mode == 2:
					n = -(n * 0.5 + 0.5)
				h[i * 2] += n * amount * m
			i += 1
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
