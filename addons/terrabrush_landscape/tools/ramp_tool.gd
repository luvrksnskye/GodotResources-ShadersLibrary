# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/ramp_tool.gd
@tool
extends LandscapeTool

var points: Array = []


func _init() -> void:
	id = &"ramp"
	title = "Ramp"
	icon_path = "res://addons/terrabrush/Assets/Icons/map_set_angle.png"
	hint = "Click start, click end, Enter to build. Esc resets."
	continuous = false
	super()


func options() -> Array:
	return [
		{"key": "width", "label": "Ramp Width", "type": "float", "min": 1.0, "max": 512.0, "step": 0.5, "default": 12.0},
		{"key": "side_falloff", "label": "Side Falloff", "type": "float", "min": 0.0, "max": 1.0, "step": 0.05, "default": 0.4},
		{"key": "mode", "label": "Ramp Mode", "type": "enum", "items": ["Both", "Raise", "Lower"], "default": 0},
		{"key": "action_add", "label": "Add Ramp", "type": "button", "default": null},
		{"key": "action_reset", "label": "Reset", "type": "button", "default": null},
	]


func on_action(key: String) -> void:
	if key == "action_add":
		build()
	elif key == "action_reset":
		points.clear()
		controller.redraw()


func handle_input(event: InputEvent, grid: Variant) -> bool:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if grid != null:
			var d := data()
			var l := d.grid_to_local(grid, d.height_size)
			var h := d.height_local(l.x, l.y)
			if points.size() >= 2:
				points.clear()
			points.append(Vector3(grid.x, h if not is_nan(h) else 0.0, grid.y))
			controller.redraw()
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			build()
			return true
		if event.keycode == KEY_ESCAPE and not points.is_empty():
			points.clear()
			controller.redraw()
			return true
	return false


func build() -> void:
	if points.size() < 2:
		return
	var d := data()
	var a: Vector3 = points[0]
	var b: Vector3 = points[1]
	var cell := d.cell_size(d.height_size)
	var half: float = settings.width * 0.5 / cell
	var lo := Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(half, half) - Vector2.ONE
	var hi := Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(half, half) + Vector2.ONE
	var rect := Rect2i(Vector2i(lo.floor()), Vector2i((hi - lo).ceil()) + Vector2i.ONE).intersection(d.grid_bounds(d.height_size))
	if rect.size.x <= 0 or rect.size.y <= 0:
		return
	controller.begin_record("Landscape Ramp")
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var len2 := maxf(ab.length_squared(), 1e-5)
	var inner: float = half * (1.0 - settings.side_falloff)
	var i := 0
	for y in rect.size.y:
		for x in rect.size.x:
			var p := Vector2(rect.position.x + x - a.x, rect.position.y + y - a.z)
			var t := clampf(p.dot(ab) / len2, 0.0, 1.0)
			var dist := (p - ab * t).length()
			var w := 0.0
			if dist <= inner:
				w = 1.0
			elif dist < half:
				var u: float = (dist - inner) / maxf(half - inner, 1e-5)
				w = 1.0 - u * u * (3.0 - 2.0 * u)
			if w > 0.0:
				var target := lerpf(a.y, b.y, t)
				var cur := h[i * 2]
				var nv := lerpf(cur, target, w)
				if settings.mode == 1:
					nv = maxf(cur, nv)
				elif settings.mode == 2:
					nv = minf(cur, nv)
				h[i * 2] = nv
			i += 1
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
	controller.end_record(LandscapeData.Channel.HEIGHT, 0, rect)
	points.clear()
	controller.redraw()


func draw_gizmo(gizmo) -> void:
	var d := data()
	var world: Array = []
	for p in points:
		world.append(d.grid_to_world(Vector2(p.x, p.z), d.height_size, p.y))
	gizmo.draw_ramp(world, settings.width)


func status() -> String:
	return [LandscapeI18n.t("Click the ramp start"), LandscapeI18n.t("Click the ramp end"), LandscapeI18n.t("Enter: build ramp  |  Esc: reset")][mini(points.size(), 2)]
