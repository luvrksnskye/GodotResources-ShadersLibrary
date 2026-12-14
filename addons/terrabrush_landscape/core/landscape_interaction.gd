# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_interaction.gd
@tool
class_name LandscapeInteraction
extends Node

const MAX_INTERACTORS := 32
const MAX_BURSTS := 8
const INTERACTOR_GROUP := &"grass_interactors"
const WATER_GROUP := &"landscape_water_bodies"
const FIELD_LISTENER_GROUP := &"landscape_field_listeners"
const FIELD_SHADER := preload("res://addons/terrabrush_landscape/shaders/interaction_field.gdshader")
const RIPPLE_SHADER := preload("res://addons/terrabrush_landscape/shaders/ripple_field.gdshader")
const SPRING_SHADER := preload("res://addons/terrabrush_landscape/shaders/grass_spring.gdshader")
const SPLASH_SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_splash.gdshader")
const MAX_SPLASHES := 12
const CROWN_SHADER := preload("res://addons/terrabrush_landscape/shaders/water_crown.gdshader")
const GLOW_SHADER := preload("res://addons/terrabrush_landscape/shaders/star_glow.gdshader")
const MAX_CROWNS := 6
const MAX_FOAM := 64
const SPLASH_DROPS := 24

@export_range(16.0, 512.0) var field_extent := 128.0
@export_range(64, 2048) var field_resolution := 512
@export_range(0.1, 20.0) var grass_recovery_seconds := 0.9
@export_range(4.0, 160.0) var grass_stiffness := 38.0
@export_range(0.0, 30.0) var grass_damping := 4.5
@export_range(0.1, 60.0) var trail_recovery_seconds := 6.0
@export_range(16.0, 256.0) var ripple_extent := 64.0
@export_range(64, 1024) var ripple_resolution := 256
@export_range(0.9, 0.999) var ripple_damping := 0.984
@export_range(0.0, 1.0) var rain := 0.0
@export_range(0.0, 3.0) var step_ripples := 1.0
@export_range(0.0, 3.0) var impact_strength := 1.0
@export_range(2.0, 30.0) var shockwave_speed := 9.0
@export var splashes := true
@export_range(0.2, 3.0) var splash_stride := 0.9
@export var splash_meshes := true
@export_range(0.3, 3.0) var crown_life := 1.15
@export_range(0.5, 60.0) var dry_seconds := 9.0
@export_range(0.0, 40.0) var drips_per_second := 14.0
@export var follow: Node3D

var _field: Array = []
var _spring: Array = []
var _airborne := {}
var _hubs: Array = []
var _hub_scan := 0
var _ripple: Array = []
var _frame := 0
var _origin := Vector2.ZERO
var _ripple_origin := Vector2.ZERO
var _last_positions := {}
var _packed: Array[Vector4] = []
var _vel: Array[Vector4] = []
var _bursts: Array = []
var _burst_a: Array[Vector4] = []
var _burst_b: Array[Vector4] = []
var _hooked := {}
var _splashes: Array = []
var _splash_a: Array[Vector4] = []
var _splash_b: Array[Vector4] = []
var _splash_node: MultiMeshInstance3D
var _splash_mat: ShaderMaterial
var _stride := {}
var _splash_seed := 0.0
var _crowns: Array = []
var _foam: Array = []
var _crown_node: MultiMeshInstance3D
var _foam_node: MultiMeshInstance3D
var _rng := RandomNumberGenerator.new()
var _wet := {}
var _drip_clock := {}


static func burst(tree: SceneTree, world: Vector3, radius := 4.0, strength := 1.0) -> void:
	var field := find_in(tree)
	if field != null:
		field.add_burst(world, radius, strength)


func _first_interactor() -> Node3D:
	for node in get_tree().get_nodes_in_group(INTERACTOR_GROUP):
		if node is Node3D:
			return node
	return null


static func find_in(tree: SceneTree) -> LandscapeInteraction:
	if tree == null:
		return null
	for node in tree.get_nodes_in_group(&"landscape_interaction"):
		return node
	return null


func _enter_tree() -> void:
	add_to_group(&"landscape_interaction")


func _ready() -> void:
	_packed.resize(MAX_INTERACTORS)
	_vel.resize(MAX_INTERACTORS)
	_burst_a.resize(MAX_BURSTS)
	_burst_b.resize(MAX_BURSTS)
	_splash_a.resize(MAX_SPLASHES)
	_splash_b.resize(MAX_SPLASHES)
	if Engine.is_editor_hint():
		return
	field_resolution = int(field_resolution * float(Landscape.by_quality([0.5, 0.75, 1.0, 1.0])))
	ripple_resolution = int(ripple_resolution * float(Landscape.by_quality([0.5, 0.75, 1.0, 1.25])))
	_field = [_make_pass(FIELD_SHADER, field_resolution), _make_pass(FIELD_SHADER, field_resolution)]
	_spring = [_make_pass(SPRING_SHADER, field_resolution), _make_pass(SPRING_SHADER, field_resolution)]
	_ripple = [_make_pass(RIPPLE_SHADER, ripple_resolution), _make_pass(RIPPLE_SHADER, ripple_resolution)]
	_build_splashes()
	_link(_field)
	_link(_spring)
	_link(_ripple)
	for k in 2:
		_field[k][1].set_shader_parameter(&"spring", _spring[1 - k][0].get_texture())
		_spring[k][1].set_shader_parameter(&"bend_field", _field[1 - k][0].get_texture())
	var c := _focus()
	_origin = Vector2(c.x, c.z) - Vector2.ONE * field_extent * 0.5
	_ripple_origin = Vector2(c.x, c.z) - Vector2.ONE * ripple_extent * 0.5


func _make_pass(shader: Shader, res: int) -> Array:
	var vp := SubViewport.new()
	vp.size = Vector2i(res, res)
	vp.use_hdr_2d = true
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var rect := ColorRect.new()
	rect.size = Vector2(res, res)
	var mat := ShaderMaterial.new()
	mat.shader = shader
	rect.material = mat
	vp.add_child(rect)
	add_child(vp, false, Node.INTERNAL_MODE_BACK)
	return [vp, mat]


func _link(pair: Array) -> void:
	pair[0][1].set_shader_parameter(&"previous", pair[1][0].get_texture())
	pair[1][1].set_shader_parameter(&"previous", pair[0][0].get_texture())


func _focus() -> Vector3:
	if is_instance_valid(follow):
		return follow.global_position
	for node in get_tree().get_nodes_in_group(INTERACTOR_GROUP):
		if node is Node3D:
			return node.global_position
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	return cam.global_position if cam != null else Vector3.ZERO


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _field.is_empty():
		return
	delta = maxf(delta, 0.0001)
	var count := _gather(delta)
	var bursts := _age_bursts(delta)
	var c := _focus()
	var shift := _recenter(Vector2(c.x, c.z), field_extent, true)
	var ripple_shift := _recenter(Vector2(c.x, c.z), ripple_extent, false)
	var i := _frame & 1
	var step := minf(delta, 1.0 / 30.0)
	var sp: Array = _spring[i]
	var sm: ShaderMaterial = sp[1]
	sm.set_shader_parameter(&"reset", _frame < 2)
	sm.set_shader_parameter(&"shift_uv", shift)
	sm.set_shader_parameter(&"dt", step)
	sm.set_shader_parameter(&"recover", exp(-delta / grass_recovery_seconds))
	sm.set_shader_parameter(&"stiffness", grass_stiffness)
	sm.set_shader_parameter(&"damping", grass_damping)
	sm.set_shader_parameter(&"rect", Vector4(_origin.x, _origin.y, field_extent, 0.0))
	sm.set_shader_parameter(&"count", count)
	sm.set_shader_parameter(&"interactors", _packed)
	sm.set_shader_parameter(&"velocities", _vel)
	_send_bursts(sm, bursts)
	sp[0].render_target_update_mode = SubViewport.UPDATE_ONCE
	var f: Array = _field[i]
	var m: ShaderMaterial = f[1]
	m.set_shader_parameter(&"reset", _frame < 2)
	m.set_shader_parameter(&"shift_uv", shift)
	m.set_shader_parameter(&"dt", step)
	m.set_shader_parameter(&"press_recover", exp(-delta / trail_recovery_seconds))
	m.set_shader_parameter(&"wake_recover", exp(-delta / 1.2))
	m.set_shader_parameter(&"rect", Vector4(_origin.x, _origin.y, field_extent, 0.0))
	m.set_shader_parameter(&"count", count)
	m.set_shader_parameter(&"interactors", _packed)
	m.set_shader_parameter(&"velocities", _vel)
	_send_bursts(m, bursts)
	f[0].render_target_update_mode = SubViewport.UPDATE_ONCE
	var r: Array = _ripple[i]
	var rm: ShaderMaterial = r[1]
	rm.set_shader_parameter(&"reset", _frame < 2)
	rm.set_shader_parameter(&"shift_uv", ripple_shift)
	rm.set_shader_parameter(&"texel", Vector2.ONE / float(ripple_resolution))
	rm.set_shader_parameter(&"damping", ripple_damping)
	rm.set_shader_parameter(&"rect", Vector4(_ripple_origin.x, _ripple_origin.y, ripple_extent, 0.0))
	rm.set_shader_parameter(&"count", count)
	rm.set_shader_parameter(&"interactors", _packed)
	rm.set_shader_parameter(&"velocities", _vel)
	rm.set_shader_parameter(&"time_seconds", Time.get_ticks_msec() / 1000.0)
	rm.set_shader_parameter(&"rain", rain)
	rm.set_shader_parameter(&"step_strength", step_ripples)
	_send_bursts(rm, bursts)
	for listener in get_tree().get_nodes_in_group(&"landscape_burst_listeners"):
		if listener.has_method(&"burst_material") and listener.burst_material() != null:
			_send_bursts(listener.burst_material(), bursts)
	_age_splashes(delta)
	r[0].render_target_update_mode = SubViewport.UPDATE_ONCE
	RenderingServer.global_shader_parameter_set(&"landscape_interaction", f[0].get_texture())
	RenderingServer.global_shader_parameter_set(&"landscape_interaction_rect", Vector4(_origin.x, _origin.y, field_extent, 1.0))
	RenderingServer.global_shader_parameter_set(&"landscape_ripples", r[0].get_texture())
	RenderingServer.global_shader_parameter_set(&"landscape_ripples_rect", Vector4(_ripple_origin.x, _ripple_origin.y, ripple_extent, 1.0))
	for listener in get_tree().get_nodes_in_group(FIELD_LISTENER_GROUP):
		var fm: ShaderMaterial = listener.call(&"field_material") if listener.has_method(&"field_material") else null
		if fm:
			fm.set_shader_parameter(&"interaction_map", f[0].get_texture())
			fm.set_shader_parameter(&"interaction_rect", Vector4(_origin.x, _origin.y, field_extent, 1.0))
			fm.set_shader_parameter(&"ripple_map", r[0].get_texture())
			fm.set_shader_parameter(&"ripple_rect", Vector4(_ripple_origin.x, _ripple_origin.y, ripple_extent, 1.0))
	var lead := _first_interactor()
	if lead:
		RenderingServer.global_shader_parameter_set(&"player_position", lead.global_position)
	_frame += 1


func _recenter(focus: Vector2, extent: float, grass: bool) -> Vector2:
	var origin := _origin if grass else _ripple_origin
	var center := origin + Vector2.ONE * extent * 0.5
	if focus.distance_to(center) < extent * 0.25:
		return Vector2.ZERO
	var res := float(field_resolution if grass else ripple_resolution)
	var texel := extent / res
	var target := focus - Vector2.ONE * extent * 0.5
	var moved := ((target - origin) / texel).round() * texel
	if grass:
		_origin += moved
	else:
		_ripple_origin += moved
	return moved / extent


func _gather(delta: float) -> int:
	var count := 0
	var waters := get_tree().get_nodes_in_group(WATER_GROUP)
	var seen := {}
	for node in get_tree().get_nodes_in_group(INTERACTOR_GROUP):
		if count >= MAX_INTERACTORS:
			break
		if not node is Node3D or not node.is_inside_tree():
			continue
		if "enabled" in node and not node.enabled:
			continue
		var p: Vector3 = node.global_position
		var id := node.get_instance_id()
		seen[id] = true
		if not _hooked.has(id):
			_hooked[id] = _hook(node)
		var last: Vector3 = _last_positions.get(id, p)
		var v := (p - last) / delta
		_last_positions[id] = p
		var radius: float = node.radius if "radius" in node else 1.5
		var strength: float = node.strength if "strength" in node else 1.0
		var in_water := false
		var above := 0.0
		for w in waters:
			if w.has_method("surface_at"):
				var s: float = w.surface_at(p)
				if not is_nan(s) and absf(p.y - s) < radius * 1.5:
					in_water = true
					break
		var ground := _ground_at(p)
		if not is_nan(ground):
			above = maxf(p.y - ground, 0.0)
		var touching := in_water or above < radius * 0.5
		var was_air: bool = _airborne.get(id, false)
		_airborne[id] = above > radius * 0.6
		var contact := 0.0
		if touching:
			contact = 1.0
			if was_air and v.y < -3.0 and not _hooked.get(id, false):
				add_burst(p, 3.0, clampf(-v.y / 12.0, 0.2, 1.2))
		var puddle := not in_water and touching and _puddle_at(p)
		var wet: float = 1.0 if in_water else maxf(float(_wet.get(id, 0.0)) - delta / maxf(dry_seconds, 0.01), 0.0)
		_wet[id] = wet
		if wet > 0.05 and not in_water and _foam_node != null:
			_drip_clock[id] = float(_drip_clock.get(id, 0.0)) + delta * drips_per_second * wet
			while _drip_clock[id] >= 1.0:
				_drip_clock[id] -= 1.0
				if _foam.size() >= MAX_FOAM:
					_foam.pop_front()
				var off := Vector3(_rng.randf_range(-0.25, 0.25), _rng.randf_range(0.25, 1.3), _rng.randf_range(-0.25, 0.25))
				_foam.append({"p": p + off, "v": Vector3(v.x * 0.3, -0.5, v.z * 0.3), "age": 0.0, "life": _rng.randf_range(0.35, 0.6), "size": _rng.randf_range(0.035, 0.06)})
		var speed_xz := Vector2(v.x, v.z).length()
		if splashes and (in_water or puddle) and speed_xz > 1.0:
			_stride[id] = float(_stride.get(id, 0.0)) + speed_xz * delta
			if _stride[id] > splash_stride:
				_stride[id] = 0.0
				add_splash(Vector3(p.x, _surface_y(p, waters), p.z), clampf(speed_xz / 9.0, 0.2, 0.7), Vector2(v.x, v.z))
		_packed[count] = Vector4(p.x, p.z, radius, -strength if in_water else strength)
		_vel[count] = Vector4(v.x, v.z, contact, 0.0 if in_water else above)
		count += 1
	for id in _last_positions.keys():
		if not seen.has(id):
			_last_positions.erase(id)
			_wet.erase(id)
			_drip_clock.erase(id)
			_stride.erase(id)
			_airborne.erase(id)
	var feet := 0.0
	for value in _wet.values():
		feet = maxf(feet, float(value))
	RenderingServer.global_shader_parameter_set(&"landscape_wet_feet", feet)
	for i in range(count, MAX_INTERACTORS):
		_packed[i] = Vector4.ZERO
		_vel[i] = Vector4.ZERO
	return count


func _ground_at(p: Vector3) -> float:
	if _hubs.is_empty() or _hub_scan <= 0:
		_hub_scan = 120
		_hubs = get_tree().get_nodes_in_group(Landscape.HUB_GROUP)
	_hub_scan -= 1
	for hub in _hubs:
		if is_instance_valid(hub):
			var h: float = hub.get_height(p)
			if not is_nan(h):
				return h
	return NAN


func add_burst(world: Vector3, radius: float, strength: float) -> void:
	if strength <= 0.0:
		return
	if _bursts.size() >= MAX_BURSTS:
		_bursts.pop_front()
	_bursts.append({"p": world, "r": radius, "s": strength * impact_strength, "age": 0.0})


func _age_bursts(delta: float) -> int:
	var keep: Array = []
	for b in _bursts:
		if b.age * shockwave_speed < b.r:
			keep.append(b)
	_bursts = keep
	for i in MAX_BURSTS:
		if i < _bursts.size():
			var b: Dictionary = _bursts[i]
			_burst_a[i] = Vector4(b.p.x, b.p.z, b.r, b.s)
			_burst_b[i] = Vector4(b.age, shockwave_speed, 0.0, 0.0)
		else:
			_burst_a[i] = Vector4.ZERO
			_burst_b[i] = Vector4.ZERO
	var n := _bursts.size()
	for b in _bursts:
		b.age += delta
	return n


func _send_bursts(mat: ShaderMaterial, n: int) -> void:
	mat.set_shader_parameter(&"burst_count", n)
	mat.set_shader_parameter(&"bursts_a", _burst_a)
	mat.set_shader_parameter(&"bursts_b", _burst_b)


func _hook(interactor: Node) -> bool:
	var body := interactor.get_parent()
	while body != null and not body.has_signal(&"landed"):
		body = body.get_parent()
	if body == null or not body is Node3D:
		return false
	body.connect(&"landed", func(fall_speed: float): _on_landed(body, fall_speed))
	if body.has_signal(&"jumped"):
		body.connect(&"jumped", func(_double: bool): add_burst(body.global_position, 2.0, 0.35))
	if body.has_signal(&"dodged"):
		body.connect(&"dodged", func(): add_burst(body.global_position, 3.0, 0.45))
	if body.has_signal(&"boosted"):
		body.connect(&"boosted", func(): add_burst(body.global_position, 4.5, 0.7))
	for child in body.find_children("*", "", true, false):
		if child.has_signal(&"hit_world"):
			child.connect(&"hit_world", func(point: Vector3, normal: Vector3):
				if normal.y > 0.4:
					add_burst(point, 5.0, 1.0))
	return true


func _on_landed(body: Node3D, fall_speed: float) -> void:
	if fall_speed < 3.0:
		return
	var k := clampf(fall_speed / 12.0, 0.2, 1.4)
	add_burst(body.global_position, lerpf(2.0, 7.0, clampf(k, 0.0, 1.0)), k)
	var p := body.global_position
	var waters := get_tree().get_nodes_in_group(WATER_GROUP)
	var y := _surface_y(p, waters)
	if splashes and (absf(y - _ground_or(p, y)) > 0.01 or _puddle_at(p)):
		add_splash(Vector3(p.x, y, p.z), clampf(k, 0.4, 1.0), Vector2.ZERO)


func impact_at(world: Vector3, strength := 1.0) -> void:
	add_burst(world, 5.0, strength)
	var waters := get_tree().get_nodes_in_group(WATER_GROUP)
	add_splash(Vector3(world.x, _surface_y(world, waters), world.z), strength, Vector2.ZERO)


func add_splash(world: Vector3, strength: float, push: Vector2) -> void:
	if not splashes or _splash_mat == null:
		return
	if _splashes.size() >= MAX_SPLASHES:
		_splashes.pop_front()
	_splash_seed += 1.0
	_splashes.append({"p": world, "s": strength, "age": 0.0, "seed": _splash_seed, "push": push})
	for shower in get_tree().get_nodes_in_group(&"landscape_star_showers"):
		shower.sparkle(world, int(4 + strength * 10))
	if splash_meshes and strength >= 0.55 and _crown_node != null:
		if _crowns.size() >= MAX_CROWNS:
			_crowns.pop_front()
		_crowns.append({"p": world, "s": strength, "age": 0.0, "seed": _rng.randf()})
		for i in int(6 + strength * 6):
			if _foam.size() >= MAX_FOAM:
				_foam.pop_front()
			var a := _rng.randf() * TAU
			var out := Vector3(cos(a) * _rng.randf_range(0.6, 2.0), _rng.randf_range(1.5, 4.0) * strength, sin(a) * _rng.randf_range(0.6, 2.0))
			_foam.append({"p": world + Vector3(0.0, 0.1, 0.0), "v": out, "age": 0.0, "life": _rng.randf_range(0.5, 1.0), "size": _rng.randf_range(0.18, 0.42) * (0.6 + strength * 0.5)})


func _mesh_pool(mesh: Mesh, shader: Shader, count: int, params := {}) -> MultiMeshInstance3D:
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
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.multimesh = mm
	node.top_level = true
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-1e5, -1e4, -1e5), Vector3(2e5, 2e4, 2e5))
	add_child(node, false, Node.INTERNAL_MODE_BACK)
	return node


func _build_splashes() -> void:
	_rng.randomize()
	var tube := CylinderMesh.new()
	tube.top_radius = 0.5
	tube.bottom_radius = 0.5
	tube.height = 1.0
	tube.radial_segments = 28
	tube.rings = 6
	tube.cap_top = false
	tube.cap_bottom = false
	_crown_node = _mesh_pool(tube, CROWN_SHADER, MAX_CROWNS * 2)
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 12
	ball.rings = 6
	_foam_node = _mesh_pool(ball, GLOW_SHADER, MAX_FOAM, {&"warm": Color(0.95, 0.98, 1.0), &"cool": Color(0.8, 0.92, 1.0), &"brightness": 0.75, &"falloff": 1.4, &"softness": 0.4})
	_splash_mat = ShaderMaterial.new()
	_splash_mat.shader = SPLASH_SHADER
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.instance_count = MAX_SPLASHES * SPLASH_DROPS
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
	_splash_node = MultiMeshInstance3D.new()
	_splash_node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_splash_node.multimesh = mm
	_splash_node.top_level = true
	_splash_node.material_override = _splash_mat
	_splash_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_splash_node.custom_aabb = AABB(Vector3(-1e5, -1e4, -1e5), Vector3(2e5, 2e4, 2e5))
	add_child(_splash_node, false, Node.INTERNAL_MODE_BACK)


func _age_splashes(delta: float) -> void:
	if _splash_mat == null:
		return
	var keep: Array = []
	for sp in _splashes:
		sp.age += delta
		if sp.age < 1.4:
			keep.append(sp)
	_splashes = keep
	for i in MAX_SPLASHES:
		if i < _splashes.size():
			var sp: Dictionary = _splashes[i]
			_splash_a[i] = Vector4(sp.p.x, sp.p.y, sp.p.z, sp.s)
			_splash_b[i] = Vector4(sp.age, sp.seed, sp.push.x, sp.push.y)
		else:
			_splash_a[i] = Vector4.ZERO
			_splash_b[i] = Vector4.ZERO
	for target in [_splash_mat] + _splash_listeners():
		target.set_shader_parameter(&"splash_count", _splashes.size())
		target.set_shader_parameter(&"splash_a", _splash_a)
		target.set_shader_parameter(&"splash_b", _splash_b)
	_splash_node.visible = not _splashes.is_empty()
	_age_crowns(delta)


func _age_crowns(delta: float) -> void:
	if _crown_node == null:
		return
	var keep: Array = []
	for c in _crowns:
		c.age += delta
		if c.age < crown_life:
			keep.append(c)
	_crowns = keep
	var cm := _crown_node.multimesh
	cm.visible_instance_count = _crowns.size() * 2
	for i in _crowns.size():
		var c: Dictionary = _crowns[i]
		var k: float = c.age / crown_life
		var r: float = 0.55 + c.s * 0.5
		var crown := Basis.IDENTITY.scaled(Vector3(r * (1.0 + k * 0.8), 0.55 + c.s * 0.5, r * (1.0 + k * 0.8)))
		cm.set_instance_transform(i * 2, Transform3D(crown, c.p))
		cm.set_instance_custom_data(i * 2, Color(k, c.seed, c.s, 0.0))
		var column := Basis.IDENTITY.scaled(Vector3(0.35 + c.s * 0.2, 1.1 + c.s * 1.3, 0.35 + c.s * 0.2))
		cm.set_instance_transform(i * 2 + 1, Transform3D(column, c.p))
		cm.set_instance_custom_data(i * 2 + 1, Color(clampf(k * 1.15, 0.0, 1.0), c.seed + 0.37, c.s, 1.0))
	var i2 := 0
	while i2 < _foam.size():
		var f: Dictionary = _foam[i2]
		f.age += delta
		if f.age >= f.life:
			_foam.remove_at(i2)
			continue
		f.v.y -= 7.0 * delta
		f.p += f.v * delta
		i2 += 1
	var sky := Landscape.find_sky(self)
	if sky != null and sky.has_method(&"get_phase_weights"):
		var pw: Vector4 = sky.get_phase_weights()
		var sun: Color = sky.current_sun_color if sky.get("current_sun_color") != null else Color.WHITE
		var twilight := clampf(pw.x + pw.z, 0.0, 1.0)
		var night := smoothstep(0.4, 1.0, pw.w)
		var day_col := Color(0.95, 0.98, 1.0).lerp(sun.lerp(Color.WHITE, 0.35), twilight * 0.6)
		var fmat: ShaderMaterial = _foam_node.material_override
		fmat.set_shader_parameter(&"warm", day_col.lerp(Color(0.55, 0.95, 1.0), night))
		fmat.set_shader_parameter(&"cool", Color(0.8, 0.92, 1.0).lerp(Color(0.85, 0.65, 1.0), night))
		fmat.set_shader_parameter(&"brightness", lerpf(0.75, 1.4, night))
	var fm := _foam_node.multimesh
	fm.visible_instance_count = _foam.size()
	for j in _foam.size():
		var f: Dictionary = _foam[j]
		var k: float = f.age / f.life
		var sz: float = f.size * lerpf(0.5, 1.0, smoothstep(0.0, 0.3, k))
		fm.set_instance_transform(j, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sz), f.p))
		fm.set_instance_custom_data(j, Color(1.0 - smoothstep(0.4, 1.0, k), 0.5, 0.0, 0.0))


func _splash_listeners() -> Array:
	var out: Array = []
	for node in get_tree().get_nodes_in_group(&"landscape_splash_listeners"):
		if node.has_method(&"splash_material"):
			var m: ShaderMaterial = node.splash_material()
			if m != null:
				out.append(m)
	return out


func _surface_y(p: Vector3, waters: Array) -> float:
	for w in waters:
		if w.has_method("surface_at"):
			var s: float = w.surface_at(p)
			if not is_nan(s) and absf(p.y - s) < 2.0:
				return s
	return _ground_or(p, p.y)


func _ground_or(p: Vector3, fallback: float) -> float:
	var g := _ground_at(p)
	return fallback if is_nan(g) else g


func _puddle_at(p: Vector3) -> bool:
	for hub in _hubs:
		if is_instance_valid(hub) and hub.get_mask_index(&"puddles") >= 0:
			return hub.get_mask(&"puddles", p) > 0.5 - Landscape.wetness_now * 0.14
	return false
