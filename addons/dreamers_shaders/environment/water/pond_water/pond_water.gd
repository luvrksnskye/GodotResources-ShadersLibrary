# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), World/Water/Scripts/PondWater.gd
class_name PondWater
extends MeshInstance3D

const MAX_RIPPLES: int = 16
const FLOATER_TIMEOUT: float = 0.25

@export_group("Material")
@export var water_material: ShaderMaterial

@export_group("Impact Defaults")
@export var default_impact_strength: float = 1.0
@export var default_impact_wavelength: float = 0.5
@export var default_impact_speed: float = 2.4
@export var default_impact_lifetime: float = 2.2

@export_group("Bounds")
@export var surface_tolerance: float = 0.6
@export var bounds_margin: float = 0.2

var _impacts: Array = []
var _floaters: Dictionary = {}
var _time: float = 0.0
var _buf_a: Array = []
var _buf_b: Array = []


func _ready() -> void:
	add_to_group(&"pond_water")
	_buf_a.resize(MAX_RIPPLES)
	_buf_b.resize(MAX_RIPPLES)
	for i in MAX_RIPPLES:
		_buf_a[i] = Vector4.ZERO
		_buf_b[i] = Vector4.ZERO
	_resolve_material()


func _process(delta: float) -> void:
	_time += delta
	_age_impacts(delta)
	_age_floaters(delta)
	_push_buffers()


func emit_ripple(world_pos: Vector3, strength: float = -1.0, wavelength: float = -1.0, speed: float = -1.0, lifetime: float = -1.0) -> void:
	var s: float = strength if strength > 0.0 else default_impact_strength
	var w: float = wavelength if wavelength > 0.0 else default_impact_wavelength
	var v: float = speed if speed > 0.0 else default_impact_speed
	var l: float = lifetime if lifetime > 0.0 else default_impact_lifetime
	_impacts.append({
		"pos": _to_local_xz(world_pos),
		"age": 0.0,
		"strength": s,
		"wavelength": w,
		"speed": v,
		"lifetime": l,
	})
	if _impacts.size() > MAX_RIPPLES:
		_impacts.pop_front()


func feed_floater(id: int, world_pos: Vector3, strength: float, wavelength: float, reach: float, speed: float = 6.0) -> void:
	var existing: Dictionary = _floaters.get(id, {})
	var age: float = float(existing.get("age", 0.0))
	_floaters[id] = {
		"pos": _to_local_xz(world_pos),
		"age": age,
		"strength": strength,
		"wavelength": wavelength,
		"reach": reach,
		"speed": speed,
		"last_seen": _time,
	}


func contains_point(world_pos: Vector3) -> bool:
	var local: Vector3 = to_local(world_pos)
	var box: AABB = get_aabb()
	var minx: float = box.position.x - bounds_margin
	var maxx: float = box.position.x + box.size.x + bounds_margin
	var minz: float = box.position.z - bounds_margin
	var maxz: float = box.position.z + box.size.z + bounds_margin
	var inside_xz: bool = local.x >= minx and local.x <= maxx and local.z >= minz and local.z <= maxz
	var near_surface: bool = absf(world_pos.y - global_position.y) <= surface_tolerance
	return inside_xz and near_surface


func get_water_level() -> float:
	return global_position.y


func _resolve_material() -> void:
	if water_material != null:
		return
	var mat: Material = get_active_material(0)
	if mat is ShaderMaterial:
		water_material = mat as ShaderMaterial


func _to_local_xz(world_pos: Vector3) -> Vector2:
	var local: Vector3 = to_local(world_pos)
	return Vector2(local.x, local.z)


func _age_impacts(delta: float) -> void:
	var alive: Array = []
	for item in _impacts:
		var ripple: Dictionary = item
		ripple["age"] = float(ripple["age"]) + delta
		if float(ripple["age"]) < float(ripple["lifetime"]):
			alive.append(ripple)
	_impacts = alive


func _age_floaters(delta: float) -> void:
	var stale: Array = []
	for key in _floaters.keys():
		var f: Dictionary = _floaters[key]
		f["age"] = float(f["age"]) + delta
		_floaters[key] = f
		if _time - float(f["last_seen"]) > FLOATER_TIMEOUT:
			stale.append(key)
	for key in stale:
		_floaters.erase(key)


func _push_buffers() -> void:
	if water_material == null:
		_resolve_material()
		if water_material == null:
			return

	var count: int = 0

	for key in _floaters.keys():
		if count >= MAX_RIPPLES:
			break
		var f: Dictionary = _floaters[key]
		var pos: Vector2 = f["pos"]
		_buf_a[count] = Vector4(pos.x, pos.y, float(f["age"]), float(f["strength"]))
		_buf_b[count] = Vector4(_safe(f, "speed", 6.0), float(f["wavelength"]), 1.0, float(f["reach"]))
		count += 1

	for item in _impacts:
		if count >= MAX_RIPPLES:
			break
		var ripple: Dictionary = item
		var pos: Vector2 = ripple["pos"]
		_buf_a[count] = Vector4(pos.x, pos.y, float(ripple["age"]), float(ripple["strength"]))
		_buf_b[count] = Vector4(float(ripple["speed"]), float(ripple["wavelength"]), 0.0, float(ripple["lifetime"]))
		count += 1

	for i in range(count, MAX_RIPPLES):
		_buf_a[i] = Vector4.ZERO
		_buf_b[i] = Vector4.ZERO

	water_material.set_shader_parameter("ripple_count", count)
	water_material.set_shader_parameter("ripple_a", _buf_a)
	water_material.set_shader_parameter("ripple_b", _buf_b)


func _safe(d: Dictionary, k: String, fallback: float) -> float:
	if d.has(k):
		return float(d[k])
	return fallback
