# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/UI/Motion/word_reveal.gd
class_name WordReveal
extends TextureRect

const UiMotion := preload("res://addons/dreamers_shaders/ui_motion/ui_motion_timing/ui_motion_timing.gd")
const SHADER := "res://addons/dreamers_shaders/ui_motion/word_reveal/word_reveal.gdshader"
const MARGIN := 8.0
const CALM_FADE := 0.3

var font_size := 330
var outline := 4

var _sub: SubViewport
var _label: Label
var _mat: ShaderMaterial
var _word := ""
var _font: Font
var _ascent := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	_sub = SubViewport.new()
	_sub.transparent_bg = true
	_sub.disable_3d = true
	_sub.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_sub)
	_label = Label.new()
	_label.position = Vector2(MARGIN, MARGIN)
	_sub.add_child(_label)
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER)
	_mat.set_shader_parameter(&"fill_alpha", 0.37)
	_mat.set_shader_parameter(&"line_alpha", 0.3)
	material = _mat
	texture = _sub.get_texture()

func set_word(word: String, font: Font) -> void:
	if word == _word and font == _font:
		return
	_word = word
	_font = font
	_ascent = font.get_ascent(font_size)
	var w := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var h := _ascent + font.get_descent(font_size)
	_label.text = word
	_label.add_theme_font_override(&"font", font)
	_label.add_theme_font_size_override(&"font_size", font_size)
	_label.add_theme_color_override(&"font_color", Color(1, 0, 0, 1))
	_label.add_theme_color_override(&"font_outline_color", Color(0, 1, 0, 1))
	_label.add_theme_constant_override(&"outline_size", outline)
	_sub.size = Vector2i(ceili(w + MARGIN * 2.0 + outline * 2.0), ceili(h + MARGIN * 2.0 + outline * 2.0))
	size = Vector2(_sub.size)
	_sub.render_target_update_mode = SubViewport.UPDATE_ONCE
	_mat.set_shader_parameter(&"seed", randf() * 30.0)

func set_tone(fill: float, line: float) -> void:
	_mat.set_shader_parameter(&"fill_alpha", fill)
	_mat.set_shader_parameter(&"line_alpha", line)

func word_size() -> Vector2:
	return size

func place(baseline: Vector2, scale_k: float) -> void:
	rotation = PI * 0.5
	scale = Vector2(scale_k, scale_k)
	position = (baseline + Vector2(_ascent + MARGIN, -MARGIN)) * scale_k

func place_column(right: float, bottom: float, scale_k: float) -> void:
	rotation = PI * 0.5
	scale = Vector2(scale_k, scale_k)
	position = Vector2(right, bottom - size.x) * scale_k

func at(t: float) -> void:
	if UiMotion.reduced() and t >= 0.0:
		_mat.set_shader_parameter(&"t", 10.0)
		_mat.set_shader_parameter(&"alpha_k", clampf(t / CALM_FADE, 0.0, 1.0))
		return
	_mat.set_shader_parameter(&"alpha_k", 1.0)
	_mat.set_shader_parameter(&"t", t)
