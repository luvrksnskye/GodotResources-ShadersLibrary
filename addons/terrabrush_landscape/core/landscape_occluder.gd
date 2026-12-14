# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_occluder.gd
class_name LandscapeOccluder
extends OccluderInstance3D

@export_range(1.0, 16.0, 0.5) var step := 4.0
@export_range(0.0, 6.0, 0.1) var sink := 1.2


func build(hub: Landscape) -> bool:
	var data := hub.get_data()
	if data == null or not data.is_valid():
		return false
	var terrain := hub.get_terrain()
	var b: Rect2 = data.local_bounds()
	var nx := maxi(int(ceil(b.size.x / step)), 1) + 1
	var nz := maxi(int(ceil(b.size.y / step)), 1) + 1
	var verts := PackedVector3Array()
	verts.resize(nx * nz)
	var keep := PackedByteArray()
	keep.resize(nx * nz)
	var half := step * 0.5
	for z in nz:
		for x in nx:
			var lx := minf(b.position.x + x * step, b.end.x)
			var lz := minf(b.position.y + z * step, b.end.y)
			var lo := INF
			for o: Vector2 in [Vector2.ZERO, Vector2(-half, -half), Vector2(half, -half), Vector2(-half, half), Vector2(half, half)]:
				var h := data.height_local(clampf(lx + o.x, b.position.x, b.end.x), clampf(lz + o.y, b.position.y, b.end.y))
				if not is_nan(h):
					lo = minf(lo, h)
			keep[z * nx + x] = 1 if lo < INF else 0
			verts[z * nx + x] = Vector3(lx, (lo if lo < INF else 0.0) - sink, lz)
	var idx := PackedInt32Array()
	for z in nz - 1:
		for x in nx - 1:
			var a := z * nx + x
			var c := a + nx
			if keep[a] and keep[a + 1] and keep[c] and keep[c + 1]:
				idx.append_array([a, c, a + 1, a + 1, c, c + 1])
	if idx.is_empty():
		return false
	var shape := ArrayOccluder3D.new()
	shape.set_arrays(verts, idx)
	occluder = shape
	top_level = true
	global_transform = terrain.global_transform
	return true
