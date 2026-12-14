# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), World/Sky/Scripts/GodRayShaft.gd
@tool
class_name GodRayShaft
extends MeshInstance3D


@export var shaft_shader: Shader = preload("res://addons/dreamers_shaders/environment/sky/god_ray_shaft/god_ray_shaft.gdshader"):
	set(value):
		shaft_shader = value
		_rebuild()
@export var noise_texture: Texture2D:
	set(value):
		noise_texture = value
		_apply()

@export_group("Shape")
@export var shaft_length: float = 20.0:
	set(value):
		shaft_length = maxf(value, 0.1)
		_rebuild()
@export var top_radius: float = 1.0:
	set(value):
		top_radius = maxf(value, 0.0)
		_rebuild()
@export var bottom_radius: float = 3.0:
	set(value):
		bottom_radius = maxf(value, 0.0)
		_rebuild()
@export var radial_segments: int = 16:
	set(value):
		radial_segments = clampi(value, 3, 64)
		_rebuild()

@export_group("Look")
@export var shaft_color: Color = Color(1.0, 0.95, 0.8, 1.0):
	set(value):
		shaft_color = value
		_apply()
@export var intensity: float = 1.2:
	set(value):
		intensity = value
		_apply()

@export_group("Sun Alignment")
@export var align_to_sun: bool = true
@export var fallback_direction: Vector3 = Vector3(0.2, 1.0, 0.1)

var _mat: ShaderMaterial = null
var _mesh: CylinderMesh = null


func _ready() -> void:
	_rebuild()


func _process(_delta: float) -> void:
	if align_to_sun:
		_orient_to_sun()


func _rebuild() -> void:
	if shaft_shader == null:
		return

	_mesh = CylinderMesh.new()
	_mesh.top_radius = top_radius
	_mesh.bottom_radius = bottom_radius
	_mesh.height = shaft_length
	_mesh.radial_segments = radial_segments
	_mesh.rings = 1
	_mesh.cap_top = false
	_mesh.cap_bottom = false

	_mat = ShaderMaterial.new()
	_mat.shader = shaft_shader

	_mesh.material = _mat
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_apply()


func _apply() -> void:
	if _mat == null:
		return
	_mat.set_shader_parameter(&"shaft_length", shaft_length)
	_mat.set_shader_parameter(&"shaft_color", shaft_color)
	_mat.set_shader_parameter(&"intensity", intensity)
	if noise_texture != null:
		_mat.set_shader_parameter(&"noise_texture", noise_texture)


func _orient_to_sun() -> void:
	var dir: Vector3 = fallback_direction
	var sky := SkyTimeManager.current
	if sky != null:
		var sun_dir: Vector3 = sky.current_sun_dir
		if sun_dir.length() > 0.001:
			dir = sun_dir

	var up_axis: Vector3 = dir.normalized()
	var reference: Vector3 = Vector3(0.0, 0.0, 1.0)
	if absf(up_axis.dot(reference)) > 0.99:
		reference = Vector3(1.0, 0.0, 0.0)
	var x_axis: Vector3 = up_axis.cross(reference).normalized()
	var z_axis: Vector3 = x_axis.cross(up_axis).normalized()

	global_transform = Transform3D(Basis(x_axis, up_axis, z_axis), global_transform.origin)
