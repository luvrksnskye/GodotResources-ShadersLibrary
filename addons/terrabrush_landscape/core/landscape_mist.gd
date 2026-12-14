# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_mist.gd
@tool
class_name LandscapeMist
extends Node3D

const SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_mist.gdshader")

@export_range(10.0, 300.0, 1.0) var radius := 90.0:
	set(v):
		radius = v
		_rebuild()
@export_range(1, 12) var layers := 6:
	set(v):
		layers = v
		_rebuild()
@export_range(0.25, 8.0, 0.05) var grid_step := 2.0:
	set(v):
		grid_step = v
		_rebuild()
@export var material: ShaderMaterial:
	set(v):
		material = v
		_rebuild()
@export var preview_in_editor := true

var _node: MultiMeshInstance3D
var _hub: Landscape


func _ready() -> void:
	add_to_group(Landscape.LISTENER_GROUP)
	add_to_group(Landscape.QUALITY_GROUP)
	if material == null:
		material = ShaderMaterial.new()
		material.shader = SHADER
	_rebuild()


func _find_hub() -> Landscape:
	var p := get_parent()
	while p != null:
		if p is Landscape:
			return p
		p = p.get_parent()
	return null


func _on_landscape_bind(_landscape: Landscape) -> void:
	_bind()


func _bind() -> void:
	if _hub == null:
		_hub = _find_hub()
	if _hub != null and material != null:
		_hub.bind_material(material)
		material.set_shader_parameter(&"radius", radius)
		material.set_shader_parameter(&"layer_count", maxi(int(round(layers * float(Landscape.by_quality([0.4, 0.6, 0.85, 1.2])))), 1))


func _rebuild() -> void:
	if not is_inside_tree() or material == null:
		return
	if is_instance_valid(_node):
		_node.queue_free()
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	var cells := maxi(int(radius * 2.0 / grid_step), 1)
	plane.subdivide_width = cells
	plane.subdivide_depth = cells
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = plane
	var n := maxi(int(round(layers * float(Landscape.by_quality([0.4, 0.6, 0.85, 1.2])))), 1)
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(float(i) / maxf(n - 1, 1), 0.0, 0.0, 0.0))
	_node = MultiMeshInstance3D.new()
	_node.multimesh = mm
	_node.top_level = true
	_node.material_override = material
	_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_node.custom_aabb = AABB(Vector3(-radius, -500.0, -radius), Vector3(radius * 2.0, 1500.0, radius * 2.0))
	add_child(_node, false, Node.INTERNAL_MODE_BACK)
	_bind()


func apply_quality() -> void:
	_rebuild()


func _process(_delta: float) -> void:
	if not is_instance_valid(_node):
		return
	_node.visible = preview_in_editor or not Engine.is_editor_hint()
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	if Engine.is_editor_hint():
		cam = EditorInterface.get_editor_viewport_3d(0).get_camera_3d()
	if cam == null:
		return
	var p := cam.global_position
	var snap := grid_step
	_node.global_position = Vector3(roundf(p.x / snap) * snap, 0.0, roundf(p.z / snap) * snap)
