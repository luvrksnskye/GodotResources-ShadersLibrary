# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_foliage_type.gd
@tool
class_name LandscapeFoliageType
extends Resource

@export var source: Resource:
	set(v):
		source = v
		_parts = []
		emit_changed()
@export var display_name := ""
@export var center_pivot := false:
	set(v):
		center_pivot = v
		_parts = []
		emit_changed()

@export_group("Painting")
@export_range(0.01, 2000.0, 0.01, "or_greater") var density := 20.0
@export_range(0.0, 50.0, 0.01, "or_greater") var radius := 1.0
@export_range(0.01, 20.0, 0.01, "or_greater") var scale_min := 0.8
@export_range(0.01, 20.0, 0.01, "or_greater") var scale_max := 1.2
@export var random_yaw := true
@export_range(0.0, 1.0) var align_to_normal := 0.0
@export_range(0.0, 45.0) var random_pitch := 0.0
@export var z_offset_min := 0.0
@export var z_offset_max := 0.0

@export_group("Filters")
@export_range(0.0, 90.0) var slope_min := 0.0
@export_range(0.0, 90.0) var slope_max := 45.0
@export var height_min := -100000.0
@export var height_max := 100000.0
@export var layer_index := -1
@export_range(0.0, 1.0) var layer_min_weight := 0.5
@export var avoid_holes := true

@export_group("Instance Settings")
@export var cast_shadow := true
@export_range(0.0, 5000.0, 1.0, "or_greater") var cull_distance := 250.0
@export_range(0.0, 20.0, 0.01, "or_greater") var collision_radius := 0.0
@export_range(0.0, 100.0, 0.01, "or_greater") var collision_height := 4.0

var _parts: Array = []


func label() -> String:
	if display_name != "":
		return display_name
	if source != null and source.resource_path != "":
		return source.resource_path.get_file().get_basename().capitalize()
	return "Foliage"


func get_parts() -> Array:
	if not _parts.is_empty() or source == null:
		return _parts
	if source is Mesh:
		_parts = [[source, Transform3D.IDENTITY, null]]
	elif source is PackedScene:
		var node: Node = source.instantiate()
		_collect(node, Transform3D.IDENTITY, true)
		node.free()
	if center_pivot and not _parts.is_empty():
		var box := AABB()
		for i in _parts.size():
			var b: AABB = _parts[i][1] * (_parts[i][0] as Mesh).get_aabb()
			box = b if i == 0 else box.merge(b)
		var shift := Transform3D(Basis.IDENTITY, -Vector3(box.get_center().x, box.position.y, box.get_center().z))
		for part in _parts:
			part[1] = shift * part[1]
	return _parts


func _collect(node: Node, xform: Transform3D, is_root: bool) -> void:
	var local := xform
	if node is Node3D and not is_root:
		local = xform * node.transform
	if node is MeshInstance3D and node.mesh != null and node.visible:
		var mesh: Mesh = node.mesh
		var has_override := false
		for s in mesh.get_surface_count():
			if node.get_surface_override_material(s) != null:
				has_override = true
		if has_override:
			mesh = mesh.duplicate()
			for s in mesh.get_surface_count():
				var m: Material = node.get_surface_override_material(s)
				if m != null:
					mesh.surface_set_material(s, m)
		_parts.append([mesh, local, node.material_override])
	for child in node.get_children():
		_collect(child, local, false)
