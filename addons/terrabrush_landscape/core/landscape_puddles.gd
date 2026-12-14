# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_puddles.gd
@tool
class_name LandscapePuddles
extends MeshInstance3D

const SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_puddles.gdshader")
const COPY_PARAMS: Array[StringName] = [&"HeightmapTextures", &"InitialCellWidth", &"OffsetPosition", &"ZonesSize", &"Resolution", &"ZonesMap", &"NumberOfZones", &"WaterTextures", &"WaterFactor"]

@export var mask_name: StringName = &"puddles"
@export_range(0.0, 1.0) var rain := 0.0:
	set(v):
		rain = v
		if puddle_material != null:
			puddle_material.set_shader_parameter(&"rain", v)
@export var puddle_material: ShaderMaterial

var _hub: Landscape
var _source: MeshInstance3D
var _save_kept := {}
var _save_mesh: Mesh


func _ready() -> void:
	add_to_group(Landscape.LISTENER_GROUP)
	add_to_group(&"landscape_splash_listeners")
	if puddle_material == null:
		puddle_material = ShaderMaterial.new()
		puddle_material.shader = SHADER
	material_override = puddle_material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	puddle_material.set_shader_parameter(&"rain", rain)
	_on_landscape_bind(null)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		_save_kept = LandscapeData.strip_runtime(puddle_material)
		_save_mesh = mesh
		mesh = null
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		LandscapeData.restore_runtime(puddle_material, _save_kept)
		if mesh == null:
			mesh = _save_mesh
		_save_kept = {}
		_save_mesh = null


func splash_material() -> ShaderMaterial:
	return puddle_material


func _find_hub() -> Landscape:
	var p := get_parent()
	while p != null:
		if p is Landscape:
			return p
		for c in p.get_children():
			if c is Landscape:
				return c
		p = p.get_parent()
	return null


func _on_landscape_bind(_landscape) -> void:
	_hub = _find_hub()
	if _hub == null or puddle_material == null:
		return
	_hub.bind_material(puddle_material)
	puddle_material.set_shader_parameter(&"mask_index", maxi(_hub.get_mask_index(mask_name), 0))
	_source = null


func _process(_delta: float) -> void:
	if _hub == null:
		_on_landscape_bind(null)
		if _hub == null:
			return
	var data := _hub.get_data()
	if data == null or not is_instance_valid(data.terrain):
		return
	if not is_instance_valid(_source) or not _source.is_inside_tree():
		_source = null
		for clip in data.terrain.find_children("*", "Clipmap", true, false):
			if not clip.get_parent().is_class("Terrain") or clip.is_queued_for_deletion():
				continue
			for mi in clip.find_children("*", "MeshInstance3D", true, false):
				if mi.mesh != null and mi.material_override is ShaderMaterial:
					_source = mi
		if _source == null:
			return
		_hub.bind_material(puddle_material)
	mesh = _source.mesh
	global_transform = _source.global_transform
	var m = _source.material_override
	for p in COPY_PARAMS:
		var v = m.get_shader_parameter(p)
		if v != null:
			puddle_material.set_shader_parameter(p, v)
	if data.mask_array() != null:
		puddle_material.set_shader_parameter(&"LandscapeMasks", data.mask_array())
