# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_foliage_data.gd
@tool
class_name LandscapeFoliageData
extends Resource

@export var types: Array[LandscapeFoliageType] = []
@export var transforms: Array[PackedFloat32Array] = []
@export var offsets: Array[PackedFloat32Array] = []


func ensure_arrays() -> void:
	while transforms.size() < types.size():
		transforms.append(PackedFloat32Array())
	while offsets.size() < types.size():
		offsets.append(PackedFloat32Array())


func count(type_index: int) -> int:
	if type_index < 0 or type_index >= transforms.size():
		return 0
	return floori(transforms[type_index].size() / 12.0)


func total() -> int:
	var n := 0
	for i in transforms.size():
		n += count(i)
	return n


func snapshot(type_index: int) -> Array:
	ensure_arrays()
	return [transforms[type_index].duplicate(), offsets[type_index].duplicate()]


func restore(type_index: int, state: Array) -> void:
	ensure_arrays()
	transforms[type_index] = state[0]
	offsets[type_index] = state[1]
	emit_changed()


static func pack(t: Transform3D) -> PackedFloat32Array:
	return PackedFloat32Array([t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y, t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z])


static func unpack(a: PackedFloat32Array, i: int) -> Transform3D:
	var o := i * 12
	return Transform3D(Basis(Vector3(a[o], a[o + 4], a[o + 8]), Vector3(a[o + 1], a[o + 5], a[o + 9]), Vector3(a[o + 2], a[o + 6], a[o + 10])), Vector3(a[o + 3], a[o + 7], a[o + 11]))
