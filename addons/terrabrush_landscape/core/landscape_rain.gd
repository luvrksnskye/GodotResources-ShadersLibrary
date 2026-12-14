# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_rain.gd
@tool
class_name LandscapeRain
extends Node3D

const SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_rain.gdshader")
const SPLASH_SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_rain_splash.gdshader")

@export_range(1, 8000) var count := 2200:
	set(v):
		count = v
		_rebuild()
@export var material: ShaderMaterial:
	set(v):
		material = v
		_rebuild()
@export_range(0.0, 1.0, 0.01) var force_rain := 0.0:
	set(v):
		force_rain = v
		if material != null:
			material.set_shader_parameter(&"intensity_override", v)
@export_range(0, 2000) var splashes := 420:
	set(v):
		splashes = v
		_rebuild()
@export var preview_in_editor := false

var _node: MultiMeshInstance3D
var _splash_nodes: Array[MultiMeshInstance3D] = []
var _ring_material: ShaderMaterial
var _glint_material: ShaderMaterial
var _hub: Landscape


func _ready() -> void:
	add_to_group(Landscape.LISTENER_GROUP)
	add_to_group(Landscape.QUALITY_GROUP)
	if material == null:
		material = ShaderMaterial.new()
		material.shader = SHADER
	material.set_shader_parameter(&"intensity_override", force_rain)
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
		for m in [_ring_material, _glint_material]:
			if m != null:
				_hub.bind_material(m)


func _rebuild() -> void:
	if not is_inside_tree() or material == null:
		return
	if is_instance_valid(_node):
		_node.queue_free()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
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
	for node in _splash_nodes:
		if is_instance_valid(node):
			node.queue_free()
	_splash_nodes.clear()
	var sn := int(splashes * float(Landscape.by_quality([0.25, 0.6, 1.0, 1.3])))
	if sn > 0:
		if _ring_material == null:
			_ring_material = ShaderMaterial.new()
			_ring_material.shader = SPLASH_SHADER
			_glint_material = ShaderMaterial.new()
			_glint_material.shader = SPLASH_SHADER
			_glint_material.set_shader_parameter(&"glint", true)
		for m in [_ring_material, _glint_material]:
			_splash_nodes.append(_multimesh(m, sn))
	_bind()


func _multimesh(m: ShaderMaterial, n: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.top_level = true
	node.material_override = m
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	node.custom_aabb = AABB(Vector3(-1e5, -1e4, -1e5), Vector3(2e5, 2e4, 2e5))
	add_child(node, false, Node.INTERNAL_MODE_BACK)
	return node


func apply_quality() -> void:
	_rebuild()


func _process(_delta: float) -> void:
	var on := (preview_in_editor or not Engine.is_editor_hint()) and (Landscape.rain_now > 0.01 or force_rain > 0.0)
	if is_instance_valid(_node):
		_node.visible = on
	for node in _splash_nodes:
		if is_instance_valid(node):
			node.visible = on
	for m in [_ring_material, _glint_material]:
		if m != null:
			m.set_shader_parameter(&"intensity_override", force_rain)
