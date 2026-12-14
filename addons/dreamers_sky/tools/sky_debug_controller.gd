# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/SkyTime/Tools/SkyDebugController.gd
class_name SkyDebugController
extends Node

const JUMPS := {
	KEY_1: ["Dawn", "Early"],
	KEY_2: ["Noon", "Mid"],
	KEY_3: ["Dusk", "Mid"],
	KEY_4: ["Night", "Mid"],
	KEY_5: ["DeepNight", "Early"],
	KEY_6: ["DeepNight", "Mid"],
}

@export var fast_time_scale: float = 30.0
@export var ultra_time_scale: float = 350.0
@export var show_hud_on_start: bool = true

var _previous_time_scale: float = 1.0
var _previous_time_flowing: bool = false
var _fast_forwarding: bool = false
var _last_milestone: String = "-"
var _hud: CanvasLayer
var _label: Label


func _ready() -> void:
	_build_hud()
	_hud.visible = show_hud_on_start


func _sky() -> SkyTimeManager:
	var sky := SkyTimeManager.current
	if sky and not sky.milestone_reached.is_connected(_on_milestone):
		sky.milestone_reached.connect(_on_milestone)
	return sky


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	var sky := _sky()
	if k == null or k.echo or sky == null:
		return
	if k.keycode == KEY_F:
		_fast_forward(sky, k.pressed, k.shift_pressed)
		return
	if not k.pressed:
		return
	match k.keycode:
		KEY_SPACE:
			sky.time_flowing = not sky.time_flowing
		KEY_R:
			sky.time_flowing = false
			var t := sky.start_time
			sky.start_time = t
		KEY_D:
			_hud.visible = not _hud.visible
		_:
			if JUMPS.has(k.keycode):
				var to: Array = JUMPS[k.keycode]
				sky.jump_to_phase(to[0], to[1])


func _fast_forward(sky: SkyTimeManager, pressed: bool, ultra: bool) -> void:
	if pressed and not _fast_forwarding:
		_previous_time_scale = sky.time_scale
		_previous_time_flowing = sky.time_flowing
		sky.time_flowing = true
		sky.time_scale = ultra_time_scale if ultra else fast_time_scale
		_fast_forwarding = true
	elif not pressed and _fast_forwarding:
		sky.time_scale = _previous_time_scale
		sky.time_flowing = _previous_time_flowing
		_fast_forwarding = false


func _build_hud() -> void:
	_hud = CanvasLayer.new()
	_hud.layer = 100
	add_child(_hud)
	_label = Label.new()
	_label.position = Vector2(16, 16)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.55)
	sb.set_content_margin_all(10)
	sb.set_corner_radius_all(6)
	_label.add_theme_stylebox_override("normal", sb)
	_hud.add_child(_label)


func _process(_delta: float) -> void:
	var sky := _sky()
	if sky == null or not _hud.visible:
		return
	var fsm := sky.get_fsm()
	var lines := PackedStringArray()
	lines.append("SKY  %s / %s" % [sky.get_phase_name(), fsm.subphase_name(fsm.current_subphase) if fsm else "-"])
	if fsm:
		lines.append("progress  %.1f%%  (sub %.1f%%)" % [fsm.phase_progress * 100.0, fsm.subphase_progress * 100.0])
		lines.append("day  %d" % fsm.current_day)
	lines.append("day_time  %.4f" % sky.day_time)
	lines.append("time_scale  %.1fx%s" % [sky.time_scale, "  fast" if _fast_forwarding else ""])
	lines.append("flowing  %s" % sky.time_flowing)
	lines.append("trail  %.2f   deep_night  %.2f" % [sky.current_trail_active, sky.current_deep_night_weight])
	lines.append("milestone  %s" % _last_milestone)
	lines.append("[F] fast  [Shift+F] ultra  [Space] pause  [1-6] jump  [R] reset  [D] hud")
	_label.text = "\n".join(lines)


func _on_milestone(milestone: String) -> void:
	_last_milestone = milestone
