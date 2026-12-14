# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Editor/landscape_brush.gd
@tool
class_name LandscapeBrush
extends RefCounted

signal changed

enum Falloff { SMOOTH, LINEAR, SPHERICAL, TIP }

const ALPHA_FOLDER := "res://addons/terrabrush/Assets/Brushes"

var size := 24.0:
	set(v):
		size = clampf(v, 1.0, 4096.0)
		changed.emit()
var strength := 0.35:
	set(v):
		strength = clampf(v, 0.0, 1.0)
		changed.emit()
var falloff := 0.5:
	set(v):
		falloff = clampf(v, 0.0, 1.0)
		changed.emit()
var falloff_type := Falloff.SMOOTH:
	set(v):
		falloff_type = v
		changed.emit()
var spacing := 0.15:
	set(v):
		spacing = clampf(v, 0.02, 2.0)
		changed.emit()
var alpha_index := -1:
	set(v):
		alpha_index = v
		_alpha = _load_alpha(v)
		changed.emit()
var alpha_rotation := 0.0:
	set(v):
		alpha_rotation = wrapf(v, -PI, PI)
		changed.emit()
var alpha_uses_falloff := true

var _alpha: Image
var _alpha_paths: PackedStringArray = []


func radius() -> float:
	return size * 0.5


func inner_radius() -> float:
	return radius() * (1.0 - falloff)


func alpha_names() -> PackedStringArray:
	_scan_alphas()
	var names := PackedStringArray()
	for p in _alpha_paths:
		names.append(p.get_file().get_basename().capitalize())
	return names


func alpha_texture(index: int) -> Texture2D:
	_scan_alphas()
	if index < 0 or index >= _alpha_paths.size():
		return null
	return load(_alpha_paths[index])


func falloff_value(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	match falloff_type:
		Falloff.LINEAR:
			return 1.0 - t
		Falloff.SPHERICAL:
			return sqrt(maxf(0.0, 1.0 - t * t))
		Falloff.TIP:
			var u := 1.0 - t
			return 1.0 - sqrt(maxf(0.0, 1.0 - u * u))
	return 1.0 - t * t * (3.0 - 2.0 * t)


func weight(distance: float, r: float) -> float:
	if distance >= r:
		return 0.0
	var inner := r * (1.0 - falloff)
	if distance <= inner:
		return 1.0
	return falloff_value((distance - inner) / maxf(r - inner, 1e-5))


func mask(rect: Rect2i, center: Vector2, r: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(rect.size.x * rect.size.y)
	var aw := 0
	var ah := 0
	if _alpha != null:
		aw = _alpha.get_width()
		ah = _alpha.get_height()
	var cs := cos(-alpha_rotation)
	var sn := sin(-alpha_rotation)
	var i := 0
	for y in rect.size.y:
		var dy := float(rect.position.y + y) - center.y
		for x in rect.size.x:
			var dx := float(rect.position.x + x) - center.x
			var w := 0.0
			if _alpha != null:
				var u := (dx * cs - dy * sn) / (2.0 * r) + 0.5
				var v := (dx * sn + dy * cs) / (2.0 * r) + 0.5
				if u >= 0.0 and v >= 0.0 and u < 1.0 and v < 1.0:
					var c := _alpha.get_pixel(int(u * aw), int(v * ah))
					w = c.a * c.r
					if alpha_uses_falloff:
						w *= weight(sqrt(dx * dx + dy * dy), r * 1.4142)
			else:
				w = weight(sqrt(dx * dx + dy * dy), r)
			out[i] = w
			i += 1
	return out


func save_state() -> Dictionary:
	return {"size": size, "strength": strength, "falloff": falloff, "falloff_type": falloff_type, "spacing": spacing, "alpha_index": alpha_index, "alpha_rotation": alpha_rotation}


func load_state(state: Dictionary) -> void:
	for key in state.keys():
		if key in self:
			set(key, state[key])


func _scan_alphas() -> void:
	if not _alpha_paths.is_empty():
		return
	var dir := DirAccess.open(ALPHA_FOLDER)
	if dir == null:
		return
	for file in dir.get_files():
		if file.get_extension().to_lower() == "png":
			_alpha_paths.append(ALPHA_FOLDER.path_join(file))
	_alpha_paths.sort()


func _load_alpha(index: int) -> Image:
	var tex := alpha_texture(index)
	if tex == null:
		return null
	var image := tex.get_image()
	if image == null:
		return null
	image = image.duplicate()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	if not image.detect_alpha():
		for y in image.get_height():
			for x in image.get_width():
				var c := image.get_pixel(x, y)
				image.set_pixel(x, y, Color(1, 1, 1, c.r))
	else:
		for y in image.get_height():
			for x in image.get_width():
				var c := image.get_pixel(x, y)
				image.set_pixel(x, y, Color(1, 1, 1, c.a * maxf(c.r, maxf(c.g, c.b))))
	return image
