# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/paint_tool.gd
@tool
extends LandscapeTool

enum Kind { PAINT, SMOOTH, FLATTEN, NOISE }

var kind := Kind.PAINT
var _target := 0.0
var _noise := FastNoiseLite.new()


func setup(paint_kind: int) -> LandscapeTool:
	kind = paint_kind
	mode = Mode.PAINT
	match kind:
		Kind.PAINT:
			id = &"paint"
			title = "Paint"
			icon_path = "res://addons/terrabrush/Assets/Icons/paint.png"
			hint = "Paint the selected layer. Hold Shift to erase."
		Kind.SMOOTH:
			id = &"paint_smooth"
			title = "Smooth"
			icon_path = "res://addons/terrabrush/Assets/Icons/map_smooth.png"
			hint = "Soften the edges of the selected layer."
		Kind.FLATTEN:
			id = &"paint_flatten"
			title = "Flatten"
			icon_path = "res://addons/terrabrush/Assets/Icons/map_flatten.png"
			hint = "Even the layer out to the weight where the stroke began."
		Kind.NOISE:
			id = &"paint_noise"
			title = "Noise"
			icon_name = "NoiseTexture2D"
			hint = "Break the layer up with noise. Shift erases with noise."
	settings.clear()
	for option in options():
		settings[option.key] = option.default
	return self


func options() -> Array:
	match kind:
		Kind.PAINT:
			return [{"key": "target", "label": "Target Value", "type": "float", "min": 0.0, "max": 1.0, "step": 0.01, "default": 1.0}]
		Kind.SMOOTH:
			return [{"key": "kernel", "label": "Filter Kernel Size", "type": "int", "min": 1, "max": 16, "step": 1, "default": 2}]
		Kind.NOISE:
			return [
				{"key": "scale", "label": "Noise Scale", "type": "float", "min": 0.5, "max": 256.0, "step": 0.5, "default": 12.0},
				{"key": "seed", "label": "Seed", "type": "int", "min": 0, "max": 9999, "step": 1, "default": 3},
			]
	return []


func layer() -> Dictionary:
	return controller.paint_layer


func channel() -> int:
	return layer().get("kind", LandscapeData.Channel.SPLAT)


func margin() -> int:
	return int(settings.get("kernel", 1)) + 1


func begin_stroke(grid: Vector2, _invert: bool) -> void:
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_noise.seed = int(settings.get("seed", 3))
	_noise.frequency = 1.0 / maxf(settings.get("scale", 12.0), 0.001)
	var p := Vector2i(grid.round())
	var v := read_values(Rect2i(p, Vector2i.ONE))
	_target = v[0] if v.size() > 0 else 0.0


func dab(rect: Rect2i, mask: PackedFloat32Array, _grid: Vector2, invert: bool) -> void:
	if layer().is_empty():
		return
	var values := read_values(rect)
	var s := clampf(brush().strength, 0.0, 1.0)
	var out := values.duplicate()
	match kind:
		Kind.PAINT:
			var t: float = 0.0 if invert else settings.target
			for i in mask.size():
				out[i] = lerpf(values[i], t, mask[i] * s)
		Kind.SMOOTH:
			var blurred := box_blur(values, rect.size.x, rect.size.y, 1, 0, int(settings.kernel))
			for i in mask.size():
				out[i] = lerpf(values[i], blurred[i], mask[i] * minf(s * 1.5, 1.0))
		Kind.FLATTEN:
			for i in mask.size():
				out[i] = lerpf(values[i], _target, mask[i] * s)
		Kind.NOISE:
			var cell := world_scale()
			var i := 0
			for y in rect.size.y:
				for x in rect.size.x:
					if mask[i] > 0.0:
						var n := _noise.get_noise_2d((rect.position.x + x) * cell, (rect.position.y + y) * cell) * 0.5 + 0.5
						out[i] = clampf(values[i] + (n - 0.5) * mask[i] * s * (-1.0 if invert else 1.0), 0.0, 1.0)
					i += 1
	write_values(rect, out)


func read_values(rect: Rect2i) -> PackedFloat32Array:
	var d := data()
	var info := layer()
	var out := PackedFloat32Array()
	out.resize(rect.size.x * rect.size.y)
	if info.is_empty():
		return out
	var index: int = info.index
	match int(info.kind):
		LandscapeData.Channel.SPLAT:
			var raw := d.read(LandscapeData.Channel.SPLAT, index / 4, rect)
			for i in out.size():
				out[i] = raw[i * 4 + index % 4]
		LandscapeData.Channel.FOLIAGE, LandscapeData.Channel.WATER:
			var raw := d.read(int(info.kind), index, rect)
			for i in out.size():
				out[i] = raw[i * 4]
		LandscapeData.Channel.MASK:
			out = d.read(LandscapeData.Channel.MASK, index, rect)
	return out


func write_values(rect: Rect2i, values: PackedFloat32Array) -> void:
	var d := data()
	var info := layer()
	var index: int = info.index
	match int(info.kind):
		LandscapeData.Channel.SPLAT:
			write_weights(d, rect, index, values)
		LandscapeData.Channel.FOLIAGE:
			var raw := d.read(LandscapeData.Channel.FOLIAGE, index, rect)
			for i in values.size():
				raw[i * 4] = values[i]
				raw[i * 4 + 3] = values[i]
			d.write(LandscapeData.Channel.FOLIAGE, index, rect, raw)
		LandscapeData.Channel.WATER:
			var raw := d.read(LandscapeData.Channel.WATER, index, rect)
			for i in values.size():
				raw[i * 4] = values[i]
			d.write(LandscapeData.Channel.WATER, index, rect, raw)
		LandscapeData.Channel.MASK:
			d.write(LandscapeData.Channel.MASK, index, rect, values)


static func write_weights(d: LandscapeData, rect: Rect2i, texture: int, values: PackedFloat32Array) -> void:
	var count := d.texture_count
	if count == 0:
		return
	var maps: Array = []
	for s in d.splatmap_count:
		maps.append(d.read(LandscapeData.Channel.SPLAT, s, rect))
	var n := values.size()
	for i in n:
		var target := clampf(values[i], 0.0, 1.0)
		var others := 0.0
		for t in count:
			if t != texture:
				others += maps[t / 4][i * 4 + t % 4]
		var current: float = maps[texture / 4][i * 4 + texture % 4]
		if absf(target - current) < 1e-6 and absf(others + current - 1.0) < 1e-3:
			continue
		var rest := 1.0 - target
		if others > 1e-5:
			var k := rest / others
			for t in count:
				if t != texture:
					maps[t / 4][i * 4 + t % 4] *= k
		elif rest > 0.0:
			var fallback := 0 if texture != 0 else (1 if count > 1 else -1)
			if fallback >= 0:
				maps[fallback / 4][i * 4 + fallback % 4] = rest
			else:
				target = 1.0
		maps[texture / 4][i * 4 + texture % 4] = target
	for s in d.splatmap_count:
		d.write(LandscapeData.Channel.SPLAT, s, rect, maps[s])
