# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/water_tool.gd
@tool
extends LandscapeTool

enum Kind { LAKE, RIVER, EDIT }

const PICK_PIXELS := 14.0

var kind := Kind.LAKE
var _drag_body: LandscapeWaterBody
var _drag_index := -1
var _drag_before := PackedVector3Array()
var _hover_body: LandscapeWaterBody
var _hover_index := -1


func setup(water_kind: int) -> LandscapeTool:
	kind = water_kind
	mode = Mode.WATER
	uses_brush = false
	continuous = false
	match kind:
		Kind.LAKE:
			id = &"water_lake"
			title = "Lake"
			icon_path = "res://addons/terrabrush/Assets/Icons/water_add.png"
			hint = "Click around the shore to draw a lake. Enter finishes it, Esc too."
		Kind.RIVER:
			id = &"water_river"
			title = "River"
			icon_path = "res://addons/terrabrush/Assets/Icons/flow_add.png"
			hint = "Click from the source downhill to draw a river. Enter finishes it."
		Kind.EDIT:
			id = &"water_edit"
			title = "Edit"
			icon_name = "CurveEdit"
			hint = "Drag points to move them, Shift+Click a point to delete it, Ctrl+Click a line to insert one."
	settings.clear()
	return self


func handle_input(event: InputEvent, _grid: Variant) -> bool:
	var cam: Camera3D = controller.current_camera
	if event is InputEventMouseMotion:
		_pick(cam, event.position)
		if _drag_body != null and controller.hover_world != null:
			var pts := _drag_body.points.duplicate()
			var local := _drag_body.to_local(controller.hover_world)
			if _drag_body.kind == LandscapeWaterBody.Kind.LAKE:
				local.y = pts[_drag_index].y
			pts[_drag_index] = local
			_drag_body.points = pts
			controller.redraw()
			return true
		controller.redraw()
		return false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE] and controller.active_water != null and kind != Kind.EDIT:
			controller.finish_water()
			return true
		return false
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return false
	if not event.pressed:
		if _drag_body != null:
			controller.set_water_points(_drag_body, _drag_before, _drag_body.points.duplicate(), "Move Water Point")
			_drag_body = null
			_drag_index = -1
		return true
	if kind == Kind.EDIT:
		_pick(cam, event.position)
		if _hover_body != null and _hover_index >= 0:
			if event.shift_pressed:
				var before := _hover_body.points.duplicate()
				var pts := _hover_body.points.duplicate()
				pts.remove_at(_hover_index)
				controller.set_water_points(_hover_body, before, pts, "Delete Water Point")
			else:
				_drag_body = _hover_body
				_drag_index = _hover_index
				_drag_before = _hover_body.points.duplicate()
				controller.active_water = _hover_body
			return true
		if event.ctrl_pressed and controller.hover_world != null:
			_insert_point(controller.hover_world)
			return true
		var body := _body_under(controller.hover_world)
		if body != null:
			controller.active_water = body
			controller.water_selection_changed()
		return true
	if controller.hover_world == null:
		return true
	var hit: Vector3 = controller.hover_world
	var active: LandscapeWaterBody = controller.active_water
	var want := LandscapeWaterBody.Kind.LAKE if kind == Kind.LAKE else LandscapeWaterBody.Kind.RIVER
	if active == null or active.kind != want or not controller.water_drawing:
		controller.create_water_body(want, hit)
	else:
		var before := active.points.duplicate()
		var pts := active.points.duplicate()
		var local := active.to_local(hit)
		if want == LandscapeWaterBody.Kind.LAKE and not pts.is_empty():
			local.y = minf(local.y, active.surface_y())
			for i in pts.size():
				pts[i].y = local.y
		pts.append(local)
		controller.set_water_points(active, before, pts, "Add Water Point")
	return true


func _pick(cam: Camera3D, pos: Vector2) -> void:
	_hover_body = null
	_hover_index = -1
	if cam == null:
		return
	var best := PICK_PIXELS
	for body in controller.get_water_bodies():
		for i in body.points.size():
			var w: Vector3 = body.to_global(body.points[i])
			if cam.is_position_behind(w):
				continue
			var d := cam.unproject_position(w).distance_to(pos)
			if d < best:
				best = d
				_hover_body = body
				_hover_index = i


func _body_under(world: Variant) -> LandscapeWaterBody:
	if world == null:
		return null
	for body in controller.get_water_bodies():
		if not is_nan(body.surface_at(world)):
			return body
	return null


func _insert_point(world: Vector3) -> void:
	var best := INF
	var best_body: LandscapeWaterBody
	var best_i := -1
	for body in controller.get_water_bodies():
		var n: int = body.points.size()
		var segs := n if body.kind == LandscapeWaterBody.Kind.LAKE else n - 1
		for i in segs:
			var a: Vector3 = body.to_global(body.points[i])
			var b: Vector3 = body.to_global(body.points[(i + 1) % n])
			var q := Geometry2D.get_closest_point_to_segment(Vector2(world.x, world.z), Vector2(a.x, a.z), Vector2(b.x, b.z))
			var d := q.distance_to(Vector2(world.x, world.z))
			if d < best:
				best = d
				best_body = body
				best_i = i + 1
	if best_body == null or best > 8.0:
		return
	var before := best_body.points.duplicate()
	var pts := best_body.points.duplicate()
	var local := best_body.to_local(world)
	if best_body.kind == LandscapeWaterBody.Kind.LAKE:
		local.y = best_body.surface_y()
	pts.insert(best_i, local)
	controller.set_water_points(best_body, before, pts, "Insert Water Point")


func draw_gizmo(gizmo) -> void:
	for body in controller.get_water_bodies():
		var active: bool = body == controller.active_water
		var world: Array = []
		for p in body.points:
			world.append(body.to_global(p))
		var color := Color(0.4, 0.85, 1.0) if active else Color(0.4, 0.7, 0.9, 0.55)
		gizmo.draw_water(world, body.kind == LandscapeWaterBody.Kind.LAKE, color, body.width if body.kind == LandscapeWaterBody.Kind.RIVER else 0.0)
		for i in world.size():
			var hot: bool = body == _hover_body and i == _hover_index
			gizmo.draw_handle(world[i], Color(1.0, 0.9, 0.3) if hot else color)


func status() -> String:
	var active: LandscapeWaterBody = controller.active_water
	if kind == Kind.EDIT:
		return LandscapeI18n.t("Drag points  |  Shift+Click delete  |  Ctrl+Click insert")
	if active != null and controller.water_drawing:
		return LandscapeI18n.t("%s: %d points  |  Enter to finish") % [LandscapeI18n.t(title), active.points.size()]
	return LandscapeI18n.t(hint)
