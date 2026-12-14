# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Tests/Scripts/sci_fi_cube.gd
@tool
class_name VoxelMaterialize
extends Node3D

signal finished

const SURFACE_SHADER := preload("voxel_materialize.gdshader")
const BITS_SHADER := preload("voxel_bits.gdshader")

@export_range(0.0, 1.0) var progress: float = 1.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		_apply(progress)
@export_tool_button("Rebuild", "Reload") var rebuild_button: Callable = rebuild

@export_group("Playback")
@export var auto_start: bool = true
@export var start_delay: float = 0.2
@export var build_duration: float = 2.4
@export var settle_duration: float = 1.0
@export var loop: bool = false
@export var loop_hold: float = 1.0
@export var restore_on_finish: bool = true:
	set(value):
		restore_on_finish = value
		_apply(progress)
@export var editor_animate: bool = false:
	set(value):
		editor_animate = value
		_clock = 0.0
		_apply(progress)

@export_group("Voxels")
@export_range(2, 64) var voxel_resolution: int = 16:
	set(value):
		voxel_resolution = value
		_rebuild_if_built()
@export_range(0.2, 1.0) var cube_fill: float = 0.82:
	set(value):
		cube_fill = value
		_rebuild_if_built()
@export var protrude_factor: float = 2.2:
	set(value):
		protrude_factor = value
		_rebuild_if_built()
@export_range(0.0, 1.0) var cube_density: float = 0.35:
	set(value):
		cube_density = value
		_rebuild_if_built()
@export var max_cubes: int = 8000:
	set(value):
		max_cubes = value
		_rebuild_if_built()
@export_range(0.0, 1.0) var order_bias: float = 0.4:
	set(value):
		order_bias = value
		_rebuild_if_built()

@export_group("Look")
@export_range(0.05, 0.9) var materialize_tail: float = 0.35:
	set(value):
		materialize_tail = value
		_push_look()
@export_range(0.0, 1.0) var mesh_glitch: float = 0.6:
	set(value):
		mesh_glitch = value
		_push_look()
@export_range(0.0, 1.0) var cube_glitch: float = 0.6:
	set(value):
		cube_glitch = value
		_push_look()
@export var mesh_emission: float = 3.0:
	set(value):
		mesh_emission = value
		_push_look()
@export var cube_emission: float = 9.0:
	set(value):
		cube_emission = value
		_push_look()
@export var cold_color: Color = Color(0.3, 0.78, 1.0):
	set(value):
		cold_color = value
		_push_look()
@export var white_color: Color = Color(0.93, 0.97, 1.0):
	set(value):
		white_color = value
		_push_look()

var _targets: Array = []
var _saved_override: Array = []
var _saved_surfaces: Array = []
var _target_materials: Array = []
var _surface_materials: Array[ShaderMaterial] = []
var _cube_materials: Array[ShaderMaterial] = []
var _cube_nodes: Array = []
var _cell: float = 0.0625
var _built: bool = false
var _effect_on: bool = false
var _clock: float = 0.0
var _tween: Tween


func _ready() -> void:
	set_process(Engine.is_editor_hint())
	_build()
	if not Engine.is_editor_hint() and auto_start:
		play()
	else:
		_apply(progress)


func _process(delta: float) -> void:
	if not editor_animate:
		return
	var span := maxf(build_duration + settle_duration, 0.0001)
	_clock = fmod(_clock + delta, span + loop_hold)
	_apply(minf(_clock / span, 1.0))


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_EDITOR_PRE_SAVE:
			_show_original()
		NOTIFICATION_EDITOR_POST_SAVE:
			_apply(progress)


func play() -> void:
	if _tween != null:
		_tween.kill()
	progress = 0.0
	_tween = create_tween()
	_tween.tween_interval(start_delay)
	_tween.tween_property(self, ^"progress", 1.0, build_duration + settle_duration)
	_tween.tween_callback(_on_played)


func rebuild() -> void:
	_show_original()
	for node: Variant in _cube_nodes:
		if is_instance_valid(node):
			(node as Node).queue_free()
	_cube_nodes.clear()
	_built = false
	_build()
	_apply(progress)


static func cell_hash(cell: Vector3i) -> float:
	var h := ((cell.x + 4096) * 73856093) ^ ((cell.y + 4096) * 19349663) ^ ((cell.z + 4096) * 83492791)
	h &= 0xFFFFFFFF
	h = (((h >> 16) ^ h) * 73244475) & 0xFFFFFFFF
	h = (((h >> 16) ^ h) * 73244475) & 0xFFFFFFFF
	h = (h >> 16) ^ h
	return float(h & 0xFFFFFF) / 16777216.0


func _on_played() -> void:
	finished.emit()
	if loop:
		_tween = create_tween()
		_tween.tween_interval(loop_hold)
		_tween.tween_callback(play)


func _rebuild_if_built() -> void:
	if _built:
		rebuild()


func _build() -> void:
	if not is_inside_tree():
		return
	_targets.clear()
	_saved_override.clear()
	_saved_surfaces.clear()
	_target_materials.clear()
	_surface_materials.clear()
	_cube_materials.clear()
	_collect(self)
	var longest := 0.0
	for target: MeshInstance3D in _targets:
		longest = maxf(longest, target.mesh.get_aabb().get_longest_axis_size())
	_cell = maxf(longest, 0.0001) / float(voxel_resolution)
	for target: MeshInstance3D in _targets:
		_saved_override.append(target.material_override)
		var surfaces: Array[Material] = []
		for i in target.mesh.get_surface_count():
			surfaces.append(target.get_surface_override_material(i))
		_saved_surfaces.append(surfaces)
		_make_surface_materials(target)
		_make_cubes(target)
	_built = true
	_effect_on = false
	_push_look()


func _collect(node: Node) -> void:
	for child in node.get_children():
		if child is MeshInstance3D and (child as MeshInstance3D).mesh != null:
			_targets.append(child)
		_collect(child)


func _make_surface_materials(target: MeshInstance3D) -> void:
	var box := target.mesh.get_aabb()
	var materials: Array[ShaderMaterial] = []
	for i in target.mesh.get_surface_count():
		var mat := ShaderMaterial.new()
		mat.shader = SURFACE_SHADER
		mat.set_shader_parameter(&"mesh_min", box.position)
		mat.set_shader_parameter(&"mesh_size", box.size)
		mat.set_shader_parameter(&"cell_size", _cell)
		_copy_surface(mat, _source_material(target, i))
		materials.append(mat)
		_surface_materials.append(mat)
	_target_materials.append(materials)


func _source_material(target: MeshInstance3D, surface: int) -> Material:
	if target.material_override != null:
		return target.material_override
	var override := target.get_surface_override_material(surface)
	if override != null:
		return override
	return target.mesh.surface_get_material(surface)


func _copy_surface(mat: ShaderMaterial, source: Material) -> void:
	var albedo := Color.WHITE
	var vertex_color := true
	var emission := Color.BLACK
	var energy := 0.0
	var metallic := 0.0
	var roughness := 0.6
	if source is BaseMaterial3D:
		var base_material := source as BaseMaterial3D
		albedo = base_material.albedo_color
		vertex_color = base_material.vertex_color_use_as_albedo
		if base_material.emission_enabled:
			emission = base_material.emission
			energy = base_material.emission_energy_multiplier
		metallic = base_material.metallic
		roughness = base_material.roughness
	mat.set_shader_parameter(&"surface_albedo", albedo)
	mat.set_shader_parameter(&"use_vertex_color", vertex_color)
	mat.set_shader_parameter(&"surface_emission", emission)
	mat.set_shader_parameter(&"surface_emission_energy", energy)
	mat.set_shader_parameter(&"surface_metallic", metallic)
	mat.set_shader_parameter(&"surface_roughness", roughness)


func _make_cubes(target: MeshInstance3D) -> void:
	var mesh := target.mesh
	var box := mesh.get_aabb()
	var cells: Dictionary[Vector3i, Array] = {}
	for s in mesh.get_surface_count():
		if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		_sample_surface(mesh.surface_get_arrays(s), box.position, cells)
	var keys: Array[Vector3i] = []
	for key: Vector3i in cells:
		if cell_hash(key + Vector3i(977, 211, 503)) < cube_density:
			keys.append(key)
	var count := mini(keys.size(), max_cubes)
	if count <= 0:
		return
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * _cell * cube_fill
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = cube
	multimesh.instance_count = count
	for i in count:
		var key := keys[i]
		var entry: Array = cells[key]
		var spot: Vector3 = entry[0] / float(entry[2])
		var up: Vector3 = (entry[1] as Vector3).normalized()
		if up.is_zero_approx():
			up = Vector3.UP
		multimesh.set_instance_transform(i, _orient(spot, up))
		var seed_value := cell_hash(key)
		var level := clampf((float(key.y) + 0.5) * _cell / maxf(box.size.y, 0.0001), 0.0, 1.0)
		multimesh.set_instance_custom_data(i, Color(lerpf(seed_value, level, order_bias), seed_value, 0.0, 1.0))
	var mat := ShaderMaterial.new()
	mat.shader = BITS_SHADER
	mat.set_shader_parameter(&"rise", _cell * protrude_factor)
	mat.set_shader_parameter(&"half_size", _cell * cube_fill * 0.5)
	var node := MultiMeshInstance3D.new()
	node.multimesh = multimesh
	node.material_override = mat
	node.visible = false
	target.add_child(node, false, Node.INTERNAL_MODE_BACK)
	_cube_nodes.append(node)
	_cube_materials.append(mat)


func _sample_surface(arrays: Array, origin: Vector3, cells: Dictionary[Vector3i, Array]) -> void:
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals := PackedVector3Array()
	if arrays[Mesh.ARRAY_NORMAL] != null:
		normals = arrays[Mesh.ARRAY_NORMAL]
	var indices := PackedInt32Array()
	if arrays[Mesh.ARRAY_INDEX] != null:
		indices = arrays[Mesh.ARRAY_INDEX]
	var indexed := not indices.is_empty()
	var smooth := normals.size() == verts.size()
	var corners := indices.size() if indexed else verts.size()
	for t in range(0, corners - 2, 3):
		var ia := indices[t] if indexed else t
		var ib := indices[t + 1] if indexed else t + 1
		var ic := indices[t + 2] if indexed else t + 2
		var a := verts[ia]
		var b := verts[ib]
		var c := verts[ic]
		var longest := maxf((b - a).length(), maxf((c - b).length(), (a - c).length()))
		if longest <= 0.0:
			continue
		var face := (c - a).cross(b - a).normalized()
		var na := normals[ia] if smooth else face
		var nb := normals[ib] if smooth else face
		var nc := normals[ic] if smooth else face
		var steps := clampi(ceili(longest / (_cell * 0.5)), 1, 64)
		for i in steps:
			for j in steps - i:
				var u := (float(i) + 0.333) / float(steps)
				var v := (float(j) + 0.333) / float(steps)
				var w := 1.0 - u - v
				var spot := a * w + b * u + c * v
				var up := (na * w + nb * u + nc * v).normalized()
				var key := Vector3i(((spot - origin) / _cell - up * 0.5).floor())
				if cells.has(key):
					var entry: Array = cells[key]
					entry[0] += spot
					entry[1] += up
					entry[2] += 1
				else:
					cells[key] = [spot, up, 1]


static func _orient(spot: Vector3, up: Vector3) -> Transform3D:
	var side := Vector3.RIGHT if absf(up.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD
	var x := side.cross(up).normalized()
	return Transform3D(Basis(x, up, x.cross(up).normalized()), spot)


func _apply(value: float) -> void:
	if not _built:
		return
	if restore_on_finish and value >= 0.999:
		_show_original()
		return
	_show_effect()
	var span := maxf(build_duration + settle_duration, 0.0001)
	var split := build_duration / span
	var build := clampf(value / maxf(split, 0.0001), 0.0, 1.0)
	build = 1.0 - pow(1.0 - build, 3.0)
	var settle := clampf((value - split) / maxf(1.0 - split, 0.0001), 0.0, 1.0)
	for mat in _surface_materials:
		mat.set_shader_parameter(&"progress", build)
		mat.set_shader_parameter(&"settle", settle)
	for mat in _cube_materials:
		mat.set_shader_parameter(&"progress", build)


func _push_look() -> void:
	for mat in _surface_materials:
		mat.set_shader_parameter(&"order_bias", order_bias)
		mat.set_shader_parameter(&"materialize_tail", materialize_tail)
		mat.set_shader_parameter(&"glitch", mesh_glitch)
		mat.set_shader_parameter(&"emission_strength", mesh_emission)
		mat.set_shader_parameter(&"cold_color", cold_color)
		mat.set_shader_parameter(&"white_color", white_color)
	for mat in _cube_materials:
		mat.set_shader_parameter(&"glitch", cube_glitch)
		mat.set_shader_parameter(&"emission_strength", cube_emission)
		mat.set_shader_parameter(&"cold_color", cold_color)
		mat.set_shader_parameter(&"white_color", white_color)


func _show_effect() -> void:
	if _effect_on:
		return
	for t in _targets.size():
		if not is_instance_valid(_targets[t]):
			continue
		var target: MeshInstance3D = _targets[t]
		var materials: Array = _target_materials[t]
		target.material_override = null
		for i in materials.size():
			target.set_surface_override_material(i, materials[i])
	_set_cubes_visible(true)
	_effect_on = true


func _show_original() -> void:
	if not _effect_on:
		return
	for t in _targets.size():
		if not is_instance_valid(_targets[t]):
			continue
		var target: MeshInstance3D = _targets[t]
		var surfaces: Array = _saved_surfaces[t]
		target.material_override = _saved_override[t]
		for i in surfaces.size():
			target.set_surface_override_material(i, surfaces[i])
	_set_cubes_visible(false)
	_effect_on = false


func _set_cubes_visible(shown: bool) -> void:
	for node: Variant in _cube_nodes:
		if is_instance_valid(node):
			(node as Node3D).visible = shown
