# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/UI/Motion/row_flare.gd
class_name RowFlare
extends ColorRect

signal flashed

const UiMotion := preload("res://addons/dreamers_shaders/ui_motion/ui_motion_timing/ui_motion_timing.gd")
const SHADER := "res://addons/dreamers_shaders/ui_motion/row_flare/row_flare.gdshader"
const PAD := Vector2(0.9, 2.5)
const FILL := [[0.0, 0.08], [0.061, 0.18], [0.091, 0.22], [0.121, 0.40], [0.182, 0.62], [0.212, 0.72], [0.273, 0.83], [0.303, 0.0]]
const PLATE := [[0.303, 1.0], [0.758, 0.0]]
const FLASH_BIG := [[0.728, 0.35], [0.758, 1.0], [0.849, 0.6], [0.879, 0.0], [0.940, 1.0], [1.031, 0.0]]
const GLOW_BIG := [Vector2(0.72, 0.0), Vector2(0.758, 1.0), Vector2(0.879, 0.8), Vector2(0.94, 1.0), Vector2(1.06, 1.0), Vector2(1.67, 0.0)]
const STREAK_BIG := [Vector2(0.728, 0.0), Vector2(0.758, 0.7), Vector2(0.849, 1.0), Vector2(0.879, 0.4), Vector2(0.94, 0.9), Vector2(1.1, 0.6), Vector2(1.4, 0.0)]
const SPARKS_BIG := [Vector2(0.758, 0.0), Vector2(0.85, 1.0), Vector2(1.5, 0.6), Vector2(1.67, 0.0)]
const FLASH_QUICK := [[0.0, 1.0], [0.061, 0.6], [0.091, 0.0]]
const GLOW_QUICK := [Vector2(0.0, 1.0), Vector2(0.091, 0.8), Vector2(0.4, 0.0)]
const STREAK_QUICK := [Vector2(0.0, 0.7), Vector2(0.091, 1.0), Vector2(0.3, 0.0)]
const BIG_END := 1.67
const QUICK_END := 0.4
const BIG_FLASH_AT := 0.758

var big := false
var base_rect := Rect2()

var _t := 0.0
var _mat: ShaderMaterial
var _seed := 0.0
var _flashed := false
var _calm := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_level = true
	color = Color.WHITE
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER)
	material = _mat
	_seed = randf() * 40.0

func play(rect: Rect2, ceremony: bool) -> void:
	base_rect = rect
	_calm = UiMotion.reduced()
	big = ceremony and not _calm
	_t = 0.0
	_flashed = false

func done() -> bool:
	return _t >= (BIG_END if big else QUICK_END)

func covering() -> bool:
	return big and _t < BIG_FLASH_AT

func tick(dt: float, scale_k: float, origin: Vector2) -> void:
	_t += dt
	if not _flashed and (not big or _t >= BIG_FLASH_AT):
		_flashed = true
		flashed.emit()
	var pad := Vector2(base_rect.size.x * PAD.x, base_rect.size.y * PAD.y)
	var outer := Rect2(base_rect.position - pad, base_rect.size + pad * 2.0)
	position = origin + outer.position * scale_k
	size = outer.size * scale_k
	var f := UiMotion.frame_of(_t)
	_mat.set_shader_parameter(&"frame", outer.size)
	_mat.set_shader_parameter(&"row", Vector4(pad.x, pad.y, base_rect.size.x, base_rect.size.y))
	_mat.set_shader_parameter(&"seed", _seed + floorf(f * UiMotion.VIDEO_FPS) * 0.73)
	if big:
		_mat.set_shader_parameter(&"fill", float(UiMotion.pose(FILL, f, 0.0)))
		_mat.set_shader_parameter(&"plate", float(UiMotion.pose(PLATE, f, 0.0)))
		_mat.set_shader_parameter(&"flash", float(UiMotion.pose(FLASH_BIG, f, 0.0)))
		_mat.set_shader_parameter(&"glow", UiMotion.ramp(GLOW_BIG, _t))
		_mat.set_shader_parameter(&"streak", UiMotion.ramp(STREAK_BIG, _t))
		_mat.set_shader_parameter(&"sparks", UiMotion.ramp(SPARKS_BIG, _t))
	else:
		_mat.set_shader_parameter(&"fill", 0.0)
		_mat.set_shader_parameter(&"plate", 0.0)
		var soft := 0.45 if _calm else 1.0
		_mat.set_shader_parameter(&"flash", float(UiMotion.pose(FLASH_QUICK, f, 0.0)) * soft)
		_mat.set_shader_parameter(&"glow", UiMotion.ramp(GLOW_QUICK, _t) * soft)
		_mat.set_shader_parameter(&"streak", 0.0 if _calm else UiMotion.ramp(STREAK_QUICK, _t))
		_mat.set_shader_parameter(&"sparks", 0.0)
