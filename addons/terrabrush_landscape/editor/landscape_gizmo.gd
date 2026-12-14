# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Editor/landscape_gizmo.gd
@tool
extends Node3D

const SEGMENTS := 96

var data: LandscapeData
var _lines: MeshInstance3D
var _mesh: ImmediateMesh
var _decal: Decal
var _decal_key := ""
var _pending: Array = []
var _brush_visible := false
var _brush_center := Vector3.ZERO
var _brush_radius := 1.0
var _brush_inner := 0.5
var _brush_color := Color.WHITE
var _flatten_height := NAN


func _ready() -> void:
	_mesh = ImmediateMesh.new()
	_lines = MeshInstance3D.new()
	_lines.mesh = _mesh
	_lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lines.extra_cull_margin = 16384.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.render_priority = 10
	_lines.material_override = m
	add_child(_lines, false, Node.INTERNAL_MODE_BACK)
	_decal = Decal.new()
	_decal.upper_fade = 0.05
	_decal.lower_fade = 0.05
	_decal.visible = false
	add_child(_decal, false, Node.INTERNAL_MODE_BACK)


func set_brush(center: Vector3, radius: float, inner: float, color: Color, brush: LandscapeBrush) -> void:
	_brush_visible = true
	_brush_center = center
	_brush_radius = radius
	_brush_inner = inner
	_brush_color = color
	_update_decal(brush)
	_decal.visible = true
	_decal.global_position = center
	_decal.size = Vector3(radius * 2.0, radius * 2.0 + 48.0, radius * 2.0)
	_decal.modulate = Color(color, 1.0)
	_decal.rotation = Vector3(0, -brush.alpha_rotation if brush.alpha_index >= 0 else 0.0, 0)


func hide_brush() -> void:
	_brush_visible = false
	if _decal != null:
		_decal.visible = false


func set_flatten_height(h: float) -> void:
	_flatten_height = h


func draw_grid_rect(rect: Rect2i, size: int, color: Color) -> void:
	_pending.append(["rect", rect, size, color])


func draw_ramp(points: Array, width: float) -> void:
	_pending.append(["ramp", points, width])


func draw_zones(hover_zone: Variant, show_grid: bool) -> void:
	_pending.append(["zones", hover_zone, show_grid])


func draw_water(points: Array, closed: bool, color: Color, river_width: float) -> void:
	_pending.append(["water", points, closed, color, river_width])


func draw_handle(point: Vector3, color: Color) -> void:
	_pending.append(["handle", point, color])


func clear() -> void:
	_pending.clear()
	_flatten_height = NAN


func commit() -> void:
	_mesh.clear_surfaces()
	if data == null or not data.is_valid():
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	var any := false
	if _brush_visible:
		_ring(_brush_center, _brush_radius, _brush_color)
		if _brush_inner > 0.5 and _brush_inner < _brush_radius - 0.25:
			_ring(_brush_center, _brush_inner, Color(_brush_color, 0.55))
		_cross(_brush_center, _brush_radius * 0.06, _brush_color)
		if not is_nan(_flatten_height):
			_flat_ring(_brush_center, _brush_radius, _flatten_height, Color(1.0, 0.9, 0.4, 0.8))
		any = true
	for item in _pending:
		match item[0]:
			"rect":
				_rect(item[1], item[2], item[3])
			"ramp":
				_ramp(item[1], item[2])
			"zones":
				_zones(item[1], item[2])
			"water":
				_water(item[1], item[2], item[3], item[4])
			"handle":
				_handle(item[1], item[2])
		any = true
	if not any:
		_mesh.surface_set_color(Color(0, 0, 0, 0))
		_mesh.surface_add_vertex(Vector3.ZERO)
		_mesh.surface_add_vertex(Vector3.ZERO)
	_mesh.surface_end()


func _ground(local_x: float, local_z: float, lift := 0.08) -> Vector3:
	var h := data.height_local(local_x, local_z)
	if is_nan(h):
		h = 0.0
	return data.terrain.global_transform * Vector3(local_x, h + lift, local_z)


func _line(a: Vector3, b: Vector3, color: Color) -> void:
	_mesh.surface_set_color(color)
	_mesh.surface_add_vertex(a)
	_mesh.surface_set_color(color)
	_mesh.surface_add_vertex(b)


func _ring(center: Vector3, radius: float, color: Color) -> void:
	var c := data.terrain.to_local(center)
	var prev := Vector3.ZERO
	for i in SEGMENTS + 1:
		var a := TAU * i / SEGMENTS
		var p := _ground(c.x + cos(a) * radius, c.z + sin(a) * radius)
		if i > 0:
			_line(prev, p, color)
		prev = p


func _flat_ring(center: Vector3, radius: float, height: float, color: Color) -> void:
	var c := data.terrain.to_local(center)
	var prev := Vector3.ZERO
	for i in SEGMENTS + 1:
		var a := TAU * i / SEGMENTS
		var p := data.terrain.global_transform * Vector3(c.x + cos(a) * radius, height, c.z + sin(a) * radius)
		if i > 0:
			_line(prev, p, color)
		prev = p


func _cross(center: Vector3, size: float, color: Color) -> void:
	var c := data.terrain.to_local(center)
	_line(_ground(c.x - size, c.z), _ground(c.x + size, c.z), color)
	_line(_ground(c.x, c.z - size), _ground(c.x, c.z + size), color)


func _polyline(points: Array, color: Color) -> void:
	for i in range(1, points.size()):
		_line(points[i - 1], points[i], color)


func _draped(a: Vector2, b: Vector2, color: Color, step := 2.0) -> void:
	var n := maxi(int(a.distance_to(b) / step), 1)
	var pts: Array = []
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		pts.append(_ground(p.x, p.y))
	_polyline(pts, color)


func _rect(rect: Rect2i, size: int, color: Color) -> void:
	var a := data.grid_to_local(Vector2(rect.position), size)
	var b := data.grid_to_local(Vector2(rect.end - Vector2i.ONE), size)
	_draped(a, Vector2(b.x, a.y), color)
	_draped(Vector2(b.x, a.y), b, color)
	_draped(b, Vector2(a.x, b.y), color)
	_draped(Vector2(a.x, b.y), a, color)


func _ramp(points: Array, width: float) -> void:
	var color := Color(1.0, 0.8, 0.3)
	for p in points:
		var l := data.terrain.to_local(p)
		_cross(p, 1.5, color)
		_line(_ground(l.x, l.z), p + Vector3.UP * 4.0, color)
	if points.size() < 2:
		return
	var a: Vector3 = points[0]
	var b: Vector3 = points[1]
	_line(a, b, color)
	var dir := (b - a)
	dir.y = 0.0
	if dir.length() < 0.01:
		return
	var side := Vector3(-dir.z, 0, dir.x).normalized() * width * 0.5
	_line(a + side, b + side, Color(color, 0.6))
	_line(a - side, b - side, Color(color, 0.6))
	_line(a + side, a - side, Color(color, 0.6))
	_line(b + side, b - side, Color(color, 0.6))


func _zones(hover_zone: Variant, show_grid: bool) -> void:
	var span := float(data.zones_size - 1)
	var half := span * 0.5
	if show_grid:
		for zone in data.zone_list:
			var zp: Vector2i = zone.zonePosition
			var a := Vector2(zp.x * span - half, zp.y * span - half)
			var b := a + Vector2(span, span)
			var c := Color(0.55, 0.8, 1.0, 0.75)
			_draped(a, Vector2(b.x, a.y), c, 4.0)
			_draped(Vector2(b.x, a.y), b, c, 4.0)
			_draped(b, Vector2(a.x, b.y), c, 4.0)
			_draped(Vector2(a.x, b.y), a, c, 4.0)
	if hover_zone != null:
		var zp: Vector2i = hover_zone
		var a := Vector2(zp.x * span - half, zp.y * span - half)
		var b := a + Vector2(span, span)
		var exists := data.get_zone(zp) != null
		var c := Color(1.0, 0.4, 0.35) if exists else Color(0.45, 1.0, 0.5)
		var pts := [Vector3(a.x, 0, a.y), Vector3(b.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(a.x, 0, b.y), Vector3(a.x, 0, a.y)]
		var world: Array = []
		for p in pts:
			var h := data.height_local(p.x, p.z)
			world.append(data.terrain.global_transform * Vector3(p.x, 0.5 + (0.0 if is_nan(h) else h), p.z))
		_polyline(world, c)
		_line(world[0], world[2], Color(c, 0.4))
		_line(world[1], world[3], Color(c, 0.4))


func _water(points: Array, closed: bool, color: Color, river_width: float) -> void:
	if points.size() < 2:
		return
	var n := points.size()
	var segs := n if closed and n > 2 else n - 1
	for i in segs:
		var a: Vector3 = points[i]
		var b: Vector3 = points[(i + 1) % n]
		_line(a + Vector3.UP * 0.05, b + Vector3.UP * 0.05, color)
		if river_width > 0.0:
			var d := b - a
			d.y = 0.0
			if d.length() > 0.001:
				var side := Vector3(-d.z, 0.0, d.x).normalized() * river_width * 0.5
				_line(a + side, b + side, Color(color, 0.5))
				_line(a - side, b - side, Color(color, 0.5))


func _handle(point: Vector3, color: Color) -> void:
	var s := 0.6
	_line(point + Vector3(-s, 0, 0), point + Vector3(s, 0, 0), color)
	_line(point + Vector3(0, 0, -s), point + Vector3(0, 0, s), color)
	_line(point, point + Vector3.UP * 2.0, color)
	var prev := Vector3.ZERO
	for i in 17:
		var a := TAU * i / 16.0
		var q := point + Vector3(cos(a), 0.0, sin(a)) * s
		if i > 0:
			_line(prev, q, color)
		prev = q


func _update_decal(brush: LandscapeBrush) -> void:
	var key := "%s|%s|%s|%s" % [brush.falloff, brush.falloff_type, brush.alpha_index, brush.alpha_uses_falloff]
	if key == _decal_key:
		return
	_decal_key = key
	var n := 128
	var mask := brush.mask(Rect2i(0, 0, n, n), Vector2(n * 0.5 - 0.5, n * 0.5 - 0.5), n * 0.5)
	var image := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	var i := 0
	for y in n:
		for x in n:
			var dx := x - n * 0.5 + 0.5
			var dy := y - n * 0.5 + 0.5
			var d := sqrt(dx * dx + dy * dy) / (n * 0.5)
			var edge := clampf(1.0 - absf(d - 0.97) * 30.0, 0.0, 1.0) * 0.35
			image.set_pixel(x, y, Color(1, 1, 1, clampf(mask[i] * 0.32 + edge, 0.0, 1.0)))
			i += 1
	_decal.texture_albedo = ImageTexture.create_from_image(image)
	_decal.albedo_mix = 1.0
