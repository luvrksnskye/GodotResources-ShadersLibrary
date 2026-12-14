# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_mask_layer.gd
@tool
class_name LandscapeMaskLayer
extends Resource

@export var name: StringName = &"mask"
@export var preview_color: Color = Color(0.35, 0.75, 1.0, 1.0)
@export_range(0.0, 1.0) var default_value: float = 0.0
@export var zone_images: Dictionary = {}


func get_image(zone_position: Vector2i) -> Image:
	return zone_images.get(zone_position)


func ensure_image(zone_position: Vector2i, size: int, data_path: String) -> Image:
	var image: Image = zone_images.get(zone_position)
	if image != null and image.get_width() == size:
		return image
	var created := Image.create_empty(size, size, false, Image.FORMAT_L8)
	created.fill(Color(default_value, default_value, default_value, 1.0))
	if image != null:
		var resized := image.duplicate()
		resized.resize(size, size, Image.INTERPOLATE_BILINEAR)
		created.copy_from(resized)
	if data_path != "":
		var path := data_path.path_join("Mask_%s_%d_%d.res" % [name, zone_position.x, zone_position.y])
		ResourceSaver.save(created, path)
		created = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)
	zone_images[zone_position] = created
	emit_changed()
	return created
