# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_foliage.gd
@tool
class_name LandscapeFoliage
extends Node3D

const CELL := 64.0

@export var data: LandscapeFoliageData:
	set(v):
		data = v
		_rebuild_all.call_deferred()

var _cells := {}
var _body: StaticBody3D
var _grids := {}


func _ready() -> void:
	var hub := get_landscape()
	if hub != null and not hub.heights_changed.is_connected(_on_heights_changed):
		hub.heights_changed.connect(_on_heights_changed)
	_rebuild_all()


func get_landscape() -> Landscape:
	var p := get_parent()
	return p as Landscape


func ensure_data() -> LandscapeFoliageData:
	if data == null:
		data = LandscapeFoliageData.new()
	data.ensure_arrays()
	return data


func add_type(type: LandscapeFoliageType) -> int:
	var d := ensure_data()
	d.types.append(type)
	d.ensure_arrays()
	d.emit_changed()
	return d.types.size() - 1


func remove_type(index: int) -> void:
	var d := ensure_data()
	if index < 0 or index >= d.types.size():
		return
	d.types.remove_at(index)
	d.transforms.remove_at(index)
	d.offsets.remove_at(index)
	d.emit_changed()
	_rebuild_all()


func _rebuild_all() -> void:
	for key in _cells.keys():
		for node in _cells[key]:
			if is_instance_valid(node):
				node.queue_free()
	_cells.clear()
	_grids.clear()
	if data == null or not is_inside_tree():
		return
	data.ensure_arrays()
	for t in data.types.size():
		rebuild_type(t)
	if not Engine.is_editor_hint():
		_build_collision()


func rebuild_type(t: int, only_cells: Dictionary = {}) -> void:
	if data == null or t >= data.types.size() or data.types[t] == null:
		return
	_grids.erase(t)
	var type: LandscapeFoliageType = data.types[t]
	var parts := type.get_parts()
	var arr: PackedFloat32Array = data.transforms[t]
	var buckets := {}
	for i in floori(arr.size() / 12.0):
		var key := Vector2i(floori(arr[i * 12 + 3] / CELL), floori(arr[i * 12 + 11] / CELL))
		if not only_cells.is_empty() and not only_cells.has(key):
			continue
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(i)
	var keys := buckets.keys()
	if not only_cells.is_empty():
		keys = only_cells.keys()
	for key in keys:
		var cell_key := [t, key]
		for node in _cells.get(cell_key, []):
			if is_instance_valid(node):
				node.queue_free()
		_cells.erase(cell_key)
		var ids: Array = buckets.get(key, [])
		if ids.is_empty():
			continue
		var nodes: Array = []
		for part in parts:
			nodes.append(_make_cell(type, part, arr, ids))
		_cells[cell_key] = nodes


func _make_cell(type: LandscapeFoliageType, part: Array, arr: PackedFloat32Array, ids: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = part[0]
	mm.instance_count = ids.size()
	var xf: Transform3D = part[1]
	var identity := xf.is_equal_approx(Transform3D.IDENTITY)
	var buffer := PackedFloat32Array()
	buffer.resize(ids.size() * 12)
	for n in ids.size():
		var o: int = ids[n] * 12
		if identity:
			for k in 12:
				buffer[n * 12 + k] = arr[o + k]
		else:
			var t := LandscapeFoliageData.unpack(arr, ids[n]) * xf
			var b := n * 12
			buffer[b] = t.basis.x.x
			buffer[b + 1] = t.basis.y.x
			buffer[b + 2] = t.basis.z.x
			buffer[b + 3] = t.origin.x
			buffer[b + 4] = t.basis.x.y
			buffer[b + 5] = t.basis.y.y
			buffer[b + 6] = t.basis.z.y
			buffer[b + 7] = t.origin.y
			buffer[b + 8] = t.basis.x.z
			buffer[b + 9] = t.basis.y.z
			buffer[b + 10] = t.basis.z.z
			buffer[b + 11] = t.origin.z
	mm.buffer = buffer
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	if part[2] != null:
		mmi.material_override = part[2]
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if type.cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if type.cull_distance > 0.0:
		mmi.visibility_range_end = type.cull_distance + CELL * 0.7
		mmi.visibility_range_end_margin = CELL * 0.3
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(mmi, false, Node.INTERNAL_MODE_BACK)
	return mmi


func cells_near(local: Vector3, radius: float) -> Dictionary:
	var out := {}
	var a := Vector2i(floori((local.x - radius) / CELL), floori((local.z - radius) / CELL))
	var b := Vector2i(floori((local.x + radius) / CELL), floori((local.z + radius) / CELL))
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			out[Vector2i(x, y)] = true
	return out


func _grid(t: int, size: float) -> Dictionary:
	if _grids.has(t):
		return _grids[t]
	var g := {}
	var arr: PackedFloat32Array = data.transforms[t]
	for i in floori(arr.size() / 12.0):
		var key := Vector2i(floori(arr[i * 12 + 3] / size), floori(arr[i * 12 + 11] / size))
		if not g.has(key):
			g[key] = []
		g[key].append(i)
	_grids[t] = g
	return g


func has_neighbour(t: int, local: Vector3, radius: float) -> bool:
	if radius <= 0.0:
		return false
	var size := maxf(radius, 0.5)
	var g := _grid(t, size)
	var arr: PackedFloat32Array = data.transforms[t]
	var c := Vector2i(floori(local.x / size), floori(local.z / size))
	var r2 := radius * radius
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 2):
			for i in g.get(Vector2i(x, y), []):
				var dx := arr[i * 12 + 3] - local.x
				var dz := arr[i * 12 + 11] - local.z
				if dx * dx + dz * dz < r2:
					return true
	return false


func append_instances(t: int, adds: PackedFloat32Array, offs: PackedFloat32Array) -> void:
	if adds.is_empty():
		return
	var arr: PackedFloat32Array = data.transforms[t]
	var off: PackedFloat32Array = data.offsets[t]
	data.transforms[t] = PackedFloat32Array()
	data.offsets[t] = PackedFloat32Array()
	var start := floori(arr.size() / 12.0)
	arr.append_array(adds)
	off.append_array(offs)
	data.transforms[t] = arr
	data.offsets[t] = off
	if _grids.has(t):
		var size := maxf(data.types[t].radius, 0.5)
		for i in range(start, floori(arr.size() / 12.0)):
			var key := Vector2i(floori(arr[i * 12 + 3] / size), floori(arr[i * 12 + 11] / size))
			if not _grids[t].has(key):
				_grids[t][key] = []
			_grids[t][key].append(i)


func remove_where(t: int, keep: Callable) -> int:
	var arr: PackedFloat32Array = data.transforms[t]
	var off: PackedFloat32Array = data.offsets[t]
	var out := PackedFloat32Array()
	var out_off := PackedFloat32Array()
	var removed := 0
	for i in floori(arr.size() / 12.0):
		if keep.call(Vector3(arr[i * 12 + 3], arr[i * 12 + 7], arr[i * 12 + 11]), i):
			out.append_array(arr.slice(i * 12, i * 12 + 12))
			out_off.append(off[i] if i < off.size() else 0.0)
		else:
			removed += 1
	data.transforms[t] = out
	data.offsets[t] = out_off
	_grids.erase(t)
	return removed


func snap_to_ground(land: LandscapeData, world_rect: Rect2 = Rect2()) -> void:
	if data == null or land == null or not land.is_valid():
		return
	for t in data.types.size():
		var arr: PackedFloat32Array = data.transforms[t]
		var off: PackedFloat32Array = data.offsets[t]
		var dirty := {}
		for i in floori(arr.size() / 12.0):
			var local := Vector3(arr[i * 12 + 3], arr[i * 12 + 7], arr[i * 12 + 11])
			var world := to_global(local)
			if world_rect.size != Vector2.ZERO and not world_rect.grow(2.0).has_point(Vector2(world.x, world.z)):
				continue
			var h := land.height_at(world)
			if is_nan(h):
				continue
			var y := to_local(Vector3(world.x, h, world.z)).y + (off[i] if i < off.size() else 0.0)
			if absf(y - local.y) > 1e-4:
				arr[i * 12 + 7] = y
				dirty[Vector2i(floori(local.x / CELL), floori(local.z / CELL))] = true
		if not dirty.is_empty():
			data.transforms[t] = arr
			rebuild_type(t, dirty)


func _on_heights_changed(world_rect: Rect2) -> void:
	var hub := get_landscape()
	if hub != null:
		snap_to_ground(hub.get_data(), world_rect)


func _build_collision() -> void:
	if is_instance_valid(_body):
		_body.queue_free()
	_body = null
	for t in data.types.size():
		var type: LandscapeFoliageType = data.types[t]
		if type == null or type.collision_radius <= 0.0:
			continue
		if _body == null:
			_body = StaticBody3D.new()
			add_child(_body, false, Node.INTERNAL_MODE_BACK)
		var shape := CylinderShape3D.new()
		shape.radius = type.collision_radius
		shape.height = type.collision_height
		var arr: PackedFloat32Array = data.transforms[t]
		for i in floori(arr.size() / 12.0):
			var cs := CollisionShape3D.new()
			cs.shape = shape
			var xf := LandscapeFoliageData.unpack(arr, i)
			var s := xf.basis.get_scale()
			cs.position = xf.origin + Vector3.UP * type.collision_height * 0.5 * s.y
			_body.add_child(cs)
