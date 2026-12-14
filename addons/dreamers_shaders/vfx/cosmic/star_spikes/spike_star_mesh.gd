# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), VFX/Combat/Scripts/space_fx.gd
@tool
class_name SpikeStarMesh
extends MeshInstance3D

@export_range(4, 64) var count: int = 18:
	set(value):
		count = value
		mesh = build(count)


func _ready() -> void:
	mesh = build(count)


static func build(spikes: int) -> ArrayMesh:
	var verts := PackedVector3Array()
	var custom := PackedFloat32Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in spikes:
		var dir: Vector3
		if i < 4:
			dir = Vector3(cos(TAU * i / 4.0 + PI * 0.25), sin(TAU * i / 4.0 + PI * 0.25), 0.0)
		else:
			dir = Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.9), rng.randf_range(-1, 1)).normalized()
		var rnd := 1.0 if i < 4 else rng.randf_range(0.1, 0.8)
		var side := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
		var up := dir.cross(side).normalized()
		var w := 0.05 if i < 4 else 0.035
		var ring: Array[Vector3] = [dir * 0.1 + side * w, dir * 0.1 + up * w, dir * 0.1 - side * w, dir * 0.1 - up * w]
		for k in 4:
			var r0 := ring[k]
			var r1 := ring[(k + 1) % 4]
			for v: Vector3 in [Vector3.ZERO, r0, r1, r0, dir, r1]:
				verts.append(v)
				custom.append_array(PackedFloat32Array([dir.x, dir.y, dir.z, rnd]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return out
