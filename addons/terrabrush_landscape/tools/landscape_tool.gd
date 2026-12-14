# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/landscape_tool.gd
@tool
class_name LandscapeTool
extends RefCounted

enum Mode { MANAGE, SCULPT, PAINT, FOLIAGE, WATER }

var id: StringName
var title := ""
var icon_name := ""
var icon_path := ""
var mode := Mode.SCULPT
var hint := ""
var uses_brush := true
var continuous := true
var settings := {}
var controller


func _init() -> void:
	for option in options():
		settings[option.key] = option.default


func options() -> Array:
	return []


func channel() -> int:
	return LandscapeData.Channel.HEIGHT


func channel_index() -> int:
	return 0


func margin() -> int:
	return 1


func begin_stroke(_grid: Vector2, _invert: bool) -> void:
	pass


func dab(_rect: Rect2i, _mask: PackedFloat32Array, _grid: Vector2, _invert: bool) -> void:
	pass


func end_stroke() -> void:
	pass


func handle_input(_event: InputEvent, _grid: Variant) -> bool:
	return false


func draw_gizmo(_gizmo) -> void:
	pass


func status() -> String:
	return ""


func data() -> LandscapeData:
	return controller.data


func brush() -> LandscapeBrush:
	return controller.brush


func world_scale() -> float:
	return data().cell_size(data().grid_size(channel()))


static func box_blur(src: PackedFloat32Array, w: int, h: int, stride: int, offset: int, radius: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(w * h)
	var tmp := PackedFloat32Array()
	tmp.resize(w * h)
	for y in h:
		var acc := 0.0
		var count := 0
		for x in mini(radius, w - 1) + 1:
			acc += src[(y * w + x) * stride + offset]
			count += 1
		for x in w:
			tmp[y * w + x] = acc / count
			var add := x + radius + 1
			var rem := x - radius
			if add < w:
				acc += src[(y * w + add) * stride + offset]
				count += 1
			if rem >= 0:
				acc -= src[(y * w + rem) * stride + offset]
				count -= 1
	for x in w:
		var acc := 0.0
		var count := 0
		for y in mini(radius, h - 1) + 1:
			acc += tmp[y * w + x]
			count += 1
		for y in h:
			out[y * w + x] = acc / count
			var add := y + radius + 1
			var rem := y - radius
			if add < h:
				acc += tmp[add * w + x]
				count += 1
			if rem >= 0:
				acc -= tmp[rem * w + x]
				count -= 1
	return out


static func sample(values: PackedFloat32Array, w: int, h: int, stride: int, x: float, y: float) -> float:
	x = clampf(x, 0.0, w - 1.001)
	y = clampf(y, 0.0, h - 1.001)
	var x0 := int(x)
	var y0 := int(y)
	var fx := x - x0
	var fy := y - y0
	var a := values[(y0 * w + x0) * stride]
	var b := values[(y0 * w + x0 + 1) * stride]
	var c := values[((y0 + 1) * w + x0) * stride]
	var d := values[((y0 + 1) * w + x0 + 1) * stride]
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)
