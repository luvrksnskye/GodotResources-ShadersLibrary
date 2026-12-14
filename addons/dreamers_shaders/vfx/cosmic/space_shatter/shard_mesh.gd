# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), VFX/Combat/Scripts/space_fx.gd
@tool
class_name ShardMesh
extends MeshInstance3D

enum Shape { SPHERE, DISC }

@export var shape: Shape = Shape.SPHERE:
	set(value):
		shape = value
		mesh = build(shape)


func _ready() -> void:
	mesh = build(shape)


static func build(kind: Shape) -> ArrayMesh:
	return _shards(_disc_tris() if kind == Shape.DISC else _sphere_tris())


static func _shards(tris: Array) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var custom := PackedFloat32Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var bary: Array[Color] = [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)]
	for t: Array in tris:
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var centre := (a + b + c) / 3.0
		var n := (b - a).cross(c - a).normalized()
		var rnd := rng.randf()
		var corners: Array[Vector3] = [a, b, c]
		for i in 3:
			verts.append(corners[i])
			normals.append(n)
			colors.append(bary[i])
			custom.append_array(PackedFloat32Array([centre.x, centre.y, centre.z, rnd]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return out


static func _sphere_tris() -> Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var p: Array[Vector3] = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t),
		Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var faces := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	var tris := []
	for f: Array in faces:
		tris.append([p[f[0]].normalized() * 0.5, p[f[1]].normalized() * 0.5, p[f[2]].normalized() * 0.5])
	for _level in 2:
		var next := []
		for tri: Array in tris:
			var a: Vector3 = tri[0]
			var b: Vector3 = tri[1]
			var c: Vector3 = tri[2]
			var ab := ((a + b) * 0.5).normalized() * 0.5
			var bc := ((b + c) * 0.5).normalized() * 0.5
			var ca := ((c + a) * 0.5).normalized() * 0.5
			next.append_array([[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]])
		tris = next
	return tris


static func _disc_tris() -> Array:
	var rings := 6
	var segs := 22
	var grid := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for r in rings + 1:
		for s in segs:
			var radius := float(r) / float(rings) * 0.5
			var ang := TAU * float(s) / float(segs)
			if r > 0 and r < rings:
				radius += rng.randf_range(-0.03, 0.03)
				ang += rng.randf_range(-0.08, 0.08)
			grid[Vector2i(r, s)] = Vector3(cos(ang) * radius, 0.0, sin(ang) * radius)
	var tris := []
	for r in rings:
		for s in segs:
			var s2 := (s + 1) % segs
			var a: Vector3 = grid[Vector2i(r, s)]
			var b: Vector3 = grid[Vector2i(r, s2)]
			var c: Vector3 = grid[Vector2i(r + 1, s)]
			var d: Vector3 = grid[Vector2i(r + 1, s2)]
			if r == 0:
				tris.append([Vector3.ZERO, d, c])
			elif (r + s) % 2 == 0:
				tris.append([a, d, c])
				tris.append([a, b, d])
			else:
				tris.append([a, b, c])
				tris.append([b, d, c])
	return tris
