# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/hydro_erosion_tool.gd
@tool
extends LandscapeTool

var _rng := RandomNumberGenerator.new()


func _init() -> void:
	id = &"hydro_erosion"
	title = "Hydro Erosion"
	icon_path = "res://addons/terrabrush/Assets/Icons/water_add.png"
	hint = "Rain carves gullies and deposits sediment in the valleys."
	super()


func options() -> Array:
	return [
		{"key": "rain", "label": "Rain Amount", "type": "int", "min": 8, "max": 2000, "step": 1, "default": 160},
		{"key": "capacity", "label": "Sediment Capacity", "type": "float", "min": 0.5, "max": 16.0, "step": 0.1, "default": 4.0},
		{"key": "erode", "label": "Erosion Speed", "type": "float", "min": 0.01, "max": 1.0, "step": 0.01, "default": 0.3},
		{"key": "deposit", "label": "Deposition Speed", "type": "float", "min": 0.01, "max": 1.0, "step": 0.01, "default": 0.3},
		{"key": "evaporation", "label": "Evaporation", "type": "float", "min": 0.0, "max": 0.5, "step": 0.005, "default": 0.02},
		{"key": "inertia", "label": "Inertia", "type": "float", "min": 0.0, "max": 0.95, "step": 0.01, "default": 0.1},
		{"key": "lifetime", "label": "Droplet Lifetime", "type": "int", "min": 4, "max": 120, "step": 1, "default": 40},
	]


func margin() -> int:
	return 2


func begin_stroke(_grid: Vector2, _invert: bool) -> void:
	_rng.randomize()


func dab(rect: Rect2i, mask: PackedFloat32Array, grid: Vector2, _invert: bool) -> void:
	var d := data()
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var w := rect.size.x
	var hh := rect.size.y
	var heights := PackedFloat32Array()
	heights.resize(w * hh)
	for i in heights.size():
		heights[i] = h[i * 2]
	var original := heights.duplicate()
	var cell := d.cell_size(d.height_size)
	var r := brush().radius() / cell
	var drops := int(settings.rain * clampf(brush().strength * 2.0, 0.05, 2.0))
	var center := grid - Vector2(rect.position)
	var inertia: float = settings.inertia
	var cap_k: float = settings.capacity
	var erode_k: float = settings.erode
	var deposit_k: float = settings.deposit
	var evap: float = settings.evaporation
	for n in drops:
		var ang := _rng.randf() * TAU
		var rad := sqrt(_rng.randf()) * r
		var px := center.x + cos(ang) * rad
		var py := center.y + sin(ang) * rad
		var dx := 0.0
		var dy := 0.0
		var speed := 1.0
		var water := 1.0
		var sediment := 0.0
		for step in int(settings.lifetime):
			var ix := int(px)
			var iy := int(py)
			if ix < 1 or iy < 1 or ix >= w - 2 or iy >= hh - 2:
				break
			var fx := px - ix
			var fy := py - iy
			var i00 := iy * w + ix
			var h00 := heights[i00]
			var h10 := heights[i00 + 1]
			var h01 := heights[i00 + w]
			var h11 := heights[i00 + w + 1]
			var gx := (h10 - h00) * (1.0 - fy) + (h11 - h01) * fy
			var gy := (h01 - h00) * (1.0 - fx) + (h11 - h10) * fx
			var hcur := lerpf(lerpf(h00, h10, fx), lerpf(h01, h11, fx), fy)
			dx = dx * inertia - gx * (1.0 - inertia)
			dy = dy * inertia - gy * (1.0 - inertia)
			var dl := sqrt(dx * dx + dy * dy)
			if dl < 1e-6:
				var a2 := _rng.randf() * TAU
				dx = cos(a2)
				dy = sin(a2)
			else:
				dx /= dl
				dy /= dl
			var nx := px + dx
			var ny := py + dy
			if nx < 1.0 or ny < 1.0 or nx >= w - 2 or ny >= hh - 2:
				break
			var nix := int(nx)
			var niy := int(ny)
			var nfx := nx - nix
			var nfy := ny - niy
			var j := niy * w + nix
			var hnew := lerpf(lerpf(heights[j], heights[j + 1], nfx), lerpf(heights[j + w], heights[j + w + 1], nfx), nfy)
			var dh := hnew - hcur
			var capacity := maxf(-dh * speed * water * cap_k, 0.01 * cell)
			var amount := 0.0
			if sediment > capacity or dh > 0.0:
				amount = minf(dh, sediment) if dh > 0.0 else (sediment - capacity) * deposit_k
				sediment -= amount
			else:
				amount = -minf((capacity - sediment) * erode_k, -dh)
				sediment -= amount
			heights[i00] += amount * (1.0 - fx) * (1.0 - fy)
			heights[i00 + 1] += amount * fx * (1.0 - fy)
			heights[i00 + w] += amount * (1.0 - fx) * fy
			heights[i00 + w + 1] += amount * fx * fy
			speed = sqrt(maxf(speed * speed - dh * 4.0, 0.0))
			water *= 1.0 - evap
			px = nx
			py = ny
	for i in heights.size():
		h[i * 2] = lerpf(original[i], heights[i], mask[i])
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
