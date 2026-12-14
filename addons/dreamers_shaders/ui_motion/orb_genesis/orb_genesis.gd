# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/UI/Motion/orb_genesis.gd
class_name OrbGenesis
extends ColorRect

const UiMotion := preload("res://addons/dreamers_shaders/ui_motion/ui_motion_timing/ui_motion_timing.gd")
const SHADER := "res://addons/dreamers_shaders/ui_motion/orb_genesis/orb_genesis.gdshader"
const FRAME := 640.0
const STEP := 0.08
const DOT_AT := 0.3
const SMALL_AT := 0.62
const GROW_AT := 0.7
const GROW := [0.072, 0.131, 0.209, 0.307, 0.425, 0.582, 0.778]
const FLASH_AT := 1.26
const MARK_AT := 1.34
const SETTLE := [1.261, 1.222, 1.183, 1.157, 1.144, 1.118, 1.092, 1.078, 1.052, 1.039, 1.039, 1.026, 1.013, 1.013, 1.0]
const CALM_IN := [Vector2(0.3, 0.0), Vector2(0.7, 1.0)]

var radius := 177.0
var width := 13.0

var _t := 0.0
var _calm := false
var _mat: ShaderMaterial

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color.WHITE
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER)
	material = _mat
	size = Vector2(FRAME, FRAME)
	restart()

func restart() -> void:
	_t = 0.0
	_calm = UiMotion.reduced()
	_apply()

func tick(dt: float) -> void:
	_t += dt
	_apply()

func mark_alpha() -> float:
	if _calm:
		return UiMotion.ramp(CALM_IN, _t)
	return 1.0 if _t >= MARK_AT else 0.0

func place(center: Vector2, scale_k: float) -> void:
	scale = Vector2(scale_k, scale_k)
	position = (center - Vector2(FRAME, FRAME) * 0.5) * scale_k

func _held(at: float) -> int:
	return int(floorf((_t - at) / STEP + 0.0001))

func _apply() -> void:
	var ring := Vector4.ZERO
	var disc := Vector4.ZERO
	if not _calm:
		if _t >= DOT_AT and _t < SMALL_AT:
			var k := mini(_held(DOT_AT), 3)
			disc = Vector4(3.0 + k, 1.0, 26.0 + k * 4.0, 0.32)
		elif _t >= SMALL_AT and _t < GROW_AT:
			ring = Vector4(radius * 0.072, 3.0, 1.0, 10.0)
			disc = Vector4(0.0, 0.0, 30.0, 0.28)
		elif _t >= GROW_AT and _t < FLASH_AT:
			var i := mini(_held(GROW_AT), GROW.size() - 1)
			ring = Vector4(radius * float(GROW[i]), lerpf(5.0, width, float(i) / (GROW.size() - 1)), 1.0, 8.0)
		elif _t >= FLASH_AT and _t < MARK_AT:
			disc = Vector4(radius * 0.85, 0.9, radius * 1.3, 0.45)
		elif _t >= MARK_AT:
			var i := _held(MARK_AT)
			if i < SETTLE.size():
				var fade := 1.0 - clampf((i - 10.0) / 4.0, 0.0, 1.0)
				ring = Vector4(radius * float(SETTLE[i]), width, fade, 0.0)
	_mat.set_shader_parameter(&"frame", Vector2(FRAME, FRAME))
	_mat.set_shader_parameter(&"ring", ring)
	_mat.set_shader_parameter(&"disc", disc)
