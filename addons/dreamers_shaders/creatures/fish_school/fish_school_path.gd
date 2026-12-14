# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Creatures/FishSchool/Scripts/fish_school_path_system.gd
@tool
class_name FishSchoolPath
extends Node3D

enum LoopMode { WRAP, PING_PONG }

@export var path_node: Path3D:
	set(value):
		path_node = value
		_connect_curve()
		_bake()
@export var fish_particles: GPUParticles3D:
	set(value):
		fish_particles = value
		_bake()
@export_range(16, 1024) var bake_resolution: int = 256
@export var loop_mode: LoopMode = LoopMode.WRAP
@export var aabb_padding: float = 8.0
@export var fish_amount: int = 600
@export var fish_lifetime: float = 3600.0
@export_tool_button("Rebake") var rebake_action := rebake


func _ready() -> void:
	_connect_curve()
	_bake()


func rebake() -> void:
	_bake()


func _connect_curve() -> void:
	if path_node == null or not is_inside_tree():
		return
	if not path_node.curve_changed.is_connected(_bake):
		path_node.curve_changed.connect(_bake)


func _bake() -> void:
	if path_node == null or fish_particles == null or not is_inside_tree():
		return
	var curve := path_node.curve
	if curve == null or curve.point_count < 2:
		return
	var length := curve.get_baked_length()
	if length <= 0.0:
		return
	var mat := fish_particles.process_material as ShaderMaterial
	if mat == null:
		return
	var res := bake_resolution
	var img_pos := Image.create(res, 1, false, Image.FORMAT_RGBAF)
	var img_tan := Image.create(res, 1, false, Image.FORMAT_RGBAF)
	var xform := path_node.global_transform
	var eps := maxf(length * 0.5 / float(res), 0.0001)
	var mins := Vector3.INF
	var maxs := -Vector3.INF
	for i in res:
		var off := float(i) / float(res - 1) * length
		var p := xform * curve.sample_baked(off, true)
		var a := xform * curve.sample_baked(clampf(off - eps, 0.0, length), true)
		var b := xform * curve.sample_baked(clampf(off + eps, 0.0, length), true)
		var tangent := b - a
		tangent = Vector3.FORWARD if tangent.length() < 0.00001 else tangent.normalized()
		img_pos.set_pixel(i, 0, Color(p.x, p.y, p.z, 1.0))
		img_tan.set_pixel(i, 0, Color(tangent.x, tangent.y, tangent.z, 0.0))
		mins = mins.min(p)
		maxs = maxs.max(p)
	mat.set_shader_parameter("path_positions", ImageTexture.create_from_image(img_pos))
	mat.set_shader_parameter("path_tangents", ImageTexture.create_from_image(img_tan))
	mat.set_shader_parameter("path_length", length)
	mat.set_shader_parameter("loop_mode", int(loop_mode))
	fish_particles.local_coords = false
	fish_particles.amount = fish_amount
	fish_particles.lifetime = fish_lifetime
	fish_particles.explosiveness = 1.0
	fish_particles.one_shot = false
	fish_particles.emitting = true
	var size := (maxs - mins) + Vector3.ONE * (aabb_padding * 2.0)
	fish_particles.visibility_aabb = AABB((mins + maxs) * 0.5 - size * 0.5, size)
