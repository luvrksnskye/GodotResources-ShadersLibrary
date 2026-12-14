# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_water_vapor.gd
@tool
class_name LandscapeWaterVapor
extends Node3D

const SHADER := preload("res://addons/terrabrush_landscape/shaders/water_vapor.gdshader")

@export_range(1, 200) var max_wisps := 48
@export_range(4.0, 80.0, 1.0) var radius := 20.0
@export_range(0.0, 20.0, 0.1) var wisps_per_second := 12.0
@export_range(0.0, 2.0, 0.01) var dawn_amount := 1.0
@export_range(0.0, 2.0, 0.01) var day_amount := 0.12
@export_range(0.0, 2.0, 0.01) var dusk_amount := 0.4
@export_range(0.0, 2.0, 0.01) var night_amount := 0.6
@export var preview_in_editor := false

var _node: MultiMeshInstance3D
var _wisps: Array = []
var _clock := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group(Landscape.QUALITY_GROUP)
	_rng.randomize()
	_build()


func apply_quality() -> void:
	_build()


func _build() -> void:
	if not is_inside_tree():
		return
	if is_instance_valid(_node):
		_node.queue_free()
	_wisps.clear()
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 14
	ball.rings = 7
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = ball
	mm.instance_count = maxi(int(max_wisps * float(Landscape.by_quality([0.3, 0.6, 1.0, 1.3]))), 1)
	mm.visible_instance_count = 0
	_node = MultiMeshInstance3D.new()
	_node.multimesh = mm
	_node.top_level = true
	_node.material_override = mat
	_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_node.custom_aabb = AABB(Vector3(-1e5, -1e4, -1e5), Vector3(2e5, 2e4, 2e5))
	add_child(_node, false, Node.INTERNAL_MODE_BACK)


func _amount() -> float:
	var sky := Landscape.find_sky(self)
	var w := Vector4(0.0, 1.0, 0.0, 0.0)
	if sky != null and sky.has_method(&"get_phase_weights"):
		w = sky.get_phase_weights()
	return w.x * dawn_amount + w.y * day_amount + w.z * dusk_amount + w.w * night_amount + Landscape.wetness_now * 0.5 + Landscape.rain_now * 0.3


func _process(delta: float) -> void:
	if not is_instance_valid(_node):
		return
	var show := preview_in_editor or not Engine.is_editor_hint()
	_node.visible = show
	if not show:
		return
	var cam := get_viewport().get_camera_3d()
	if Engine.is_editor_hint():
		cam = EditorInterface.get_editor_viewport_3d(0).get_camera_3d()
	if cam == null:
		return
	var waters := get_tree().get_nodes_in_group(LandscapeWaterBody.GROUP)
	var mm := _node.multimesh
	if not waters.is_empty():
		_clock += delta * wisps_per_second * clampf(_amount(), 0.0, 2.0)
		var tries := 0
		while _clock >= 1.0 and _wisps.size() < mm.instance_count and tries < 8:
			tries += 1
			var c := cam.global_position
			var p := Vector3(c.x + _rng.randf_range(-radius, radius), 0.0, c.z + _rng.randf_range(-radius, radius))
			for w in waters:
				var s: float = w.surface_at(p)
				if not is_nan(s):
					p.y = s
					_clock -= 1.0
					_wisps.append({"p": p, "age": 0.0, "life": _rng.randf_range(4.0, 7.0), "size": _rng.randf_range(2.6, 5.0), "seed": _rng.randf(), "drift": Vector2(_rng.randf_range(-0.2, 0.2), _rng.randf_range(-0.2, 0.2))})
					break
		_clock = minf(_clock, 2.0)
	var keep: Array = []
	for wisp in _wisps:
		wisp.age += delta
		if wisp.age < wisp.life:
			keep.append(wisp)
	_wisps = keep
	mm.visible_instance_count = _wisps.size()
	for i in _wisps.size():
		var wisp: Dictionary = _wisps[i]
		var k: float = wisp.age / wisp.life
		var rise: float = k * 3.2
		var p: Vector3 = wisp.p + Vector3(wisp.drift.x * wisp.age, rise, wisp.drift.y * wisp.age)
		var sz: float = wisp.size * lerpf(0.5, 1.2, k)
		var b := Basis(Vector3.UP, wisp.seed * TAU + k * 0.8).scaled(Vector3(sz, sz * lerpf(0.35, 0.9, k), sz * 0.8))
		mm.set_instance_transform(i, Transform3D(b, p))
		mm.set_instance_custom_data(i, Color(smoothstep(0.0, 0.25, k) * (1.0 - smoothstep(0.55, 1.0, k)), wisp.seed, 0.0, 0.0))
