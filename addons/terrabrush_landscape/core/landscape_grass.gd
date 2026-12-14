# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_grass.gd
@tool
class_name LandscapeGrass
extends Node3D

enum Source { TEXTURE_LAYER, MASK, EVERYWHERE, FOLIAGE_LAYER }
enum Style { DREAMERS, TERRABRUSH_SHADER }
enum Size { SHORT, NORMAL, TALL, CUSTOM }

const GRASS_SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_grass.gdshader")
const FLOWER_SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_flowers.gdshader")
const FLOWER_SET_SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_flower_set.gdshader")
const CLOVER_SHADER := preload("res://addons/terrabrush_landscape/shaders/landscape_clover.gdshader")
const GROUND_FIELD_SHADER := preload("res://addons/terrabrush_landscape/shaders/ground_field.gdshader")
const PLACEMENT_SHADER := preload("res://addons/terrabrush_landscape/shaders/grass_placement.gdshader")
const PLACEMENT_PARAMS: Array[StringName] = [&"source_kind", &"source_index", &"weight_min", &"weight_max", &"spacing", &"avoid_water", &"avoid_mask", &"avoid_mask_threshold", &"cluster_amount", &"cluster_scale", &"water_count", &"water_boxes", &"water_levels", &"HeightmapTextures", &"Splatmaps", &"WaterTextures", &"LandscapeMasks", &"LandscapeFoliage", &"LandscapeOrigin", &"LandscapeTextureCount", &"LandscapeMaskCount", &"LandscapeHasWater", &"ZonesSize", &"Resolution", &"ZonesMap", &"NumberOfZones"]
const PLACEMENT_RUNTIME: Array[StringName] = [&"placement_map", &"placement_rect"]
const TB_FOLIAGE_INCLUDE := "res://addons/terrabrush/Resources/Shaders/foliage_multimesh_shader_include.gdshaderinc"
const COMPAT_INCLUDE := "res://addons/terrabrush_landscape/shaders/landscape_foliage_compat.gdshaderinc"
const TB_DEFAULT_NOISE := "res://addons/terrabrush/Resources/DefaultNoise.tres"
const SIZE_HEIGHTS := [0.22, 0.4, 0.85]
const GROUND_PARAMS := [&"grass_blend_enabled", &"grass_tint_color", &"grass_tint_strength", &"grass_preserve_detail", &"grass_slope_min", &"grass_slope_max", &"grass_height_min", &"grass_height_max", &"grass_height_fade", &"grass_noise_scale", &"grass_noise_amount", &"variation_scale", &"variation_detail", &"value_variation", &"tint_variation", &"paint_warm_tint", &"paint_cool_tint", &"toon_steps", &"toon_softness", &"toon_amount", &"desaturation", &"pastel_lift", &"sky_tint_amount", &"night_darken", &"pastel_enabled", &"pastel_amount", &"pastel_saturation", &"pastel_value_floor", &"pastel_quantize"]

@export var source := Source.TEXTURE_LAYER:
	set(v):
		source = v
		_bind()
@export var source_index := 0:
	set(v):
		source_index = v
		_bind()
@export var mask_name: StringName = &"":
	set(v):
		mask_name = v
		_bind()
@export_range(0.5, 64.0, 0.1) var density := 8.0:
	set(v):
		density = v
		_reset()
@export_range(4.0, 64.0, 1.0) var chunk_size := 16.0:
	set(v):
		chunk_size = v
		_reset()
@export_range(8.0, 400.0, 1.0) var view_distance := 70.0:
	set(v):
		view_distance = v
		_reset()
@export var blade_mesh: Mesh:
	set(v):
		blade_mesh = v
		_reset()
@export var material: ShaderMaterial:
	set(v):
		material = v
		_reset()
@export var style := Style.DREAMERS:
	set(v):
		style = v
		if definition != null and is_inside_tree():
			apply_terrabrush_definition(definition)
@export_range(1, 40) var clump_blades := 12:
	set(v):
		clump_blades = v
		_reset()
@export var definition: Resource:
	set(v):
		definition = v
		if v != null and is_inside_tree():
			apply_terrabrush_definition(v)
@export var flower_set: Resource:
	set(v):
		flower_set = v
		if v != null and is_inside_tree():
			apply_flower_set(v)
@export var clover := false:
	set(v):
		clover = v
		if v and is_inside_tree():
			apply_clover()
@export var size := Size.NORMAL:
	set(v):
		size = v
		_reset()
		_bind()
@export_range(0.05, 4.0, 0.01) var size_multiplier := 1.0:
	set(v):
		size_multiplier = v
		_reset()
		_bind()
@export var keep_coverage := true:
	set(v):
		keep_coverage = v
		_reset()
		_bind()
@export var match_ground := true:
	set(v):
		match_ground = v
		_bind()
@export var avoid_puddles := true:
	set(v):
		avoid_puddles = v
		_bind()
@export var cast_shadow := false:
	set(v):
		cast_shadow = v
		_reset()
@export_range(0.0, 80.0, 0.5) var shadow_distance := 0.0:
	set(v):
		shadow_distance = v
		_reset()

@export_group("Natural Variation")
@export_range(0.05, 4.0, 0.01) var scale_min := 1.0:
	set(v):
		scale_min = v
		_bind_variation()
@export_range(0.05, 4.0, 0.01) var scale_max := 1.0:
	set(v):
		scale_max = v
		_bind_variation()
@export_range(0.0, 1.0, 0.01) var width_variation := 0.0:
	set(v):
		width_variation = v
		_bind_variation()
@export_range(0.0, 45.0, 0.5, "suffix:deg") var random_pitch := 0.0:
	set(v):
		random_pitch = v
		_bind_variation()
@export_range(0.0, 1.0, 0.01) var align_to_normal := 0.0:
	set(v):
		align_to_normal = v
		_bind_variation()
@export_range(-0.5, 0.5, 0.005, "suffix:m") var z_offset_min := 0.0:
	set(v):
		z_offset_min = v
		_bind_variation()
@export_range(-0.5, 0.5, 0.005, "suffix:m") var z_offset_max := 0.0:
	set(v):
		z_offset_max = v
		_bind_variation()

var _lod_meshes: Array = []
var _spans := {}
var _chunks := {}
var _pool: Array = []
var _center := Vector2i(1 << 30, 1 << 30)
var _hub: Landscape
var _water_clock := 0.0
var _compat := false
var _interactors: Array[Vector4] = []
var _ground_passes: Array = []
var _contacts: Array[Vector4] = []
var _ground_origin := Vector2(INF, INF)
var _ground_extent := 0.0
var _ground_clock := 0.0
var _save_kept := {}
var _placement: SubViewport
var _placement_mat: ShaderMaterial
var _placement_center := Vector2i(1 << 30, 1 << 30)
var _placement_dirty := true


func _ready() -> void:
	_interactors.resize(16)
	add_to_group(Landscape.LISTENER_GROUP)
	add_to_group(Landscape.QUALITY_GROUP)
	if material == null and clover:
		apply_clover()
	if material == null and flower_set != null:
		apply_flower_set(flower_set)
	if material == null and definition != null:
		apply_terrabrush_definition(definition)
	if material == null:
		material = ShaderMaterial.new()
		material.shader = FLOWER_SHADER if blade_mesh != null else GRASS_SHADER
	_hub = _find_hub()
	if _hub != null and not _hub.landscape_rebuilt.is_connected(_bind):
		_hub.landscape_rebuilt.connect(_bind)
	if _hub != null and not _hub.heights_changed.is_connected(_on_heights_changed):
		_hub.heights_changed.connect(_on_heights_changed)
		_hub.layers_changed.connect(_on_layers_changed)
	_bind()
	if not Engine.is_editor_hint() and LandscapeInteraction.find_in(get_tree()) == null:
		var field := LandscapeInteraction.new()
		field.name = "LandscapeInteraction"
		var host: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
		host.add_child.call_deferred(field)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		_save_kept = LandscapeData.strip_runtime(material)
		if material != null:
			for param in PLACEMENT_RUNTIME:
				var value = material.get_shader_parameter(param)
				if value != null:
					_save_kept[param] = value
					material.set_shader_parameter(param, null)
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		LandscapeData.restore_runtime(material, _save_kept)
		_save_kept = {}
		_placement_dirty = true


func _find_hub() -> Landscape:
	var p := get_parent()
	while p != null:
		if p is Landscape:
			return p
		for c in p.get_children():
			if c is Landscape:
				return c
		p = p.get_parent()
	return null


func _on_landscape_bind(_landscape: Landscape) -> void:
	_bind()


func _on_heights_changed(_rect: Rect2) -> void:
	_placement_dirty = true


func _on_layers_changed(_kind: int, _index: int, _rect: Rect2) -> void:
	_placement_dirty = true


func _bind() -> void:
	if not is_inside_tree() or material == null:
		return
	if _hub == null:
		_hub = _find_hub()
	if _hub == null:
		return
	_hub.bind_material(material)
	var kind := int(source)
	var index := source_index
	if source == Source.MASK:
		var m := _hub.get_mask_index(mask_name)
		index = maxi(m, 0)
		if m < 0:
			kind = 2
	material.set_shader_parameter(&"source_kind", kind)
	material.set_shader_parameter(&"source_index", index)
	if not _compat:
		material.set_shader_parameter(&"height_scale", height_scale())
	_bind_variation()
	_bind_ground()
	var puddles := _hub.get_mask_index(&"puddles")
	material.set_shader_parameter(&"avoid_mask", puddles if avoid_puddles and puddles >= 0 and not (source == Source.MASK and mask_name == &"puddles") else -1)
	material.set_shader_parameter(&"spacing", spacing())
	material.set_shader_parameter(&"view_distance", reach())
	material.set_shader_parameter(&"lod_start", reach() * 0.35)
	material.set_shader_parameter(&"LandscapeViewDistance", reach())
	if source == Source.FOLIAGE_LAYER:
		var data := _hub.get_data()
		var arr: Texture2DArray = data.foliage_array(source_index) if data != null and data.is_valid() else null
		if arr != null:
			material.set_shader_parameter(&"LandscapeFoliage", arr)
			material.set_shader_parameter(&"FoliageTextures", arr)
		else:
			material.set_shader_parameter(&"source_kind", 2)
	if blade_mesh != null:
		material.set_shader_parameter(&"mesh_shape", true)
		material.set_shader_parameter(&"mesh_height", maxf(blade_mesh.get_aabb().end.y, 0.01))
	elif not _compat:
		material.set_shader_parameter(&"mesh_shape", true)
		material.set_shader_parameter(&"mesh_height", 1.0)
	_placement_dirty = true
	if _placement != null:
		material.set_shader_parameter(&"placement_rect", Vector4.ZERO)


func _bind_variation() -> void:
	if material == null or _compat:
		return
	material.set_shader_parameter(&"scale_min", minf(scale_min, scale_max))
	material.set_shader_parameter(&"scale_max", maxf(scale_min, scale_max))
	material.set_shader_parameter(&"width_variation", width_variation)
	material.set_shader_parameter(&"random_pitch", random_pitch)
	material.set_shader_parameter(&"align_to_normal", align_to_normal)
	material.set_shader_parameter(&"z_offset_min", minf(z_offset_min, z_offset_max))
	material.set_shader_parameter(&"z_offset_max", maxf(z_offset_min, z_offset_max))


func set_variation(values: Dictionary) -> void:
	for key: String in values:
		set(key, values[key])


func natural_preset() -> Dictionary:
	if clover:
		return {"scale_min": 0.85, "scale_max": 1.2, "width_variation": 0.25, "random_pitch": 6.0, "align_to_normal": 0.6, "z_offset_min": -0.01, "z_offset_max": 0.0}
	if flower_set != null or (blade_mesh != null and material != null and material.shader == FLOWER_SHADER):
		return {"scale_min": 0.8, "scale_max": 1.2, "width_variation": 0.2, "random_pitch": 10.0, "align_to_normal": 0.2, "z_offset_min": -0.02, "z_offset_max": 0.0}
	return {"scale_min": 0.8, "scale_max": 1.25, "width_variation": 0.3, "random_pitch": 12.0, "align_to_normal": 0.25, "z_offset_min": -0.04, "z_offset_max": 0.0}


func even_preset() -> Dictionary:
	return {"scale_min": 1.0, "scale_max": 1.0, "width_variation": 0.0, "random_pitch": 0.0, "align_to_normal": 0.0, "z_offset_min": 0.0, "z_offset_max": 0.0}


func variation() -> Dictionary:
	return {"scale_min": scale_min, "scale_max": scale_max, "width_variation": width_variation, "random_pitch": random_pitch, "align_to_normal": align_to_normal, "z_offset_min": z_offset_min, "z_offset_max": z_offset_max}


func spacing() -> float:
	var d := maxf(density, 0.01) * float(Landscape.by_quality([0.45, 0.7, 1.0, 1.2])) * coverage_boost()
	return chunk_size / maxi(roundi(chunk_size * sqrt(d)), 1)


func reach() -> float:
	return view_distance * float(Landscape.by_quality([0.55, 0.8, 1.0, 1.3]))


func ground_field_size() -> int:
	return int(Landscape.by_quality([192, 256, 512, 512]))


func apply_quality() -> void:
	_free_ground_field()
	_reset()
	_bind()


func height_scale() -> float:
	if _compat or material == null:
		return 1.0
	if size == Size.CUSTOM:
		return size_multiplier
	var lo = material.get_shader_parameter(&"height_min")
	var hi = material.get_shader_parameter(&"height_max")
	var mean := (float(lo if lo != null else 0.35) + float(hi if hi != null else 0.8)) * 0.5
	return SIZE_HEIGHTS[size] / maxf(mean, 0.01) * size_multiplier


func coverage_boost() -> float:
	if not keep_coverage or _compat:
		return 1.0
	var s := height_scale()
	var follow = material.get_shader_parameter(&"width_follow") if material != null else null
	var w := pow(maxf(s, 0.05), 1.0 - float(follow if follow != null else 0.5))
	return clampf(1.0 / (w * w), 1.0, float(Landscape.by_quality([1.0, 1.3, 1.6, 1.8])))


func _reset() -> void:
	for node in _chunks.values():
		node.queue_free()
	for node in _pool:
		node.queue_free()
	_chunks.clear()
	_pool.clear()
	_lod_meshes.clear()
	_spans.clear()
	_center = Vector2i(1 << 30, 1 << 30)
	_bind()


func _lod_mesh(level: int) -> Mesh:
	if blade_mesh != null:
		return mesh_lods(blade_mesh)[level]
	var counts := [clump_blades, maxi(int(ceil(clump_blades * 0.75)), 1), maxi(int(ceil(clump_blades * 0.6)), 1), maxi(int(ceil(clump_blades * 0.35)), 1)]
	var segments := [4, 3, 2, 1]
	return make_clump_mesh(counts[level], segments[level], 0.45, 7)


func _build_lods() -> void:
	var s := spacing()
	var n := maxi(roundi(chunk_size / s), 1)
	var cells: Array = []
	for y in n:
		for x in n:
			cells.append(Vector2(x * s, y * s))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in range(cells.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = cells[i]
		cells[i] = cells[j]
		cells[j] = tmp
	_lod_meshes.clear()
	var fractions := [1.0, 0.8, 0.55, 0.28]
	var blade_fractions := [1.0, 0.53, 0.34, 0.2]
	for level in fractions.size():
		var fill := clampf(1.0 / sqrt(fractions[level] * blade_fractions[level]), 1.0, 3.0)
		var count := maxi(int(cells.size() * fractions[level]), 1)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _lod_mesh(level)
		mm.instance_count = count
		var buffer := PackedFloat32Array()
		buffer.resize(count * 16)
		for i in count:
			var c: Vector2 = cells[i]
			var b := i * 16
			buffer[b] = 1.0
			buffer[b + 5] = 1.0
			buffer[b + 10] = 1.0
			buffer[b + 12] = c.x
			buffer[b + 13] = c.y
			buffer[b + 14] = fill
		mm.buffer = buffer
		_lod_meshes.append(mm)


static var _lod_cache := {}


static func mesh_lods(mesh: Mesh) -> Array:
	if _lod_cache.has(mesh):
		return _lod_cache[mesh]
	var blades := _split_blades(mesh)
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var out: Array = []
	for step in [1, 2, 3, 5]:
		var welded := {}
		var pos := PackedVector3Array()
		var nrm := PackedVector3Array()
		var tex := PackedVector2Array()
		var col := PackedColorArray()
		var idx := PackedInt32Array()
		for b in blades.size():
			if b % step != 0:
				continue
			var shade := float((b * 37) % 100) / 100.0
			for tri in blades[b]:
				for k in 3:
					var vi: int = index[tri * 3 + k] if not index.is_empty() else tri * 3 + k
					var uv: Vector2 = uvs[vi] if not uvs.is_empty() else Vector2.ZERO
					var key := [verts[vi].snapped(Vector3.ONE * 1e-5), uv.snapped(Vector2.ONE * 1e-5), b]
					var at: int = welded.get(key, -1)
					if at < 0:
						at = pos.size()
						welded[key] = at
						pos.append(verts[vi])
						nrm.append(Vector3.UP)
						tex.append(uv)
						col.append(Color(shade, 0.0, 0.0, 1.0))
					idx.append(at)
		var surface := []
		surface.resize(Mesh.ARRAY_MAX)
		surface[Mesh.ARRAY_VERTEX] = pos
		surface[Mesh.ARRAY_NORMAL] = nrm
		surface[Mesh.ARRAY_TEX_UV] = tex
		surface[Mesh.ARRAY_COLOR] = col
		surface[Mesh.ARRAY_INDEX] = idx
		var lod := ArrayMesh.new()
		lod.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
		if mesh.get_surface_count() > 0 and mesh.surface_get_material(0) != null:
			lod.surface_set_material(0, mesh.surface_get_material(0))
		out.append(lod)
	_lod_cache[mesh] = out
	return out


static func _split_blades(mesh: Mesh) -> Array:
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var tri_count := (index.size() if not index.is_empty() else verts.size()) / 3
	var parent := PackedInt32Array()
	parent.resize(tri_count)
	for i in tri_count:
		parent[i] = i
	var owner_of := {}
	for t in tri_count:
		for k in 3:
			var vi: int = index[t * 3 + k] if not index.is_empty() else t * 3 + k
			var key := Vector3i((verts[vi] * 1000.0).round())
			if owner_of.has(key):
				var a := _find(parent, owner_of[key])
				var b := _find(parent, t)
				if a != b:
					parent[b] = a
			else:
				owner_of[key] = t
	var groups := {}
	for t in tri_count:
		var r := _find(parent, t)
		if not groups.has(r):
			groups[r] = []
		groups[r].append(t)
	return groups.values()


static func _find(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		i = parent[i]
	return i


static func make_clump_mesh(blades: int, segments: int, radius: float, seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var index := 0
	for b in blades:
		var ang := rng.randf() * TAU
		var rad := sqrt(rng.randf()) * radius
		var root := Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
		var yaw := rng.randf() * TAU
		var dir := Vector3(cos(yaw), 0.0, sin(yaw))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var height := rng.randf_range(0.6, 1.0)
		var half := rng.randf_range(0.03, 0.055)
		var bend := rng.randf_range(0.08, 0.32)
		var shade := rng.randf()
		var first := index
		for i in segments + 1:
			var t := float(i) / segments
			var c := root + dir * bend * t * t + Vector3.UP * height * t * (1.0 - 0.12 * bend * t)
			var w := half * pow(1.0 - t, 0.85) if i < segments else 0.0
			var n := (Vector3.UP * 0.6 + dir.cross(Vector3.UP) * 0.0 - dir * 0.4).normalized()
			for s in [-1.0, 1.0]:
				st.set_color(Color(shade, t, 0.0, 1.0))
				st.set_normal(n)
				st.set_uv(Vector2(0.5 + 0.5 * s, 1.0 - c.y))
				st.add_vertex(c + side * w * s)
				index += 1
		for i in segments:
			var a := first + i * 2
			for k in [a, a + 1, a + 2, a + 1, a + 3, a + 2]:
				st.add_index(k)
	return st.commit()


static func make_blade_mesh(segments := 4, half_width := 0.05) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array = []
	for i in segments + 1:
		var t := float(i) / segments
		var w := half_width * pow(1.0 - t, 0.85)
		rows.append([Vector3(-w, t, 0.0), Vector3(w, t, 0.0), t])
	for i in segments:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		for v in [[a[0], 0.0, a[2]], [a[1], 1.0, a[2]], [b[0], 0.0, b[2]], [a[1], 1.0, a[2]], [b[1], 1.0, b[2]], [b[0], 0.0, b[2]]]:
			st.set_normal(Vector3(0, 0, 1))
			st.set_uv(Vector2(v[1], 1.0 - v[2]))
			st.add_vertex(v[0])
	st.index()
	return st.commit()


func _camera() -> Camera3D:
	if Engine.is_editor_hint():
		var ei = Engine.get_singleton(&"EditorInterface")
		if ei != null:
			var vp = ei.get_editor_viewport_3d(0)
			if vp != null:
				return vp.get_camera_3d()
		return null
	return get_viewport().get_camera_3d() if get_viewport() != null else null


func _process(delta: float) -> void:
	if material == null or _hub == null:
		return
	if _compat and not Engine.is_editor_hint():
		_feed_interactors()
	if not _compat:
		_feed_contacts()
	_water_clock -= delta
	var check := Engine.is_editor_hint()
	if _water_clock <= 0.0:
		_water_clock = 0.5
		_update_water()
		check = true
	var cam := _camera()
	if cam == null:
		return
	if _lod_meshes.is_empty():
		_build_lods()
	var p := cam.global_position
	_update_ground_field(p)
	_update_placement(p, check)
	var center := Vector2i(floori(p.x / chunk_size), floori(p.z / chunk_size))
	if center == _center:
		return
	_center = center
	_update_chunks(p)


func _update_chunks(cam: Vector3) -> void:
	var vd := reach()
	var r := int(ceil(vd / chunk_size))
	var wanted := {}
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			var key := _center + Vector2i(x, y)
			var mid := (Vector2(key) + Vector2(0.5, 0.5)) * chunk_size
			var d := mid.distance_to(Vector2(cam.x, cam.z)) - chunk_size * 0.71
			if d < vd:
				wanted[key] = d
	for key in _chunks.keys():
		if not wanted.has(key):
			var node: MultiMeshInstance3D = _chunks[key]
			node.visible = false
			_pool.append(node)
			_chunks.erase(key)
	var h_range := Vector2(-200.0, 400.0)
	var data := _hub.get_data()
	if data != null and data.is_valid():
		h_range = data.height_range()
	for key in wanted.keys():
		var d: float = wanted[key]
		var near_lod := maxf(10.0, vd * float(Landscape.by_quality([0.1, 0.13, 0.16, 0.22])))
		var near_full := maxf(6.0, vd * float(Landscape.by_quality([0.05, 0.06, 0.08, 0.1])))
		var lod := 0 if d < near_full else (1 if d < near_lod else (2 if d < vd * 0.42 else 3))
		var node: MultiMeshInstance3D = _chunks.get(key)
		if node == null:
			node = _pool.pop_back() if not _pool.is_empty() else _new_chunk()
			_chunks[key] = node
		node.multimesh = _lod_meshes[lod]
		var near_shadows: float = shadow_distance * float(Landscape.by_quality([0.0, 0.0, 1.0, 1.5]))
		var shadows := cast_shadow or (near_shadows > 0.0 and d < near_shadows)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.global_transform = Transform3D(Basis.IDENTITY, Vector3(key.x * chunk_size, 0.0, key.y * chunk_size))
		var span: Vector2 = _chunk_heights(key, data, h_range)
		node.custom_aabb = AABB(Vector3(-2.0, span.x - 1.5, -2.0), Vector3(chunk_size + 4.0, span.y - span.x + 1.5 + _grass_top(), chunk_size + 4.0))
		node.visible = true


func _chunk_heights(key: Vector2i, data: LandscapeData, fallback: Vector2) -> Vector2:
	if _spans.has(key):
		return _spans[key]
	if data == null or not data.is_valid():
		return fallback
	var lo := INF
	var hi := -INF
	for y in 6:
		for x in 6:
			var h := data.height_at(Vector3((key.x + x / 5.0) * chunk_size, 0.0, (key.y + y / 5.0) * chunk_size))
			if not is_nan(h):
				lo = minf(lo, h)
				hi = maxf(hi, h)
	var span := fallback if lo > hi else Vector2(lo, hi)
	_spans[key] = span
	return span


func _grass_top() -> float:
	var hi = material.get_shader_parameter(&"height_max") if material != null else null
	return float(hi if hi != null else 1.0) * height_scale() * maxf(maxf(scale_min, scale_max), 1.0) * 1.6 + maxf(maxf(z_offset_min, z_offset_max), 0.0) + 1.5


func _new_chunk() -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.top_level = true
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(node, false, Node.INTERNAL_MODE_BACK)
	return node


func visible_instances() -> int:
	var n := 0
	for node in _chunks.values():
		if node.visible and node.multimesh != null:
			n += node.multimesh.instance_count
	return n


func apply_terrabrush_definition(source_definition: Resource) -> void:
	if source_definition == null:
		return
	var src: ShaderMaterial = source_definition.get("customShader")
	if style == Style.DREAMERS or src == null or src.shader == null or not src.shader.code.contains(TB_FOLIAGE_INCLUDE):
		_apply_dreamers(source_definition)
		return
	var shader := Shader.new()
	var call := RegEx.create_from_string("calculateFoliageVertex\\s*\\(\\s*INSTANCE_ID\\s*,")
	shader.code = call.sub(src.shader.code.replace(TB_FOLIAGE_INCLUDE, COMPAT_INCLUDE), "landscape_foliage_vertex(MODEL_MATRIX, INSTANCE_CUSTOM, CAMERA_POSITION_WORLD,", true)
	var mat := ShaderMaterial.new()
	mat.shader = shader
	for u in src.shader.get_shader_uniform_list():
		var v = src.get_shader_parameter(u.name)
		if v != null:
			mat.set_shader_parameter(u.name, v)
	var cell: float = maxf(float(source_definition.get("lodInitialCellWidth")), 0.1)
	var scale_v: Vector3 = source_definition.get("meshScale")
	var noise: Texture2D = source_definition.get("noiseTexture")
	if noise == null and ResourceLoader.exists(TB_DEFAULT_NOISE):
		noise = load(TB_DEFAULT_NOISE)
	mat.set_shader_parameter(&"InitialCellWidth", cell)
	mat.set_shader_parameter(&"FoliageAlbedo", source_definition.get("albedo"))
	mat.set_shader_parameter(&"UseGroundColor", source_definition.get("useGroundColor"))
	mat.set_shader_parameter(&"UseBrushScale", source_definition.get("useBrushScale"))
	mat.set_shader_parameter(&"ScaleNoiseTexture", source_definition.get("scaleNoiseTexture"))
	mat.set_shader_parameter(&"RandomPlacementRange", source_definition.get("randomPlacementRange"))
	mat.set_shader_parameter(&"MeshScale", scale_v)
	mat.set_shader_parameter(&"WindStrength", source_definition.get("windStrength"))
	mat.set_shader_parameter(&"NoiseTexture", noise)
	var indexes: Array = source_definition.get("applyOnTextureIndexes")
	mat.set_shader_parameter(&"ApplyOnTextureIndexes", PackedInt32Array(indexes))
	mat.set_shader_parameter(&"NumberOfTexturesToApplyOn", indexes.size())
	var mesh: Mesh = source_definition.get("mesh")
	if mesh != null:
		mat.set_shader_parameter(&"LandscapeBendHeight", maxf(mesh.get_aabb().end.y * scale_v.y, 0.1))
	_compat = true
	cast_shadow = bool(source_definition.get("castShadow"))
	density = 1.0 / (cell * cell)
	view_distance = maxf(float(source_definition.get("maximumRenderDistance")) * 2.4, 90.0)
	blade_mesh = mesh
	material = mat


func _apply_dreamers(source_definition: Resource) -> void:
	var mesh: Mesh = source_definition.get("mesh")
	var scale_v: Vector3 = source_definition.get("meshScale") if source_definition.get("meshScale") != null else Vector3.ONE
	var src: ShaderMaterial = source_definition.get("customShader") if source_definition.get("customShader") is ShaderMaterial else source_definition.get("meshMaterial")
	var mat := ShaderMaterial.new()
	mat.shader = GRASS_SHADER
	var h := 1.0
	if mesh != null:
		h = mesh.get_aabb().end.y * scale_v.y
	mat.set_shader_parameter(&"height_min", h * 0.8)
	mat.set_shader_parameter(&"height_max", h * 1.05)
	mat.set_shader_parameter(&"sparse_shrink", 0.0)
	mat.set_shader_parameter(&"use_brush_scale", bool(source_definition.get("useBrushScale")))
	mat.set_shader_parameter(&"weight_min", 0.0)
	mat.set_shader_parameter(&"weight_max", 0.01)
	if src != null:
		var pairs := {&"color_top": &"root_color", &"color_bottom": &"tip_color", &"gradient_power": &"gradient_power", &"wind_direction": &"wind_direction", &"wind_strength": &"wind_strength", &"wind_primary_scale": &"wind_scale", &"wind_primary_speed": &"wind_speed", &"wind_detail_scale": &"wind_detail_scale", &"wind_detail_speed": &"wind_detail_speed", &"wind_detail_blend": &"wind_detail_blend", &"interaction_color": &"trampled_color", &"interaction_color_strength": &"trail_strength", &"perspective_correction": &"perspective_correction", &"variation_tint": &"patch_color", &"variation_amount": &"patch_amount", &"variation_scale": &"patch_scale", &"variation_noise": &"variation_noise"}
		for from in pairs.keys():
			var v = src.get_shader_parameter(from)
			if v != null:
				mat.set_shader_parameter(pairs[from], v)
		var wind = src.get_shader_parameter(&"wind_noise")
		if wind is Texture2D:
			mat.set_shader_parameter(&"wind_noise", wind)
			mat.set_shader_parameter(&"wind_noise_detail", wind)
			mat.set_shader_parameter(&"use_wind_textures", true)
		if src.get_shader_parameter(&"variation_noise") is Texture2D:
			mat.set_shader_parameter(&"use_variation_texture", true)
		var bend = src.get_shader_parameter(&"interaction_bend_scale")
		if bend != null:
			mat.set_shader_parameter(&"bend_strength", minf(float(bend) * 0.7, 3.0))
	mat.set_shader_parameter(&"root_ao", 0.15)
	mat.set_shader_parameter(&"tip_highlight_amount", 0.06)
	mat.set_shader_parameter(&"translucency", 0.08)
	mat.set_shader_parameter(&"sky_response", 0.5)
	_compat = false
	cast_shadow = false
	blade_mesh = mesh
	if mesh != null:
		mat.set_shader_parameter(&"mesh_height", maxf(mesh.get_aabb().end.y, 0.01))
	var cell: float = maxf(float(source_definition.get("lodInitialCellWidth")), 0.1)
	density = 1.0 / (cell * cell)
	view_distance = maxf(float(source_definition.get("maximumRenderDistance")) * 2.4, 90.0)
	material = mat


func apply_flower_set(source_definition: Resource) -> void:
	if source_definition == null:
		return
	var mesh: Mesh = source_definition.get("mesh")
	var src: ShaderMaterial = source_definition.get("meshMaterial") if source_definition.get("meshMaterial") is ShaderMaterial else null
	var mat := ShaderMaterial.new()
	mat.shader = FLOWER_SET_SHADER
	var h := 1.0
	if mesh != null:
		h = maxf(mesh.get_aabb().end.y, 0.01)
		mat.set_shader_parameter(&"mesh_height", h)
	mat.set_shader_parameter(&"mesh_shape", true)
	mat.set_shader_parameter(&"height_min", h * 0.8)
	mat.set_shader_parameter(&"height_max", h * 1.2)
	mat.set_shader_parameter(&"weight_min", 0.0)
	mat.set_shader_parameter(&"weight_max", 0.01)
	mat.set_shader_parameter(&"sparse_shrink", 0.0)
	mat.set_shader_parameter(&"cluster_amount", 0.85)
	mat.set_shader_parameter(&"hole_fill", 0.0)
	mat.set_shader_parameter(&"root_blend", 0.0)
	mat.set_shader_parameter(&"edge_ground", 0.0)
	if src != null:
		for key in [&"_mask", &"_rgb", &"_gradient", &"gradient_strength", &"alpha_cutoff"]:
			var v = src.get_shader_parameter(key)
			if v != null:
				mat.set_shader_parameter(key, v)
		var spikes = src.get_shader_parameter(&"spike_small_color")
		mat.set_shader_parameter(&"flower_mode", 1 if spikes != null else 0)
		var pairs := {&"flower_color_r": &"spike_small_color", &"flower_color_g": &"spike_large_color", &"flower_color_b": &"flower_color"} if spikes != null else {&"flower_color_r": &"flower_color_r", &"flower_color_g": &"flower_color_g", &"flower_color_b": &"flower_color_b"}
		for target in pairs.keys():
			var c = src.get_shader_parameter(pairs[target])
			if c is Color:
				mat.set_shader_parameter(target, _soft_color(c))
		var center = src.get_shader_parameter(&"center_color")
		if center is Color:
			mat.set_shader_parameter(&"center_color", _soft_color(center))
			mat.set_shader_parameter(&"center_glow", clampf(maxf(center.r, maxf(center.g, center.b)) - 1.0, 0.0, 4.0))
	var g := _hub_grass_material()
	var target := 0.85
	var grass_node := _hub_grass_node()
	if grass_node != null and g != null:
		var lo = g.get_shader_parameter(&"height_min")
		var hi = g.get_shader_parameter(&"height_max")
		if lo != null and hi != null:
			target = (float(lo) + float(hi)) * 0.5 * grass_node.height_scale() * 1.2
	if g != null:
		for key in [&"root_color", &"tip_color", &"gradient_power", &"patch_color", &"patch_amount", &"patch_scale", &"use_variation_texture", &"variation_noise", &"wind_direction", &"wind_strength", &"wind_speed", &"wind_scale", &"use_wind_textures", &"wind_noise", &"wind_noise_detail", &"wind_detail_scale", &"wind_detail_speed", &"wind_detail_blend", &"bend_strength", &"trampled_color", &"trail_strength", &"shade_color", &"day_shadow_tint"]:
			var v = g.get_shader_parameter(key)
			if v != null:
				mat.set_shader_parameter(key, v)
	_compat = false
	cast_shadow = false
	keep_coverage = false
	density = 1.4
	size = Size.CUSTOM
	size_multiplier = clampf(target / h, 0.05, 4.0)
	blade_mesh = mesh
	material = mat


func apply_clover() -> void:
	var mesh := make_clover_mesh(10, 0.24, 11)
	var h := maxf(mesh.get_aabb().end.y, 0.01)
	var mat := ShaderMaterial.new()
	mat.shader = CLOVER_SHADER
	var params := {&"mesh_shape": true, &"mesh_height": h, &"height_min": h * 0.85, &"height_max": h * 1.15, &"weight_min": 0.0, &"weight_max": 0.01, &"sparse_shrink": 0.0, &"cluster_amount": 0.5, &"cluster_scale": 0.07, &"hole_fill": 0.5, &"max_fill": 2.2, &"width_follow": 0.0, &"root_blend": 0.2, &"edge_ground": 0.3, &"flutter": 0.06, &"lean": 0.1, &"root_ao": 0.25, &"tip_highlight_amount": 0.0, &"translucency": 0.15, &"depth_tone": 0.3}
	for key in params.keys():
		mat.set_shader_parameter(key, params[key])
	var dark := Color(0.385, 0.658, 0.286)
	var light := Color(0.493, 0.922, 0.605)
	var mark := Color(0.715, 0.953, 0.784)
	var g := _hub_grass_material()
	var tip := dark.lerp(light, 0.5)
	mat.set_shader_parameter(&"root_color", dark * 0.7)
	mat.set_shader_parameter(&"tip_color", Color(tip.r, tip.g, tip.b, 1.0))
	mat.set_shader_parameter(&"mark_color", mark)
	var target := 0.12
	var grass_node := _hub_grass_node()
	if grass_node != null and g != null:
		var lo = g.get_shader_parameter(&"height_min")
		var hi = g.get_shader_parameter(&"height_max")
		if lo != null and hi != null:
			target = (float(lo) + float(hi)) * 0.5 * grass_node.height_scale() * 0.32
	if g != null:
		for key in [&"patch_color", &"patch_amount", &"patch_scale", &"use_variation_texture", &"variation_noise", &"wind_direction", &"wind_speed", &"wind_scale", &"use_wind_textures", &"wind_noise", &"wind_noise_detail", &"wind_detail_scale", &"wind_detail_speed", &"wind_detail_blend", &"bend_strength", &"trampled_color", &"trail_strength", &"shade_color", &"day_shadow_tint"]:
			var v = g.get_shader_parameter(key)
			if v != null:
				mat.set_shader_parameter(key, v)
		var ws = g.get_shader_parameter(&"wind_strength")
		if ws != null:
			mat.set_shader_parameter(&"wind_strength", float(ws) * 0.4)
	_compat = false
	cast_shadow = false
	keep_coverage = false
	density = 1.5
	view_distance = 28.0
	size = Size.CUSTOM
	size_multiplier = clampf(target / h, 0.05, 4.0)
	blade_mesh = mesh
	material = mat


static func make_clover_mesh(count: int, radius: float, seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in count:
		var ang := rng.randf() * TAU
		var rad := sqrt(rng.randf()) * radius
		var foot := Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
		var height := rng.randf_range(0.035, 0.07)
		var top := foot + Vector3(rng.randf_range(-0.015, 0.015), height, rng.randf_range(-0.015, 0.015))
		var shade := rng.randf()
		var stem_n := Vector3(cos(ang), 0.4, sin(ang)).normalized()
		for k in 2:
			var a := rng.randf() * PI + k * PI * 0.5
			var w := Vector3(cos(a), 0.0, sin(a)) * 0.0025
			for v in [[foot - w, Vector2(2.0, 1.0)], [foot + w, Vector2(3.0, 1.0)], [top, Vector2(2.5, 0.0)]]:
				st.set_color(Color(shade, 1.0, 0.0, 1.0))
				st.set_normal(stem_n)
				st.set_uv(v[1])
				st.add_vertex(v[0])
		var leaves := 4 if rng.randf() < 0.025 else 3
		var turn := rng.randf() * TAU
		var size := rng.randf_range(0.04, 0.056)
		for l in leaves:
			var yaw := turn + l * TAU / leaves + rng.randf_range(-0.25, 0.25)
			var dir := Vector3(cos(yaw), 0.0, sin(yaw))
			var side := Vector3(-dir.z, 0.0, dir.x)
			var tilt := rng.randf_range(0.2, 0.55)
			var fwd := (dir * cos(tilt) + Vector3.UP * sin(tilt)).normalized()
			var up := side.cross(fwd).normalized()
			if up.y < 0.0:
				up = -up
			var length := size * rng.randf_range(0.9, 1.1)
			var width := length * 1.15
			var leaf_shade := fmod(shade + l * 0.37, 1.0)
			var corners := [[0.5, 0.0], [0.0, 0.38], [0.0, 1.0], [1.0, 1.0], [1.0, 0.38]]
			var pts := []
			for q in corners:
				var u: float = q[0]
				var t: float = q[1]
				var droop := -t * t * length * 0.18
				pts.append([top + side * (u - 0.5) * width + fwd * t * length + Vector3.UP * droop, Vector2(u, t), (up + side * (u - 0.5) * 1.2 + fwd * t * 0.3).normalized()])
			for tri in [[0, 1, 2], [0, 2, 3], [0, 3, 4]]:
				for i in tri:
					st.set_color(Color(leaf_shade, 1.0, 0.0, 1.0))
					st.set_normal(pts[i][2])
					st.set_uv(pts[i][1])
					st.add_vertex(pts[i][0])
	st.index()
	return st.commit()


func _soft_color(c: Color) -> Color:
	var m := maxf(c.r, maxf(c.g, c.b))
	return Color(c.r / m, c.g / m, c.b / m, 1.0) if m > 1.0 else Color(c.r, c.g, c.b, 1.0)


func _hub_grass_node() -> LandscapeGrass:
	var p := get_parent()
	if p == null:
		return null
	for node in p.get_children():
		if node != self and node is LandscapeGrass and node.flower_set == null and node.material != null and node.material.shader == GRASS_SHADER:
			return node
	return null


func _hub_grass_material() -> ShaderMaterial:
	var p := get_parent()
	if p == null:
		return null
	for node in p.get_children():
		if node != self and node is LandscapeGrass and node.flower_set == null and node.material != null and node.material.shader == GRASS_SHADER:
			return node.material
	return null


func _validate_property(property: Dictionary) -> void:
	if property.name == "material" and definition != null:
		property.usage &= ~PROPERTY_USAGE_STORAGE


func _feed_contacts() -> void:
	if _contacts.size() != 8:
		_contacts.resize(8)
	var count := 0
	if is_inside_tree():
		for node in get_tree().get_nodes_in_group(LandscapeInteraction.INTERACTOR_GROUP):
			if count >= 8:
				break
			if not node is Node3D or ("enabled" in node and not node.enabled) or not node.is_visible_in_tree():
				continue
			var p: Vector3 = node.global_position
			_contacts[count] = Vector4(p.x, p.y, p.z, node.radius if "radius" in node else 1.0)
			count += 1
	for i in range(count, 8):
		_contacts[i] = Vector4.ZERO
	material.set_shader_parameter(&"contact_count", count)
	material.set_shader_parameter(&"contact_casters", _contacts)


func _feed_interactors() -> void:
	var count := 0
	for node in get_tree().get_nodes_in_group(LandscapeInteraction.INTERACTOR_GROUP):
		if count >= 16:
			break
		if not node is Node3D or ("enabled" in node and not node.enabled):
			continue
		var p: Vector3 = node.global_position
		_interactors[count] = Vector4(p.x, p.z, node.radius if "radius" in node else 1.5, node.strength if "strength" in node else 1.0)
		count += 1
	for i in range(count, 16):
		_interactors[i] = Vector4.ZERO
	material.set_shader_parameter(&"grass_interactors", _interactors)
	material.set_shader_parameter(&"grass_interactor_count", count)


func _update_water() -> void:
	var boxes: Array[Vector4] = []
	var levels := PackedFloat32Array()
	for body in get_tree().get_nodes_in_group(LandscapeWaterBody.GROUP):
		if not body.is_inside_tree() or body.points.size() < 2:
			continue
		if body.kind == LandscapeWaterBody.Kind.LAKE:
			_add_water_box(boxes, levels, body.world_bounds(), body.to_global(body.points[0]).y)
		else:
			var pad: float = body.width * 0.5 + body.shore_width
			for i in range(1, body.points.size()):
				var a: Vector3 = body.to_global(body.points[i - 1])
				var b: Vector3 = body.to_global(body.points[i])
				var r := Rect2(Vector2(a.x, a.z), Vector2.ZERO).expand(Vector2(b.x, b.z)).grow(pad)
				_add_water_box(boxes, levels, r, maxf(a.y, b.y))
	var count := boxes.size()
	while boxes.size() < 16:
		boxes.append(Vector4.ZERO)
		levels.append(0.0)
	material.set_shader_parameter(&"water_count", count)
	material.set_shader_parameter(&"water_boxes", boxes)
	material.set_shader_parameter(&"water_levels", levels)


func _add_water_box(boxes: Array[Vector4], levels: PackedFloat32Array, r: Rect2, level: float) -> void:
	if boxes.size() >= 16:
		return
	boxes.append(Vector4(r.position.x, r.position.y, r.end.x, r.end.y))
	levels.append(level)


func _bind_ground() -> void:
	var data := _hub.get_data()
	var src: ShaderMaterial = data.ground_material() if data != null else null
	var on := match_ground and not _compat and src != null and src.shader != null
	material.set_shader_parameter(&"ground_enabled", on)
	if not on:
		_free_ground_field()
		return
	if _ground_passes.is_empty():
		for mode in 2:
			var vp := SubViewport.new()
			vp.size = Vector2i(ground_field_size(), ground_field_size())
			vp.use_hdr_2d = mode == 0
			vp.disable_3d = true
			vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			var rect := ColorRect.new()
			rect.size = Vector2(ground_field_size(), ground_field_size())
			var mat := ShaderMaterial.new()
			mat.shader = GROUND_FIELD_SHADER
			mat.set_shader_parameter(&"mode", mode)
			rect.material = mat
			vp.add_child(rect)
			add_child(vp, false, Node.INTERNAL_MODE_BACK)
			_ground_passes.append([vp, mat])
		RenderingServer.global_shader_parameter_set(&"landscape_ground", _ground_passes[0][0].get_texture())
		RenderingServer.global_shader_parameter_set(&"landscape_ground_normal", _ground_passes[1][0].get_texture())
		_ground_origin = Vector2(INF, INF)
	for pass_data in _ground_passes:
		_hub.bind_material(pass_data[1])
		_copy_ground(src, pass_data[1])
	var rough = src.get_shader_parameter(&"roughness_override")
	material.set_shader_parameter(&"ground_roughness", float(rough) if rough != null else 1.0)


func _free_ground_field() -> void:
	for pass_data in _ground_passes:
		if is_instance_valid(pass_data[0]):
			pass_data[0].queue_free()
	_ground_passes.clear()
	RenderingServer.global_shader_parameter_set(&"landscape_ground_rect", Vector4.ZERO)


func _update_ground_field(cam: Vector3) -> void:
	if _ground_passes.is_empty():
		return
	var extent := minf(reach() * 2.2, 320.0)
	var texel := extent / ground_field_size()
	var center := _ground_origin + Vector2.ONE * extent * 0.5
	if extent != _ground_extent or Vector2(cam.x, cam.z).distance_to(center) > extent * 0.15:
		_ground_extent = extent
		_ground_origin = ((Vector2(cam.x, cam.z) - Vector2.ONE * extent * 0.5) / texel).floor() * texel
	var r := Vector4(_ground_origin.x, _ground_origin.y, extent, 1.0)
	_ground_clock -= get_process_delta_time()
	var moved: bool = _ground_passes[0][1].get_shader_parameter(&"rect") != r
	if not moved and _ground_clock > 0.0:
		return
	_ground_clock = 0.5
	for pass_data in _ground_passes:
		pass_data[1].set_shader_parameter(&"rect", r)
		pass_data[0].render_target_update_mode = SubViewport.UPDATE_ONCE
	RenderingServer.global_shader_parameter_set(&"landscape_ground_rect", r)


func _placement_wanted() -> bool:
	return not _compat and material != null and not (source == Source.FOLIAGE_LAYER and bool(material.get_shader_parameter(&"use_brush_scale")))


func _update_placement(cam: Vector3, check: bool) -> void:
	if not _placement_wanted():
		if _placement != null:
			_free_placement()
		return
	var s := maxf(float(material.get_shader_parameter(&"spacing")), 0.01)
	var vd := float(material.get_shader_parameter(&"view_distance"))
	var margin := maxi(ceili(maxf(8.0, vd * 0.1) / s), 4)
	var half := ceili(vd / s) + margin + 3
	if _placement == null or _placement.size.x != half * 2:
		_make_placement(half * 2)
	var c := Vector2i(roundi(cam.x / s), roundi(cam.z / s))
	if absi(c.x - _placement_center.x) > margin or absi(c.y - _placement_center.y) > margin:
		_placement_center = c
		_placement_dirty = true
	if check or _placement_dirty:
		_placement_dirty = _placement_sync() or _placement_dirty
	if not _placement_dirty:
		return
	_placement_dirty = false
	var r := Vector4(_placement_center.x - half, _placement_center.y - half, half * 2, 1.0)
	_placement_mat.set_shader_parameter(&"placement_rect", r)
	_placement.render_target_update_mode = SubViewport.UPDATE_ONCE
	material.set_shader_parameter(&"placement_map", _placement.get_texture())
	material.set_shader_parameter(&"placement_rect", r)


func _make_placement(size: int) -> void:
	if _placement == null:
		_placement = SubViewport.new()
		_placement.use_hdr_2d = true
		_placement.transparent_bg = true
		_placement.disable_3d = true
		_placement.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_placement_mat = ShaderMaterial.new()
		_placement_mat.shader = PLACEMENT_SHADER
		var points := MeshInstance2D.new()
		points.material = _placement_mat
		_placement.add_child(points)
		add_child(_placement, false, Node.INTERNAL_MODE_BACK)
	_placement.size = Vector2i(size, size)
	var cells: MeshInstance2D = _placement.get_child(0)
	cells.mesh = _points_mesh(size)
	RenderingServer.canvas_item_set_custom_rect(cells.get_canvas_item(), true, Rect2(0, 0, size, size))
	_placement_center = Vector2i(1 << 30, 1 << 30)
	_placement_dirty = true


static func _points_mesh(size: int) -> ArrayMesh:
	var verts := PackedVector2Array()
	verts.resize(size * size)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arrays, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	mesh.custom_aabb = AABB(Vector3.ZERO, Vector3(size, size, 1.0))
	return mesh


func _placement_sync() -> bool:
	var changed := false
	for param in PLACEMENT_PARAMS:
		var v = material.get_shader_parameter(param)
		if v != _placement_mat.get_shader_parameter(param):
			_placement_mat.set_shader_parameter(param, v)
			changed = true
	return changed


func _free_placement() -> void:
	if is_instance_valid(_placement):
		_placement.queue_free()
	_placement = null
	_placement_mat = null
	_placement_center = Vector2i(1 << 30, 1 << 30)
	if material != null:
		for param in PLACEMENT_RUNTIME:
			material.set_shader_parameter(param, null)


func _copy_ground(src: ShaderMaterial, target: ShaderMaterial) -> void:
	target.set_shader_parameter(&"ground_enabled", true)
	target.set_shader_parameter(&"ground_textures", src.get_shader_parameter(&"Textures"))
	var details = src.get_shader_parameter(&"TexturesDetail")
	var list := PackedInt32Array()
	list.resize(16)
	if details != null:
		for i in mini(details.size(), 16):
			list[i] = int(details[i])
	target.set_shader_parameter(&"ground_texture_detail", list)
	var names := {}
	for u in src.shader.get_shader_uniform_list():
		names[StringName(u.name)] = true
	target.set_shader_parameter(&"ground_painterly", names.has(&"toon_steps"))
	var rough = src.get_shader_parameter(&"roughness_override") if names.has(&"roughness_override") else null
	target.set_shader_parameter(&"ground_roughness", float(rough) if rough != null else 1.0)
	for param in GROUND_PARAMS:
		if not names.has(param):
			if param == &"grass_blend_enabled" or param == &"pastel_enabled":
				target.set_shader_parameter(StringName("ground_" + param), false)
			continue
		var v = src.get_shader_parameter(param)
		if v == null:
			v = RenderingServer.shader_get_parameter_default(src.shader.get_rid(), param)
		target.set_shader_parameter(StringName("ground_" + param), v)
