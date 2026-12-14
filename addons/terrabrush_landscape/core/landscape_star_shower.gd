# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_star_shower.gd
@tool
class_name LandscapeStarShower
extends Node3D

const FRAGMENT_SHADER := preload("res://addons/terrabrush_landscape/shaders/star_fragment.gdshader")
const GLOW_SHADER := preload("res://addons/terrabrush_landscape/shaders/star_glow.gdshader")
const TRAIL_SHADER := preload("res://addons/terrabrush_landscape/shaders/star_trail.gdshader")
const MAX_STARS := 28
const MAX_PUFFS := 96
const MAX_SPARKS := 192

@export_range(0.0, 10.0, 0.05) var stars_per_second := 1.2
@export_range(8.0, 120.0, 1.0) var radius := 34.0
@export_range(10.0, 120.0, 1.0) var spawn_height := 48.0
@export_range(4.0, 80.0, 0.5) var fall_speed := 20.0
@export var fall_direction := Vector3(0.45, -1.0, 0.2)
@export_range(0.02, 1.0, 0.01) var fragment_scale := 0.13
@export_range(1.0, 60.0, 0.5) var ground_life := 9.0
@export_range(0.5, 12.0, 0.1) var trail_length := 5.0
@export_range(0.0, 1.0, 0.01) var night_variation := 0.6
@export_range(0.0, 1.0, 0.01) var force_shower := 0.0
@export var preview_in_editor := false
@export var fragment_mesh: Mesh

var intensity := 0.0
var _stars: Array = []
var _puffs: Array = []
var _sparks: Array = []
var _frag_mm: MultiMeshInstance3D
var _halo_mm: MultiMeshInstance3D
var _trail_mm: MultiMeshInstance3D
var _puff_mm: MultiMeshInstance3D
var _spark_mm: MultiMeshInstance3D
var _spawn_clock := 0.0
var _rng := RandomNumberGenerator.new()
var _hub: Landscape
var _seed := 0.0


func _ready() -> void:
	add_to_group(Landscape.QUALITY_GROUP)
	add_to_group(&"landscape_star_showers")
	_rng.randomize()
	_build()


func apply_quality() -> void:
	_build()


func _find_hub() -> Landscape:
	var p := get_parent()
	while p != null:
		if p is Landscape:
			return p
		p = p.get_parent()
	return null


func _fragment_mesh() -> Mesh:
	if fragment_mesh:
		return fragment_mesh
	var ring := [Vector3(1.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0), Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 0.0, -1.0)]
	var top := Vector3(0.0, 1.4, 0.0)
	var bottom := Vector3(0.0, -1.4, 0.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a: Vector3 = ring[i]
		var b: Vector3 = ring[(i + 1) % 4]
		for v: Vector3 in [top, a, b, bottom, b, a]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


func _pool(mesh: Mesh, shader: Shader, count: int, params := {}) -> MultiMeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	for key in params.keys():
		mat.set_shader_parameter(key, params[key])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = count
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.top_level = true
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	node.custom_aabb = AABB(Vector3(-1e5, -1e4, -1e5), Vector3(2e5, 2e4, 2e5))
	add_child(node, false, Node.INTERNAL_MODE_BACK)
	return node


func _build() -> void:
	if not is_inside_tree():
		return
	for node in [_frag_mm, _halo_mm, _trail_mm, _puff_mm, _spark_mm]:
		if is_instance_valid(node):
			node.queue_free()
	_stars.clear()
	_puffs.clear()
	_sparks.clear()
	var q := float(Landscape.by_quality([0.4, 0.7, 1.0, 1.0]))
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = int(lerpf(10.0, 20.0, q))
	sphere.rings = int(lerpf(5.0, 10.0, q))
	var small := SphereMesh.new()
	small.radius = 0.5
	small.height = 1.0
	small.radial_segments = 8
	small.rings = 4
	var tube := CylinderMesh.new()
	tube.top_radius = 0.5
	tube.bottom_radius = 0.5
	tube.height = 1.0
	tube.radial_segments = 10
	tube.rings = 1
	tube.cap_top = false
	tube.cap_bottom = false
	_frag_mm = _pool(_fragment_mesh(), FRAGMENT_SHADER, MAX_STARS)
	_halo_mm = _pool(sphere, GLOW_SHADER, MAX_STARS, {&"brightness": 0.7, &"falloff": 2.6})
	_trail_mm = _pool(tube, TRAIL_SHADER, MAX_STARS)
	_puff_mm = _pool(sphere, GLOW_SHADER, int(MAX_PUFFS * q), {&"brightness": 0.85, &"falloff": 1.4, &"softness": 0.9})
	_spark_mm = _pool(small, GLOW_SHADER, int(MAX_SPARKS * q), {&"brightness": 1.6, &"falloff": 1.2})


func _night_window() -> float:
	if force_shower > 0.0:
		return force_shower
	var sky := Landscape.find_sky(self)
	if sky == null or not sky.has_method(&"get_phase_weights"):
		return 0.0
	var w: Vector4 = sky.get_phase_weights()
	var deep: float = float(sky.get("current_deep_night_weight")) if sky.get("current_deep_night_weight") != null else 0.0
	var window := w.w * smoothstep(0.08, 0.45, deep) * (1.0 - 0.35 * smoothstep(0.75, 1.0, deep))
	var day: int = sky.get_day_count() if sky.has_method(&"get_day_count") else 0
	var nightly := fposmod(sin(float(day) * 12.9898 + 4.1) * 43758.5453, 1.0)
	var hours: float = float(sky.get_hour()) if sky.has_method(&"get_hour") else 0.0
	var wave := 0.75 + 0.25 * sin(hours * 2.1 + nightly * 6.0)
	return clampf(window * lerpf(1.0, nightly, night_variation) * wave * 1.4, 0.0, 1.0)


func _ground(p: Vector3) -> float:
	if _hub == null:
		_hub = _find_hub()
	var h: float = _hub.get_height(p) if _hub != null else NAN
	for w in get_tree().get_nodes_in_group(LandscapeWaterBody.GROUP):
		if w.has_method(&"surface_at"):
			var s: float = w.surface_at(p)
			if not is_nan(s) and (is_nan(h) or s > h):
				return s
	return h


func _in_water(p: Vector3) -> bool:
	for w in get_tree().get_nodes_in_group(LandscapeWaterBody.GROUP):
		if w.has_method(&"surface_at") and not is_nan(w.surface_at(p)):
			return true
	return false


func _process(delta: float) -> void:
	if not is_instance_valid(_frag_mm):
		return
	var show := preview_in_editor or not Engine.is_editor_hint()
	for node in [_frag_mm, _halo_mm, _trail_mm, _puff_mm, _spark_mm]:
		node.visible = show
	if not show:
		return
	intensity = move_toward(intensity, _night_window(), delta * 0.2)
	RenderingServer.global_shader_parameter_set(&"landscape_star_shower", intensity)
	var cam := get_viewport().get_camera_3d()
	if Engine.is_editor_hint():
		cam = EditorInterface.get_editor_viewport_3d(0).get_camera_3d()
	if cam == null:
		return
	_spawn_clock += delta * intensity * stars_per_second
	while _spawn_clock >= 1.0 and _stars.size() < MAX_STARS:
		_spawn_clock -= 1.0
		_spawn(cam.global_position)
	_spawn_clock = minf(_spawn_clock, 1.0)
	_update_stars(delta, cam.global_position)
	_update_bits(_puffs, delta, 0.0)
	_update_bits(_sparks, delta, 4.5)
	_write()


func _spawn(cam: Vector3) -> void:
	var dir := fall_direction.normalized()
	var land := cam + Vector3(_rng.randf_range(-radius, radius), 0.0, _rng.randf_range(-radius, radius))
	var g := _ground(land)
	land.y = g if not is_nan(g) else cam.y - 2.0
	var height := spawn_height * _rng.randf_range(0.8, 1.2)
	var start := land - dir * (height / maxf(-dir.y, 0.2))
	_seed += 1.0
	_stars.append({"p": start, "v": dir * fall_speed * _rng.randf_range(0.85, 1.15), "state": 0, "age": 0.0, "seed": _rng.randf(), "axis": Vector3(_rng.randf() - 0.5, 1.0, _rng.randf() - 0.5).normalized(), "spin": _rng.randf_range(1.5, 4.0), "rest_y": 0.0})


func _update_stars(delta: float, cam: Vector3) -> void:
	var keep: Array = []
	for s in _stars:
		s.age += delta
		if s.state == 0:
			s.p += s.v * delta
			var g := _ground(s.p)
			if not is_nan(g) and s.p.y <= g + 0.15:
				s.p.y = g
				s.state = 1
				s.age = 0.0
				s.rest_y = g
				_impact(s.p, _in_water(s.p))
			elif s.p.y < cam.y - 80.0:
				continue
		elif s.age > ground_life:
			continue
		keep.append(s)
	_stars = keep


func _impact(p: Vector3, water: bool) -> void:
	var tree := get_tree()
	LandscapeInteraction.burst(tree, p, 4.0, 0.7)
	if water:
		var field := LandscapeInteraction.find_in(tree)
		if field != null:
			field.add_splash(p, 0.8, Vector2.ZERO)
	for i in 7:
		if _puffs.size() >= _puff_mm.multimesh.instance_count:
			_puffs.pop_front()
		var a := _rng.randf() * TAU
		var out := Vector3(cos(a), _rng.randf_range(0.4, 1.0), sin(a)) * _rng.randf_range(0.4, 1.2)
		_puffs.append({"p": p + Vector3(0.0, 0.15, 0.0), "v": out, "age": 0.0, "life": _rng.randf_range(0.9, 1.6), "size": _rng.randf_range(0.8, 1.6), "hue": _rng.randf()})
	for i in 18:
		if _sparks.size() >= _spark_mm.multimesh.instance_count:
			_sparks.pop_front()
		var a := _rng.randf() * TAU
		var out := Vector3(cos(a) * _rng.randf_range(1.0, 3.5), _rng.randf_range(2.5, 6.0), sin(a) * _rng.randf_range(1.0, 3.5))
		_sparks.append({"p": p + Vector3(0.0, 0.2, 0.0), "v": out, "age": 0.0, "life": _rng.randf_range(0.8, 1.8), "size": _rng.randf_range(0.04, 0.09), "hue": _rng.randf()})


func sparkle(p: Vector3, amount: int) -> void:
	if not is_instance_valid(_spark_mm) or intensity < 0.15:
		return
	for i in amount:
		if _sparks.size() >= _spark_mm.multimesh.instance_count:
			_sparks.pop_front()
		var a := _rng.randf() * TAU
		var out := Vector3(cos(a) * _rng.randf_range(0.6, 2.2), _rng.randf_range(2.0, 4.5), sin(a) * _rng.randf_range(0.6, 2.2))
		_sparks.append({"p": p + Vector3(0.0, 0.15, 0.0), "v": out, "age": 0.0, "life": _rng.randf_range(0.7, 1.5), "size": _rng.randf_range(0.03, 0.07), "hue": _rng.randf()})


func _update_bits(list: Array, delta: float, gravity: float) -> void:
	var i := 0
	while i < list.size():
		var b: Dictionary = list[i]
		b.age += delta
		if b.age >= b.life:
			list.remove_at(i)
			continue
		b.v.y -= gravity * delta
		b.v *= 1.0 - delta * 1.6
		b.p += b.v * delta
		i += 1


func _write() -> void:
	var fm := _frag_mm.multimesh
	var hm := _halo_mm.multimesh
	var tm := _trail_mm.multimesh
	var n := _stars.size()
	fm.visible_instance_count = n
	hm.visible_instance_count = n
	var trails := 0
	var t := Time.get_ticks_msec() / 1000.0
	for i in n:
		var s: Dictionary = _stars[i]
		var glow := 1.0
		var fs := fragment_scale
		var pos: Vector3 = s.p
		if s.state == 1:
			var k: float = s.age / ground_life
			glow = 1.0 - smoothstep(0.55, 1.0, k)
			fs *= lerpf(1.0, 0.4, smoothstep(0.7, 1.0, k))
			pos.y = s.rest_y + fs * 1.2 + sin(t * 1.6 + s.seed * 9.0) * 0.05 * glow
		var fb := Basis(s.axis, t * s.spin + s.seed * 10.0).scaled(Vector3.ONE * fs)
		fm.set_instance_transform(i, Transform3D(fb, pos))
		fm.set_instance_custom_data(i, Color(glow, s.seed, float(s.state), 0.0))
		var halo := fs * (9.0 if s.state == 0 else 12.0)
		hm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * halo), pos))
		hm.set_instance_custom_data(i, Color(glow * (1.0 if s.state == 0 else 0.7), s.seed * 0.6, 0.0, 0.0))
		if s.state == 0:
			var dir: Vector3 = s.v.normalized()
			var side := dir.cross(Vector3.UP)
			if side.length() < 0.01:
				side = Vector3.RIGHT
			side = side.normalized()
			var fwd := side.cross(dir).normalized()
			var trail_len := trail_length * clampf(s.age * 2.0, 0.1, 1.0)
			var w := fs * 1.6
			var tb := Basis(side * w, dir * trail_len, fwd * w)
			tm.set_instance_transform(trails, Transform3D(tb, pos - dir * trail_len * 0.5))
			tm.set_instance_custom_data(trails, Color(1.0, s.seed, 0.0, 0.0))
			trails += 1
	tm.visible_instance_count = trails
	_write_bits(_puffs, _puff_mm.multimesh, 1.0)
	_write_bits(_sparks, _spark_mm.multimesh, 1.0)


func _write_bits(list: Array, mm: MultiMesh, size_k: float) -> void:
	var n := mini(list.size(), mm.instance_count)
	mm.visible_instance_count = n
	for i in n:
		var b: Dictionary = list[i]
		var k: float = b.age / b.life
		var grow := lerpf(0.4, 1.0, smoothstep(0.0, 0.35, k))
		var s: float = b.size * grow * size_k
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), b.p))
		mm.set_instance_custom_data(i, Color((1.0 - smoothstep(0.3, 1.0, k)) * 1.2, b.hue, 0.0, 0.0))
