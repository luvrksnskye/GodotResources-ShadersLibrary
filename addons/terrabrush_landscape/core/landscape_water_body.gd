# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_water_body.gd
@tool
class_name LandscapeWaterBody
extends Node3D

enum Kind { LAKE, RIVER }

const WATER_SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_water.gdshader")
const GROUP := &"landscape_water_bodies"
const POND_SHADER := "res://addons/dreamers_shaders/environment/water/pond_water/pond_water.gdshader"
const POND_SCRIPT := "res://addons/dreamers_shaders/environment/water/pond_water/pond_water.gd"

@export var kind := Kind.LAKE:
	set(v):
		kind = v
		rebuild()
@export var points: PackedVector3Array = PackedVector3Array():
	set(v):
		points = v
		rebuild()
@export_range(0.5, 200.0, 0.1) var width := 6.0:
	set(v):
		width = v
		rebuild()
@export_range(0.0, 50.0, 0.05) var depth := 2.0
@export_range(0.0, 50.0, 0.05) var shore_width := 3.0
@export_range(-5.0, 5.0, 0.01) var bank_height := 0.35
@export var use_pond_water := true:
	set(v):
		use_pond_water = v
		if is_instance_valid(_mesh):
			_mesh.queue_free()
			_mesh = null
		rebuild()
@export var material: ShaderMaterial:
	set(v):
		material = v
		if is_instance_valid(_mesh):
			_mesh.material_override = _material()
@export_range(0.25, 8.0, 0.05) var mesh_detail := 1.5:
	set(v):
		mesh_detail = v
		rebuild()
@export_range(0.0, 2.0, 0.01) var player_waves := 1.0:
	set(v):
		player_waves = v
		_apply_waves()
@export_range(0.0, 2.0, 0.01) var wave_foam := 1.0:
	set(v):
		wave_foam = v
		_apply_waves()
@export_range(0.0, 20.0, 0.1) var rain_rings_per_second := 3.0
@export_range(4.0, 60.0, 0.5) var rain_ring_distance := 20.0
@export_range(0.0, 2.0, 0.01) var moon_glint := 0.8:
	set(v):
		moon_glint = v
		_apply_waves()

var _mesh: MeshInstance3D
var _poly2d := PackedVector2Array()
var _path: PackedVector3Array = PackedVector3Array()
var _rain_clock := 0.0
var _rng := RandomNumberGenerator.new()
var _save_kept := {}


func _enter_tree() -> void:
	add_to_group(GROUP)
	add_to_group(&"landscape_splash_listeners")
	add_to_group(LandscapeInteraction.FIELD_LISTENER_GROUP)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		_save_kept = LandscapeData.strip_runtime(material)
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		LandscapeData.restore_runtime(material, _save_kept)
		_save_kept = {}


func _ready() -> void:
	rebuild()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not is_instance_valid(_mesh) or not _mesh.has_method(&"emit_ripple"):
		return
	var rain := Landscape.rain_now
	if rain <= 0.01 or rain_rings_per_second <= 0.0:
		return
	_rain_clock += delta * rain * rain_rings_per_second
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	while _rain_clock >= 1.0:
		_rain_clock -= 1.0
		var c := cam.global_position
		var p := Vector3(c.x + _rng.randf_range(-rain_ring_distance, rain_ring_distance), 0.0, c.z + _rng.randf_range(-rain_ring_distance, rain_ring_distance))
		var s := surface_at(p)
		if not is_nan(s):
			p.y = s
			_mesh.emit_ripple(p, _rng.randf_range(0.95, 1.1), -1.0, -1.0, _rng.randf_range(1.6, 2.4))


func _material() -> Material:
	if material == null:
		material = ShaderMaterial.new()
		material.shader = load(POND_SHADER) if use_pond_water and ResourceLoader.exists(POND_SHADER) else WATER_SHADER
	return material


func splash_material() -> ShaderMaterial:
	return material


func field_material() -> ShaderMaterial:
	return material


func _apply_waves() -> void:
	if material == null:
		return
	material.set_shader_parameter(&"sim_wave_height", 0.35 * player_waves)
	material.set_shader_parameter(&"sim_normal_strength", 9.0 * player_waves)
	material.set_shader_parameter(&"sim_foam", 0.8 * wave_foam)
	material.set_shader_parameter(&"sim_wake_foam", 0.9 * wave_foam)
	material.set_shader_parameter(&"moon_glint", moon_glint)
	material.set_shader_parameter(&"anime_splash", 1.0)
	material.set_shader_parameter(&"night_glow_touch", 1.2)


func surface_y() -> float:
	if points.is_empty():
		return global_position.y
	var y := 0.0
	for p in points:
		y += p.y
	return y / points.size()


func rebuild() -> void:
	if not is_inside_tree():
		return
	if not is_instance_valid(_mesh):
		if use_pond_water and ResourceLoader.exists(POND_SCRIPT):
			_mesh = load(POND_SCRIPT).new()
		else:
			_mesh = MeshInstance3D.new()
		_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mesh.material_override = _material()
		if "water_material" in _mesh:
			_mesh.water_material = material
		add_child(_mesh, false, Node.INTERNAL_MODE_BACK)
	_mesh.material_override = _material()
	if "water_material" in _mesh:
		_mesh.water_material = material
	_apply_waves()
	var level := surface_y()
	_mesh.position = Vector3(0.0, level, 0.0)
	var built: Mesh = _build_lake() if kind == Kind.LAKE else _build_river()
	_mesh.mesh = _shifted(built, -level)
	if "surface_tolerance" in _mesh and kind == Kind.RIVER and not points.is_empty():
		var lo := INF
		var hi := -INF
		for p in points:
			lo = minf(lo, p.y)
			hi = maxf(hi, p.y)
		_mesh.surface_tolerance = maxf(0.6, (hi - lo) * 0.5 + 0.6)


func _build_lake() -> Mesh:
	_poly2d = PackedVector2Array()
	for p in points:
		_poly2d.append(Vector2(p.x, p.z))
	if _poly2d.size() < 3:
		return null
	var y := surface_y()
	var bounds := Rect2(_poly2d[0], Vector2.ZERO)
	for v in _poly2d:
		bounds = bounds.expand(v)
	var step := maxf(mesh_detail, 0.25)
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var nx := maxi(int(ceil(bounds.size.x / step)), 1)
	var ny := maxi(int(ceil(bounds.size.y / step)), 1)
	for gy in ny:
		for gx in nx:
			var a := bounds.position + Vector2(gx, gy) * step
			var quad := PackedVector2Array([a, a + Vector2(step, 0), a + Vector2(step, step), a + Vector2(0, step)])
			for piece in Geometry2D.intersect_polygons(quad, _poly2d):
				var tris := Geometry2D.triangulate_polygon(piece)
				for i in tris:
					var v: Vector2 = piece[i]
					verts.append(Vector3(v.x, y, v.y))
					uvs.append(v)
					colors.append(Color(0.5, 0.5, 0.0, 0.0))
	return _commit(verts, uvs, colors)


func _smoothed_path() -> PackedVector3Array:
	var out := PackedVector3Array()
	if points.size() < 2:
		return out
	for i in points.size() - 1:
		var p0 := points[maxi(i - 1, 0)]
		var p1 := points[i]
		var p2 := points[i + 1]
		var p3 := points[mini(i + 2, points.size() - 1)]
		var segs := maxi(int(p1.distance_to(p2) / maxf(mesh_detail, 0.25)), 1)
		for s in segs:
			var t := float(s) / segs
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(points[points.size() - 1])
	return out


func _build_river() -> Mesh:
	_path = _smoothed_path()
	if _path.size() < 2:
		return null
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var dist := 0.0
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_c := Color()
	var prev_d := 0.0
	for i in _path.size():
		var a := _path[maxi(i - 1, 0)]
		var b := _path[mini(i + 1, _path.size() - 1)]
		var dir := Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
		var side := Vector3(-dir.z, 0.0, dir.x) * width * 0.5
		var c := _path[i]
		if i > 0:
			dist += c.distance_to(_path[i - 1])
		var l := c - side
		var r := c + side
		var col := Color(dir.x * 0.5 + 0.5, dir.z * 0.5 + 0.5, 0.0, 1.0)
		if i > 0:
			for v in [[prev_l, 0.0, prev_d, prev_c], [prev_r, 1.0, prev_d, prev_c], [l, 0.0, dist, col], [prev_r, 1.0, prev_d, prev_c], [r, 1.0, dist, col], [l, 0.0, dist, col]]:
				verts.append(v[0])
				uvs.append(Vector2(v[1], v[2]))
				colors.append(v[3])
		prev_l = l
		prev_r = r
		prev_c = col
		prev_d = dist
	return _commit(verts, uvs, colors)


func _commit(verts: PackedVector3Array, uvs: PackedVector2Array, colors: PackedColorArray) -> Mesh:
	if verts.is_empty():
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var normals := PackedVector3Array()
	normals.resize(verts.size())
	normals.fill(Vector3.UP)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _shifted(mesh: Mesh, dy: float) -> Mesh:
	if mesh == null or absf(dy) < 1e-6:
		return mesh
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i].y += dy
	arrays[Mesh.ARRAY_VERTEX] = verts
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


func surface_at(world: Vector3) -> float:
	var local := to_local(world)
	var p := Vector2(local.x, local.z)
	if kind == Kind.LAKE:
		if _poly2d.size() >= 3 and Geometry2D.is_point_in_polygon(p, _poly2d):
			return to_global(Vector3(local.x, surface_y(), local.z)).y
		return NAN
	var best := INF
	var y := NAN
	for i in range(1, _path.size()):
		var a := Vector2(_path[i - 1].x, _path[i - 1].z)
		var b := Vector2(_path[i].x, _path[i].z)
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		var d := q.distance_to(p)
		if d < best:
			best = d
			var t := a.distance_to(q) / maxf(a.distance_to(b), 1e-5)
			y = lerpf(_path[i - 1].y, _path[i].y, t)
	if best <= width * 0.5:
		return to_global(Vector3(local.x, y, local.z)).y
	return NAN


func carve_profile(world: Vector3) -> Vector2:
	var local := to_local(world)
	var p := Vector2(local.x, local.z)
	var edge := 0.0
	var surface := surface_y()
	var inside := false
	if kind == Kind.LAKE:
		if _poly2d.size() < 3:
			return Vector2(NAN, 0.0)
		inside = Geometry2D.is_point_in_polygon(p, _poly2d)
		edge = INF
		for i in _poly2d.size():
			var q := Geometry2D.get_closest_point_to_segment(p, _poly2d[i], _poly2d[(i + 1) % _poly2d.size()])
			edge = minf(edge, q.distance_to(p))
	else:
		var best := INF
		for i in range(1, _path.size()):
			var a := Vector2(_path[i - 1].x, _path[i - 1].z)
			var b := Vector2(_path[i].x, _path[i].z)
			var q := Geometry2D.get_closest_point_to_segment(p, a, b)
			var d := q.distance_to(p)
			if d < best:
				best = d
				var t := a.distance_to(q) / maxf(a.distance_to(b), 1e-5)
				surface = lerpf(_path[i - 1].y, _path[i].y, t)
		inside = best < width * 0.5
		edge = absf(best - width * 0.5)
	var bed := surface - depth
	if inside:
		var k := clampf(edge / maxf(shore_width, 0.01), 0.0, 1.0)
		var target := lerpf(surface - minf(0.25, depth), bed, k * k * (3.0 - 2.0 * k))
		return Vector2(to_global(Vector3(0, target, 0)).y, 1.0)
	if edge < shore_width:
		var k := 1.0 - edge / maxf(shore_width, 0.01)
		return Vector2(to_global(Vector3(0, surface + bank_height, 0)).y, k * k)
	return Vector2(NAN, 0.0)


func world_bounds() -> Rect2:
	var r := Rect2()
	var first := true
	var pad := shore_width + (width if kind == Kind.RIVER else 0.0)
	for p in points:
		var w := to_global(p)
		var v := Vector2(w.x, w.z)
		if first:
			r = Rect2(v, Vector2.ZERO)
			first = false
		else:
			r = r.expand(v)
	return r.grow(pad + 1.0)
