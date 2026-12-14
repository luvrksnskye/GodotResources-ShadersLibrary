# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/flatten_tool.gd
@tool
extends LandscapeTool

var target := 0.0
var plane_normal := Vector3.UP
var plane_origin := Vector2.ZERO
var picked := false


func _init() -> void:
	id = &"flatten"
	title = "Flatten"
	icon_path = "res://addons/terrabrush/Assets/Icons/map_flatten.png"
	hint = "Flatten to the start height. Ctrl+Click picks a height."
	super()


func options() -> Array:
	return [
		{"key": "mode", "label": "Flatten Mode", "type": "enum", "items": ["Both", "Raise", "Lower"], "default": 0},
		{"key": "use_slope", "label": "Use Slope Flatten", "type": "bool", "default": false},
		{"key": "use_target", "label": "Use Target Height", "type": "bool", "default": false},
		{"key": "target_height", "label": "Target Height", "type": "float", "min": -2000.0, "max": 2000.0, "step": 0.01, "default": 0.0},
	]


func begin_stroke(grid: Vector2, _invert: bool) -> void:
	var d := data()
	var l := d.grid_to_local(grid, d.height_size)
	target = settings.target_height if settings.use_target else d.height_local(l.x, l.y)
	if is_nan(target):
		target = 0.0
	plane_origin = grid
	var e := 2.0
	var a := d.grid_to_local(grid - Vector2(e, 0), d.height_size)
	var b := d.grid_to_local(grid + Vector2(e, 0), d.height_size)
	var c := d.grid_to_local(grid - Vector2(0, e), d.height_size)
	var f := d.grid_to_local(grid + Vector2(0, e), d.height_size)
	var hx := d.height_local(b.x, b.y) - d.height_local(a.x, a.y)
	var hz := d.height_local(f.x, f.y) - d.height_local(c.x, c.y)
	var span := (b.x - a.x)
	plane_normal = Vector3(-hx, span, -hz).normalized() if not (is_nan(hx) or is_nan(hz)) else Vector3.UP


func handle_input(event: InputEvent, grid: Variant) -> bool:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.ctrl_pressed and grid != null:
		var d := data()
		var l := d.grid_to_local(grid, d.height_size)
		var h := d.height_local(l.x, l.y)
		if not is_nan(h):
			settings.target_height = snappedf(h, 0.01)
			settings.use_target = true
			controller.options_changed()
		return true
	return false


func dab(rect: Rect2i, mask: PackedFloat32Array, _grid: Vector2, _invert: bool) -> void:
	var d := data()
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var s := clampf(brush().strength * 1.2, 0.0, 1.0)
	var cell := d.cell_size(d.height_size)
	var i := 0
	for y in rect.size.y:
		for x in rect.size.x:
			var m := mask[i]
			if m > 0.0:
				var t := target
				if settings.use_slope and plane_normal.y > 0.05:
					var dx := (rect.position.x + x - plane_origin.x) * cell
					var dz := (rect.position.y + y - plane_origin.y) * cell
					t = target - (plane_normal.x * dx + plane_normal.z * dz) / plane_normal.y
				var cur := h[i * 2]
				var nv := lerpf(cur, t, m * s)
				if settings.mode == 1:
					nv = maxf(cur, nv)
				elif settings.mode == 2:
					nv = minf(cur, nv)
				h[i * 2] = nv
			i += 1
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)


func draw_gizmo(gizmo) -> void:
	if settings.use_target:
		gizmo.set_flatten_height(settings.target_height)
	else:
		gizmo.set_flatten_height(NAN)
