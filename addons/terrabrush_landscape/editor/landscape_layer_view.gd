# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Editor/landscape_layer_view.gd
@tool
extends MeshInstance3D

const SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_layer_view.gdshader")
const COPY_PARAMS: Array[StringName] = [&"HeightmapTextures", &"InitialCellWidth", &"OffsetPosition", &"ZonesSize", &"Resolution", &"ZonesMap", &"NumberOfZones", &"Splatmaps", &"WaterTextures", &"WaterFactor"]

var data: LandscapeData
var layer := {}
var _source: MeshInstance3D
var _material := ShaderMaterial.new()


func _ready() -> void:
	_material.shader = SHADER
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	visible = false


func show_layer(info: Dictionary, color: Color) -> void:
	layer = info
	visible = not info.is_empty() and data != null and data.is_valid()
	if not visible:
		return
	_material.set_shader_parameter(&"tint", Color(color, 0.72))
	_material.set_shader_parameter(&"layer_index", int(info.index))
	_material.set_shader_parameter(&"splatmaps_per_zone", maxi(data.splatmap_count, 1))
	match int(info.kind):
		LandscapeData.Channel.SPLAT:
			_material.set_shader_parameter(&"view_kind", 0)
		LandscapeData.Channel.WATER:
			_material.set_shader_parameter(&"view_kind", 2)
		LandscapeData.Channel.FOLIAGE:
			_material.set_shader_parameter(&"view_kind", 1)
			_material.set_shader_parameter(&"layer_index", 0)
			_material.set_shader_parameter(&"layers_per_zone", 1)
			var arrays: Array = data._foliage_arrays[info.index] if info.index < data._foliage_arrays.size() and data._foliage_arrays[info.index] != null else []
			_material.set_shader_parameter(&"LayerTextures", arrays[0] if not arrays.is_empty() else null)
		LandscapeData.Channel.MASK:
			_material.set_shader_parameter(&"view_kind", 1)
			_material.set_shader_parameter(&"layers_per_zone", maxi(data.masks.size(), 1))
			_material.set_shader_parameter(&"LayerTextures", data.mask_array())
	_sync()


func _process(_delta: float) -> void:
	if visible:
		_sync()


func _sync() -> void:
	if data == null or not is_instance_valid(data.terrain):
		visible = false
		return
	if not is_instance_valid(_source) or not _source.is_inside_tree():
		_source = _find_source()
		if _source == null:
			return
	mesh = _source.mesh
	global_transform = _source.global_transform
	var m = _source.material_override
	if m is ShaderMaterial:
		for p in COPY_PARAMS:
			var v = m.get_shader_parameter(p)
			if v != null:
				_material.set_shader_parameter(p, v)
	if int(layer.get("kind", -1)) == LandscapeData.Channel.MASK:
		_material.set_shader_parameter(&"LayerTextures", data.mask_array())


func _find_source() -> MeshInstance3D:
	var clip := data.terrain.find_children("*", "Clipmap", true, false)
	for c in clip:
		if not c.get_parent().is_class("Terrain"):
			continue
		for mi in c.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh != null and mi.material_override is ShaderMaterial:
				return mi
	return null
