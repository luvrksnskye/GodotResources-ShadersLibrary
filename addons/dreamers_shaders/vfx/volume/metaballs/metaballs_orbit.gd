# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), VFX/Combat/Scripts/charge_fx.gd
@tool
class_name MetaballsOrbit
extends MeshInstance3D

const BALLS := 8

@export_range(0.0, 1.0) var level: float = 0.6
@export var speed: float = 1.0

var _time: float = 0.0
var _phase := PackedFloat32Array()


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	_phase.resize(BALLS)
	for i in BALLS:
		_phase[i] = rng.randf() * TAU


func _process(delta: float) -> void:
	var mat := material_override as ShaderMaterial
	if mat == null:
		return
	_time += delta * speed
	var pos := PackedVector3Array()
	var radi := PackedFloat32Array()
	for i in BALLS:
		var a := _time * (2.0 + float(i) * 0.35) + _phase[i]
		var r := lerpf(0.28, 0.14, level) * (0.6 + 0.4 * sin(_time * 3.0 + float(i)))
		pos.append(Vector3(cos(a) * r, sin(a * 1.3 + float(i)) * r, sin(a) * r))
		radi.append(lerpf(0.06, 0.14, level) * (0.8 + 0.3 * sin(_time * 5.0 + float(i) * 1.7)))
	mat.set_shader_parameter(&"ball_pos", pos)
	mat.set_shader_parameter(&"radi", radi)
