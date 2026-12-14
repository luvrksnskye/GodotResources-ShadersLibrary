# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_petals.gd
@tool
class_name LandscapePetals
extends Node3D

const SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_petals.gdshader")
const BURST_GROUP := &"landscape_burst_listeners"

@export_range(1, 3000) var count := 340:
	set(v):
		count = v
		_rebuild()
@export_range(5.0, 120.0, 1.0) var radius := 20.0:
	set(v):
		radius = v
		_bind()
@export var follow_grass := true:
	set(v):
		follow_grass = v
		_bind()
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
	add_to_group(BURST_GROUP)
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


func burst_material() -> ShaderMaterial:
	return material


func _bind() -> void:
	if _hub == null:
		_hub = _find_hub()
	if _hub == null or material == null:
		return
	_hub.bind_material(material)
	material.set_shader_parameter(&"radius", radius)
	if not follow_grass:
		return
	for node in _hub.get_children():
		if node is LandscapeGrass and node.material != null:
			var g: ShaderMaterial = node.material
			for pair in [[&"wind_direction", &"wind_direction"], [&"wind_speed", &"wind_speed"], [&"wind_scale", &"wind_scale"], [&"tip_color", &"color_a"], [&"root_color", &"color_b"]]:
				var v = g.get_shader_parameter(pair[0])
				if v != null:
					material.set_shader_parameter(pair[1], v)
			break


func _rebuild() -> void:
	if not is_inside_tree() or material == null:
		return
	if is_instance_valid(_node):
		_node.queue_free()
	var quad := QuadMesh.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = quad
	var n := maxi(int(count * float(Landscape.by_quality([0.3, 0.6, 1.0, 1.4]))), 1)
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
	_node = MultiMeshInstance3D.new()
	_node.multimesh = mm
	_node.top_level = true
	_node.material_override = material
	_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_node.custom_aabb = AABB(Vector3(-1e5, -1e4, -1e5), Vector3(2e5, 2e4, 2e5))
	add_child(_node, false, Node.INTERNAL_MODE_BACK)
	_bind()


func apply_quality() -> void:
	_rebuild()


func _process(_delta: float) -> void:
	if is_instance_valid(_node):
		_node.visible = preview_in_editor or not Engine.is_editor_hint()
