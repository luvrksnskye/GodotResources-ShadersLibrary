# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Editor/landscape_stroke.gd
@tool
class_name LandscapeStroke
extends RefCounted

var name := "Landscape Stroke"
var _snapshots := {}
var _rects := {}


func touch(image: Image, rect: Rect2i) -> void:
	if not _snapshots.has(image):
		_snapshots[image] = image.duplicate()
		_rects[image] = rect
	else:
		_rects[image] = (_rects[image] as Rect2i).merge(rect)


func is_empty() -> bool:
	return _snapshots.is_empty()


func build() -> Array:
	var patches: Array = []
	for image in _snapshots.keys():
		var rect: Rect2i = _rects[image]
		var before: Image = _snapshots[image]
		if before.get_size() != image.get_size():
			continue
		patches.append({"image": image, "position": rect.position, "before": before.get_region(rect), "after": image.get_region(rect)})
	_snapshots.clear()
	_rects.clear()
	return patches


static func apply(patches: Array, use_after: bool) -> Array:
	var touched: Array = []
	for patch in patches:
		var image: Image = patch.image
		var source: Image = patch.after if use_after else patch.before
		if patch.position.x + source.get_width() > image.get_width() or patch.position.y + source.get_height() > image.get_height():
			continue
		image.blit_rect(source, Rect2i(Vector2i.ZERO, source.get_size()), patch.position)
		touched.append(image)
	return touched
