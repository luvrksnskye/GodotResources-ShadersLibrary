# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape.gd
@tool
class_name Landscape
extends Node3D

signal heights_changed(world_rect: Rect2)
signal layers_changed(kind: int, index: int, world_rect: Rect2)
signal landscape_rebuilt

const LISTENER_GROUP := &"landscape_listeners"
const HUB_GROUP := &"landscape_hubs"
const SKY_GROUP := &"sky_time"
const FLOWER_SETS_SETTING := "terrabrush_landscape/flower_sets"
const DEFAULT_GRASS_SETTING := "terrabrush_landscape/default_grass"

enum Quality { LOW, MEDIUM, HIGH, ULTRA }

const QUALITY_GROUP := &"landscape_quality"
const QUALITY_SETTING := "rendering/landscape/quality"
const OCCLUDER := preload("res://addons/terrabrush_landscape/core/landscape_occluder.gd")

static var quality := -1
static var rain_now := 0.0
static var wetness_now := 0.0


static func find_sky(from: Node) -> Node:
	return from.get_tree().get_first_node_in_group(SKY_GROUP) if from.is_inside_tree() else null


static func flower_sets() -> Dictionary:
	var sets: Variant = ProjectSettings.get_setting(FLOWER_SETS_SETTING, {})
	return sets if sets is Dictionary else {}


static func default_grass() -> String:
	return str(ProjectSettings.get_setting(DEFAULT_GRASS_SETTING, ""))

@export var terrain_path: NodePath = NodePath("..")
@export var mask_layers: Array[LandscapeMaskLayer] = []
@export var bound_materials: Array[ShaderMaterial] = []
@export var rescue_falling_bodies := true
@export_range(0.0, 5.0, 0.05) var rescue_lift := 0.3
@export var follow_sky_rain := true
@export_range(1.0, 120.0, 0.5) var wet_seconds := 12.0
@export_range(1.0, 900.0, 1.0) var dry_seconds := 150.0
@export_range(0.0, 1.0, 0.01) var rain_override := 0.0
@export var terrain_occluder := true

var _data: LandscapeData
var _body_cache: Array = []
var _body_scan := 0
var _terrain: Node3D
var _save_kept: Array = []


func _enter_tree() -> void:
	add_to_group(HUB_GROUP)


func _ready() -> void:
	_connect_terrain()
	if not Engine.is_editor_hint():
		refresh.call_deferred()
		_place_bodies_on_ground.call_deferred()
		_build_occluder.call_deferred()
		LandscapeRenderQuality.apply.call_deferred(get_tree())


func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		_save_kept.clear()
		for material in bound_materials:
			_save_kept.append([material, LandscapeData.strip_runtime(material)])
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		for entry in _save_kept:
			LandscapeData.restore_runtime(entry[0], entry[1])
		_save_kept.clear()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var rain := rain_override
	if follow_sky_rain:
		var sky := Landscape.find_sky(self)
		if sky != null and sky.has_method(&"get_weather_value"):
			rain = maxf(rain, float(sky.get_weather_value("rain_intensity", 0.0)))
	var target := clampf(rain, 0.0, 1.0)
	var seconds := wet_seconds if target > wetness_now else dry_seconds
	wetness_now = move_toward(wetness_now, target, delta / maxf(seconds, 0.01))
	rain_now = rain
	RenderingServer.global_shader_parameter_set(&"landscape_rain", rain)
	RenderingServer.global_shader_parameter_set(&"landscape_wetness", wetness_now)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or not rescue_falling_bodies:
		return
	for body in _bodies():
		var h := get_height(body.global_position)
		if not is_nan(h) and body.global_position.y < h - 1.5:
			body.global_position.y = h + rescue_lift
			body.velocity = Vector3.ZERO


func _bodies() -> Array:
	var out: Array = []
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene == null:
		return out
	if _body_cache.is_empty() or _body_scan <= 0:
		_body_scan = 60
		_body_cache = scene.find_children("*", "CharacterBody3D", true, false)
	_body_scan -= 1
	for node in _body_cache:
		if is_instance_valid(node) and node.is_inside_tree():
			out.append(node)
	return out


func _place_bodies_on_ground() -> void:
	if not rescue_falling_bodies:
		return
	for body in _bodies():
		var h := get_height(body.global_position)
		if not is_nan(h) and body.global_position.y < h + 0.05:
			body.global_position.y = h + rescue_lift
			body.velocity = Vector3.ZERO


static func get_quality() -> int:
	if quality < 0:
		quality = clampi(int(ProjectSettings.get_setting(QUALITY_SETTING, Quality.HIGH)), 0, 3)
	return quality


static func set_quality(tree: SceneTree, level: int) -> void:
	quality = clampi(level, 0, 3)
	if tree != null:
		for node in tree.get_nodes_in_group(QUALITY_GROUP):
			if node.has_method(&"apply_quality"):
				node.apply_quality()
		LandscapeRenderQuality.apply(tree)


static func by_quality(values: Array) -> Variant:
	return values[get_quality()]


func _build_occluder() -> void:
	if not terrain_occluder or not ProjectSettings.get_setting("rendering/occlusion_culling/use_occlusion_culling", false):
		return
	var occ: OccluderInstance3D = OCCLUDER.new()
	occ.name = "TerrainOccluder"
	add_child(occ, false, Node.INTERNAL_MODE_BACK)
	if not occ.call(&"build", self):
		occ.queue_free()


func get_terrain() -> Node3D:
	if not is_instance_valid(_terrain):
		_connect_terrain()
	return _terrain


func get_data() -> LandscapeData:
	var t := get_terrain()
	if t == null:
		return null
	if _data == null or _data.terrain != t:
		_data = LandscapeData.new(t, mask_layers)
	return _data


func refresh() -> void:
	var data := get_data()
	if data == null:
		return
	data.masks = mask_layers
	data.refresh()
	bind_all()
	landscape_rebuilt.emit()


func bind_all() -> void:
	var data := get_data()
	if data == null:
		return
	for material in bound_materials:
		data.bind_material(material)
	for node in get_tree().get_nodes_in_group(LISTENER_GROUP) if is_inside_tree() else []:
		if node.has_method("_on_landscape_bind"):
			node._on_landscape_bind(self)


func bind_material(material: ShaderMaterial) -> void:
	var data := get_data()
	if data != null:
		data.bind_material(material)


func get_height(world_position: Vector3) -> float:
	var data := get_data()
	return data.height_at(world_position) if data != null else NAN


func get_normal(world_position: Vector3) -> Vector3:
	var data := get_data()
	if data == null:
		return Vector3.UP
	var e := data.cell_size(data.height_size)
	var l := get_terrain().to_local(world_position)
	var hl := data.height_local(l.x - e, l.z)
	var hr := data.height_local(l.x + e, l.z)
	var hb := data.height_local(l.x, l.z - e)
	var hf := data.height_local(l.x, l.z + e)
	if is_nan(hl) or is_nan(hr) or is_nan(hb) or is_nan(hf):
		return Vector3.UP
	return (get_terrain().global_basis * Vector3(hl - hr, 2.0 * e, hb - hf)).normalized()


func get_layer_weight(texture_index: int, world_position: Vector3) -> float:
	var data := get_data()
	if data == null or texture_index < 0 or texture_index >= data.texture_count:
		return 0.0
	var g := data.world_to_grid(world_position, data.zones_size)
	var p := Vector2i(roundi(g.x), roundi(g.y))
	var v := data.read(LandscapeData.Channel.SPLAT, texture_index / 4, Rect2i(p, Vector2i.ONE))
	return v[texture_index % 4]


func get_mask(mask_name: StringName, world_position: Vector3) -> float:
	var data := get_data()
	if data == null:
		return 0.0
	for i in mask_layers.size():
		if mask_layers[i] != null and mask_layers[i].name == mask_name:
			var g := data.world_to_grid(world_position, data.zones_size)
			var p := Vector2i(roundi(g.x), roundi(g.y))
			return data.read(LandscapeData.Channel.MASK, i, Rect2i(p, Vector2i.ONE))[0]
	return 0.0


func get_mask_index(mask_name: StringName) -> int:
	for i in mask_layers.size():
		if mask_layers[i] != null and mask_layers[i].name == mask_name:
			return i
	return -1


func get_world_rect() -> Rect2:
	var data := get_data()
	if data == null:
		return Rect2()
	var r := data.local_bounds()
	var o := get_terrain().global_position
	return Rect2(r.position + Vector2(o.x, o.z), r.size)


func notify_heights(world_rect: Rect2) -> void:
	heights_changed.emit(world_rect)


func notify_layers(kind: int, index: int, world_rect: Rect2) -> void:
	if kind == LandscapeData.Channel.MASK:
		bind_all()
	layers_changed.emit(kind, index, world_rect)


func _connect_terrain() -> void:
	var node := get_node_or_null(terrain_path)
	if node == null or not node.is_class("TerraBrush"):
		node = _find_terrain()
	if node == _terrain:
		return
	if is_instance_valid(_terrain) and _terrain.is_connected("TerrainLoaded", _on_terrain_loaded):
		_terrain.disconnect("TerrainLoaded", _on_terrain_loaded)
	_terrain = node
	_data = null
	if _terrain != null and not _terrain.is_connected("TerrainLoaded", _on_terrain_loaded):
		_terrain.connect("TerrainLoaded", _on_terrain_loaded)


func _find_terrain() -> Node3D:
	var p := get_parent()
	if p != null and p.is_class("TerraBrush"):
		return p
	if p != null:
		for child in p.get_children():
			if child.is_class("TerraBrush"):
				return child
	for child in get_children():
		if child.is_class("TerraBrush"):
			return child
	return null


func _on_terrain_loaded() -> void:
	refresh.call_deferred()


func _get_configuration_warnings() -> PackedStringArray:
	if get_terrain() == null:
		return PackedStringArray(["Landscape needs a TerraBrush node: make it a child of one, or set terrain_path."])
	return PackedStringArray()
