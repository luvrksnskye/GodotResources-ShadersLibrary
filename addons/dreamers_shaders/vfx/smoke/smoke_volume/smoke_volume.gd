# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), VFX/Fire/Scripts/smoke_volume.gd
# Technique learned from The Godot Shaders Bible by Fabrizio Espindola (Jettelly), https://jettelly.com/store/the-godot-shaders-bible
class_name SmokeVolume
extends MeshInstance3D

const SHADER := "res://addons/dreamers_shaders/vfx/smoke/smoke_volume/smoke_volume.gdshader"

static var _noise: NoiseTexture3D
static var _mesh: SphereMesh
static var _mat: ShaderMaterial

var size := Vector3.ONE
var life := 1.6
var grow := Vector2(0.45, 1.0)
var rise := 0.0
var _t := 0.0

static func spawn(parent: Node, at: Vector3, volume: Vector3, seconds: float = 1.6, grow_from: float = 0.45, lift: float = 0.0) -> SmokeVolume:
	if parent == null or not parent.is_inside_tree():
		return null
	var v := SmokeVolume.new()
	v.size = volume
	v.life = maxf(seconds, 0.05)
	v.grow = Vector2(grow_from, 1.0)
	v.rise = lift
	parent.add_child(v)
	v.global_position = at
	return v

static func prewarm() -> void:
	_material()

static func _material() -> ShaderMaterial:
	if _mat:
		return _mat
	var fn := FastNoiseLite.new()
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.frequency = 0.075
	fn.fractal_type = FastNoiseLite.FRACTAL_FBM
	fn.fractal_octaves = 3
	_noise = NoiseTexture3D.new()
	_noise.width = 48
	_noise.height = 48
	_noise.depth = 48
	_noise.seamless = true
	_noise.noise = fn
	_mesh = SphereMesh.new()
	_mesh.radius = 0.5
	_mesh.height = 1.0
	_mesh.radial_segments = 24
	_mesh.rings = 12
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER)
	_mat.set_shader_parameter(&"density_tex", _noise)
	return _mat

func _ready() -> void:
	material_override = _material()
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	set_instance_shader_parameter(&"seed", randf() * 10.0)
	_apply()

func _process(delta: float) -> void:
	_t += delta
	position.y += rise * delta
	_apply()
	if _t >= life:
		queue_free()

func _apply() -> void:
	var k := clampf(_t / life, 0.0, 1.0)
	scale = size * lerpf(grow.x, grow.y, 1.0 - pow(1.0 - k, 3.0))
	set_instance_shader_parameter(&"progress", k)
