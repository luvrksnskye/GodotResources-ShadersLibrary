# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_god_rays.gd
@tool
class_name LandscapeGodRays
extends Node3D

const SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_god_rays.gdshader")

@export_range(1, 64) var count := 20:
	set(v):
		count = v
		_rebuild()
@export_range(5.0, 120.0, 1.0) var radius := 38.0
@export_range(5.0, 120.0, 1.0) var ray_length := 46.0
@export_range(0.2, 20.0, 0.1) var ray_width := 2.2
@export_range(0.0, 3.0, 0.01) var dawn_amount := 0.24
@export_range(0.0, 3.0, 0.01) var day_amount := 0.18
@export_range(0.0, 3.0, 0.01) var dusk_amount := 0.33
@export_range(0.0, 3.0, 0.01) var night_amount := 0.1
@export var dawn_tint := Color(1.0, 0.78, 0.66)
@export var dusk_tint := Color(1.0, 0.7, 0.45)
@export var night_tint := Color(0.62, 0.74, 1.0)
@export var preview_in_editor := true

var _node: MultiMeshInstance3D
var _mat: ShaderMaterial
var _seeds: Array = []


func _ready() -> void:
	add_to_group(Landscape.QUALITY_GROUP)
	_rebuild()


func apply_quality() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if is_instance_valid(_node):
		_node.queue_free()
	var tube := CylinderMesh.new()
	tube.top_radius = 0.5
	tube.bottom_radius = 0.5
	tube.height = 1.0
	tube.radial_segments = 12
	tube.rings = 2
	tube.cap_top = false
	tube.cap_bottom = false
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	var n := maxi(int(count * float(Landscape.by_quality([0.35, 0.6, 1.0, 1.3]))), 1)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = tube
	mm.instance_count = n
	var rng := RandomNumberGenerator.new()
	rng.seed = 7717
	_seeds.clear()
	for i in n:
		_seeds.append(Vector3(rng.randf(), rng.randf(), rng.randf()))
	_node = MultiMeshInstance3D.new()
	_node.multimesh = mm
	_node.top_level = true
	_node.material_override = _mat
	_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_node.custom_aabb = AABB(Vector3(-1e5, -1e4, -1e5), Vector3(2e5, 2e4, 2e5))
	add_child(_node, false, Node.INTERNAL_MODE_BACK)


func _process(_delta: float) -> void:
	if not is_instance_valid(_node):
		return
	_node.visible = preview_in_editor or not Engine.is_editor_hint()
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	if Engine.is_editor_hint():
		cam = EditorInterface.get_editor_viewport_3d(0).get_camera_3d()
	if cam == null:
		return
	var w = RenderingServer.global_shader_parameter_get(&"sky_phase_weights") if Engine.is_editor_hint() else null
	var sun := Vector3(0.3, 0.8, 0.2)
	var moon := Vector3(-0.3, 0.7, -0.2)
	var sky := Landscape.find_sky(self)
	if sky != null:
		w = sky.get_phase_weights() if sky.has_method(&"get_phase_weights") else w
		if sky.get("current_sun_dir") != null:
			sun = sky.current_sun_dir
		if sky.get("current_moon_dir") != null:
			moon = sky.current_moon_dir
	var pw: Vector4 = w if w is Vector4 else Vector4(0.0, 1.0, 0.0, 0.0)
	var night := pw.w
	var use_sun := sun.y > 0.02 and night < 0.5
	var dir: Vector3 = (sun if use_sun else moon).normalized()
	var swap := smoothstep(0.02, 0.15, sun.y) * (1.0 - smoothstep(0.35, 0.5, night)) if use_sun else smoothstep(0.5, 0.65, night) * smoothstep(0.02, 0.15, moon.y)
	if dir.y < 0.05:
		dir = Vector3(dir.x, 0.05, dir.z).normalized()
	var low := 1.0 - smoothstep(0.2, 0.8, dir.y)
	var amount := (pw.x * dawn_amount + pw.y * day_amount * (0.5 + low) + pw.z * dusk_amount + night * night_amount) * swap
	var tint := dawn_tint * pw.x + Color.WHITE * pw.y + dusk_tint * pw.z + night_tint * night
	_mat.set_shader_parameter(&"intensity", amount * 0.6)
	_mat.set_shader_parameter(&"tint", tint)
	_mat.set_shader_parameter(&"tint_mix", lerpf(0.35, 0.8, night))
	var mm := _node.multimesh
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length() < 0.01:
		flat = Vector3.FORWARD
	flat = flat.normalized()
	var side := flat.cross(Vector3.UP).normalized()
	var fwd := side.cross(dir).normalized()
	var length := ray_length * lerpf(0.8, 1.4, low)
	var width := ray_width * lerpf(0.6, 1.0, 1.0 - night)
	var c := cam.global_position
	var t := Time.get_ticks_msec() / 1000.0
	for i in mm.instance_count:
		var s: Vector3 = _seeds[i]
		var off := side * (s.x - 0.5) * radius * 2.0 + flat * ((s.y - 0.6) * radius * 1.6) + side * sin(t * 0.03 + s.z * 9.0) * 2.0
		var foot := Vector3(c.x, c.y - 3.0, c.z) + off
		var wid := width * lerpf(0.5, 1.6, s.z)
		var b := Basis(side * wid, dir * length, fwd * wid)
		mm.set_instance_transform(i, Transform3D(b, foot + dir * length * 0.5))
		mm.set_instance_custom_data(i, Color(lerpf(0.4, 1.0, s.z), s.x * 7.0 + s.y, 0.0, 0.0))
