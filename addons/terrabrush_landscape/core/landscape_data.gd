# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_data.gd
@tool
class_name LandscapeData
extends RefCounted

enum Channel { HEIGHT, SPLAT, FOLIAGE, WATER, MASK }

const ARRAY_PARAMS: Array[StringName] = [&"HeightmapTextures", &"Splatmaps", &"WaterTextures", &"FoliageTextures"]
const RUNTIME_PARAMS: Array[StringName] = [&"HeightmapTextures", &"Splatmaps", &"WaterTextures", &"FoliageTextures", &"LandscapeFoliage", &"LandscapeMasks", &"ZonesMap"]

var terrain: Node3D
var masks: Array = []
var zones_size := 0
var resolution := 1
var height_size := 0
var zone_list: Array = []
var zone_index := {}
var texture_count := 0
var splatmap_count := 0
var foliage_count := 0
var touch_callback: Callable

var _arrays := {}
var _foliage_arrays: Array = []
var _own_foliage := {}
var _zones_map: Texture2D
var _ground_material: ShaderMaterial
var _mask_array: Texture2DArray
var _bindings := {}
var _gpu_dirty := {}
var _collision_dirty := {}
var _file_dirty := {}
var _hole_cache := {}


func _init(terrain_node: Node3D = null, mask_layers: Array = []) -> void:
	terrain = terrain_node
	masks = mask_layers
	if terrain != null:
		refresh()


func is_valid() -> bool:
	return is_instance_valid(terrain) and terrain.terrainZones != null and zone_list.size() > 0


func refresh() -> void:
	if not is_instance_valid(terrain):
		return
	zones_size = terrain.zonesSize
	resolution = maxi(terrain.resolution, 1)
	height_size = int(ceil(float(zones_size) / float(resolution)))
	zone_list.clear()
	zone_index.clear()
	var zones_resource = terrain.terrainZones
	if zones_resource != null:
		for zone in zones_resource.zones:
			if zone == null:
				break
			zone_index[zone.zonePosition] = zone_list.size()
			zone_list.append(zone)
	var sets = terrain.textureSets
	texture_count = sets.textureSets.size() if sets != null else 0
	splatmap_count = int(ceil(texture_count / 4.0))
	foliage_count = terrain.foliages.size()
	_hole_cache.clear()
	_own_foliage.clear()
	_build_bindings()
	discover_gpu()
	rebuild_mask_array()


func get_zone(zone_position: Vector2i):
	var i = zone_index.get(zone_position, -1)
	return zone_list[i] if i >= 0 else null


func grid_size(channel: int) -> int:
	return height_size if channel == Channel.HEIGHT or channel == Channel.WATER else zones_size


func components(channel: int) -> int:
	match channel:
		Channel.HEIGHT:
			return 2
		Channel.MASK:
			return 1
	return 4


func cell_size(size: int) -> float:
	return float(zones_size - 1) / float(maxi(size - 1, 1))


func world_to_grid(world: Vector3, size: int) -> Vector2:
	var local := terrain.to_local(world)
	return local_to_grid(Vector2(local.x, local.z), size)


func local_to_grid(local: Vector2, size: int) -> Vector2:
	var half := (zones_size - 1) * 0.5
	var k := float(size - 1) / float(zones_size - 1)
	return Vector2((local.x + half) * k, (local.y + half) * k)


func grid_to_local(grid: Vector2, size: int) -> Vector2:
	var half := (zones_size - 1) * 0.5
	var c := cell_size(size)
	return Vector2(grid.x * c - half, grid.y * c - half)


func grid_to_world(grid: Vector2, size: int, height := 0.0) -> Vector3:
	var l := grid_to_local(grid, size)
	return terrain.to_global(Vector3(l.x, height, l.y))


func zone_rect(zone_position: Vector2i, size: int) -> Rect2i:
	return Rect2i(zone_position * (size - 1), Vector2i(size, size))


func grid_bounds(size: int) -> Rect2i:
	if zone_list.is_empty():
		return Rect2i()
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := Vector2i(-(1 << 20), -(1 << 20))
	for zone in zone_list:
		lo = lo.min(zone.zonePosition)
		hi = hi.max(zone.zonePosition)
	return Rect2i(lo * (size - 1), (hi - lo + Vector2i.ONE) * (size - 1) + Vector2i.ONE)


func local_bounds() -> Rect2:
	var r := grid_bounds(zones_size)
	var a := grid_to_local(Vector2(r.position), zones_size)
	var b := grid_to_local(Vector2(r.end - Vector2i.ONE), zones_size)
	return Rect2(a, b - a)


func image_for(zone, channel: int, index := 0) -> Image:
	match channel:
		Channel.HEIGHT:
			return zone.heightMapImage
		Channel.SPLAT:
			var splats = zone.splatmapsImage
			return splats[index] if index < splats.size() else null
		Channel.FOLIAGE:
			var foliages = zone.foliagesImage
			return foliages[index] if index < foliages.size() else null
		Channel.WATER:
			return zone.waterImage
		Channel.MASK:
			if index < masks.size() and masks[index] != null:
				return masks[index].ensure_image(zone.zonePosition, zones_size, terrain.dataPath)
	return null


func coverage(channel: int, rect: Rect2i) -> PackedByteArray:
	var n := grid_size(channel)
	var out := PackedByteArray()
	out.resize(rect.size.x * rect.size.y)
	for zone in zone_list:
		var ir := rect.intersection(zone_rect(zone.zonePosition, n))
		if ir.size.x <= 0 or ir.size.y <= 0:
			continue
		for y in ir.size.y:
			var row := (ir.position.y - rect.position.y + y) * rect.size.x + ir.position.x - rect.position.x
			for x in ir.size.x:
				out[row + x] = 1
	return out


func read(channel: int, index: int, rect: Rect2i) -> PackedFloat32Array:
	var n := grid_size(channel)
	var comps := components(channel)
	var out := PackedFloat32Array()
	out.resize(rect.size.x * rect.size.y * comps)
	if channel == Channel.WATER:
		for i in rect.size.x * rect.size.y:
			out[i * 4 + 1] = 0.5
			out[i * 4 + 2] = 0.5
			out[i * 4 + 3] = 1.0
	for zone in zone_list:
		var image := image_for(zone, channel, index)
		if image == null:
			continue
		var zr := zone_rect(zone.zonePosition, n)
		var ir := rect.intersection(zr)
		if ir.size.x <= 0 or ir.size.y <= 0:
			continue
		var src := _floats(image.get_region(Rect2i(ir.position - zr.position, ir.size)), channel)
		var w := ir.size.x * comps
		for y in ir.size.y:
			var s := y * w
			var d := ((ir.position.y - rect.position.y + y) * rect.size.x + ir.position.x - rect.position.x) * comps
			for i in w:
				out[d + i] = src[s + i]
	return out


func write(channel: int, index: int, rect: Rect2i, data: PackedFloat32Array) -> void:
	var n := grid_size(channel)
	var comps := components(channel)
	for zone in zone_list:
		var image := image_for(zone, channel, index)
		if image == null:
			continue
		var zr := zone_rect(zone.zonePosition, n)
		var ir := rect.intersection(zr)
		if ir.size.x <= 0 or ir.size.y <= 0:
			continue
		var w := ir.size.x * comps
		var sub := PackedFloat32Array()
		sub.resize(w * ir.size.y)
		for y in ir.size.y:
			var s := ((ir.position.y - rect.position.y + y) * rect.size.x + ir.position.x - rect.position.x) * comps
			var d := y * w
			for i in w:
				sub[d + i] = data[s + i]
		var patch := Image.create_from_data(ir.size.x, ir.size.y, false, _float_format(channel), sub.to_byte_array())
		if patch.get_format() != image.get_format():
			patch.convert(image.get_format())
		var at := ir.position - zr.position
		if touch_callback.is_valid():
			touch_callback.call(image, Rect2i(at, ir.size))
		image.blit_rect(patch, Rect2i(Vector2i.ZERO, ir.size), at)
		mark_dirty(image, zone.zonePosition, channel)


func mark_dirty(image: Image, zone_position: Vector2i, channel: int) -> void:
	_gpu_dirty[image] = true
	_file_dirty[image] = true
	if channel == Channel.HEIGHT or channel == Channel.WATER:
		_collision_dirty[zone_position] = true
		if channel == Channel.HEIGHT:
			_hole_cache.erase(zone_position)


func mark_image_dirty(image: Image) -> void:
	for zone in zone_list:
		if zone.heightMapImage == image:
			mark_dirty(image, zone.zonePosition, Channel.HEIGHT)
			return
		if zone.waterImage == image:
			mark_dirty(image, zone.zonePosition, Channel.WATER)
			return
	_gpu_dirty[image] = true
	_file_dirty[image] = true


func has_pending_files() -> bool:
	return not _file_dirty.is_empty()


func _floats(image: Image, channel: int) -> PackedFloat32Array:
	var target := _float_format(channel)
	if image.get_format() != target:
		image.convert(target)
	return image.get_data().to_float32_array()


func _float_format(channel: int) -> int:
	match channel:
		Channel.HEIGHT:
			return Image.FORMAT_RGF
		Channel.MASK:
			return Image.FORMAT_RF
	return Image.FORMAT_RGBAF


func _build_bindings() -> void:
	_bindings.clear()
	var splat_layer := 0
	var water_layer := 0
	for zi in zone_list.size():
		var zone = zone_list[zi]
		if zone.heightMapImage != null:
			_bindings[zone.heightMapImage] = [&"HeightmapTextures", zi, -1]
		for s in zone.splatmapsImage.size():
			_bindings[zone.splatmapsImage[s]] = [&"Splatmaps", splat_layer, -1]
			splat_layer += 1
		if zone.waterImage != null:
			_bindings[zone.waterImage] = [&"WaterTextures", water_layer, -1]
			water_layer += 1
		for f in zone.foliagesImage.size():
			_bindings[zone.foliagesImage[f]] = [&"FoliageTextures", zi, f]


func discover_gpu() -> void:
	_arrays.clear()
	_foliage_arrays.clear()
	_zones_map = null
	_ground_material = null
	if not is_instance_valid(terrain):
		return
	var materials: Array = []
	_collect_materials(terrain, materials)
	for material in materials:
		for param in ARRAY_PARAMS:
			var value = material.get_shader_parameter(param)
			if value is Texture2DArray and not value is PlaceholderTexture2DArray:
				if not _arrays.has(param):
					_arrays[param] = []
				if not _arrays[param].has(value):
					_arrays[param].append(value)
		if _zones_map == null and material.get_shader_parameter(&"ZonesMap") is Texture2D:
			_zones_map = material.get_shader_parameter(&"ZonesMap")
		if _ground_material == null and material.get_shader_parameter(&"Textures") is Texture2DArray:
			_ground_material = material
	var defined: Array = []
	for i in terrain.foliages.size():
		var foliage = terrain.foliages[i]
		if foliage != null and foliage.definition != null:
			defined.append(i)
	_foliage_arrays.resize(terrain.foliages.size())
	var nodes: Array = []
	for node in terrain.find_children("*", "Foliage", true, false):
		if _alive(node):
			nodes.append(node)
	for j in mini(nodes.size(), defined.size()):
		var found: Array = []
		var foliage_materials: Array = []
		_collect_materials(nodes[j], foliage_materials)
		for material in foliage_materials:
			var value = material.get_shader_parameter(&"FoliageTextures")
			if value is Texture2DArray and not value is PlaceholderTexture2DArray and not found.has(value):
				found.append(value)
		_foliage_arrays[defined[j]] = found


func foliage_array(index: int) -> Texture2DArray:
	if index < _foliage_arrays.size() and _foliage_arrays[index] != null and not _foliage_arrays[index].is_empty():
		return _foliage_arrays[index][0]
	if _own_foliage.has(index):
		return _own_foliage[index]
	var images: Array[Image] = []
	for zone in zone_list:
		var list = zone.foliagesImage
		if index >= list.size() or list[index] == null:
			return null
		images.append(list[index])
	if images.is_empty():
		return null
	var arr := Texture2DArray.new()
	arr.create_from_images(images)
	_own_foliage[index] = arr
	return arr


func has_live_gpu() -> bool:
	return _arrays.has(&"HeightmapTextures")


func zones_map() -> Texture2D:
	return _zones_map


func mask_array() -> Texture2DArray:
	return _mask_array


func _alive(node: Node) -> bool:
	while node != null and node != terrain:
		if node.is_queued_for_deletion():
			return false
		node = node.get_parent()
	return true


func _collect_materials(node: Node, out: Array) -> void:
	if node.is_queued_for_deletion():
		return
	if node is GeometryInstance3D:
		_add_material(node.material_override, out)
		_add_material(node.material_overlay, out)
	if node is MeshInstance3D and node.mesh != null:
		for s in node.mesh.get_surface_count():
			_add_material(node.mesh.surface_get_material(s), out)
			_add_material(node.get_surface_override_material(s), out)
	if node is GPUParticles3D:
		_add_material(node.process_material, out)
		for p in node.draw_passes:
			var mesh: Mesh = node.get_draw_pass_mesh(p)
			if mesh != null:
				for s in mesh.get_surface_count():
					_add_material(mesh.surface_get_material(s), out)
	if node is MultiMeshInstance3D and node.multimesh != null and node.multimesh.mesh != null:
		for s in node.multimesh.mesh.get_surface_count():
			_add_material(node.multimesh.mesh.surface_get_material(s), out)
	for child in node.get_children(true):
		_collect_materials(child, out)


func _add_material(material: Material, out: Array) -> void:
	while material != null:
		if material is ShaderMaterial and not out.has(material):
			out.append(material)
		material = material.next_pass


func flush_gpu() -> void:
	if _gpu_dirty.is_empty():
		return
	var mask_dirty := false
	for image in _gpu_dirty.keys():
		var binding = _bindings.get(image)
		if binding == null:
			mask_dirty = true
			continue
		var targets: Array = []
		if binding[2] >= 0:
			if binding[2] < _foliage_arrays.size() and _foliage_arrays[binding[2]] != null:
				targets = _foliage_arrays[binding[2]].duplicate()
			if _own_foliage.has(binding[2]):
				targets.append(_own_foliage[binding[2]])
		else:
			targets = _arrays.get(binding[0], [])
		for array in targets:
			if binding[1] < array.get_layers() and array.get_width() == image.get_width() and array.get_format() == image.get_format():
				array.update_layer(image, binding[1])
	if mask_dirty:
		_update_mask_layers()
	_gpu_dirty.clear()


func rebuild_mask_array() -> void:
	var images: Array[Image] = []
	for zone in zone_list:
		for m in masks.size():
			var image := image_for(zone, Channel.MASK, m)
			if image != null:
				images.append(image)
	if images.is_empty():
		_mask_array = null
		return
	if _mask_array == null:
		_mask_array = Texture2DArray.new()
	_mask_array.create_from_images(images)


func _update_mask_layers() -> void:
	if _mask_array == null or _mask_array.get_layers() != zone_list.size() * masks.size():
		rebuild_mask_array()
		return
	for zi in zone_list.size():
		for m in masks.size():
			var image := image_for(zone_list[zi], Channel.MASK, m)
			if image != null and _gpu_dirty.has(image):
				_mask_array.update_layer(image, zi * masks.size() + m)


func update_collision() -> void:
	if _collision_dirty.is_empty() or not is_instance_valid(terrain):
		_collision_dirty.clear()
		return
	var collider = terrain.getTerrainCollider()
	if collider == null:
		_collision_dirty.clear()
		return
	var water_factor := 0.0
	if terrain.waterDefinition != null:
		water_factor = terrain.waterDefinition.waterFactor
	for zone_position in _collision_dirty.keys():
		var zone = get_zone(zone_position)
		if zone == null:
			continue
		var shape := _collision_shape(collider, zone_position)
		if shape == null:
			continue
		var data := _collision_heights(zone, water_factor)
		if data.size() == shape.map_width * shape.map_depth:
			shape.map_data = data
	_collision_dirty.clear()


func _collision_shape(collider: Node, zone_position: Vector2i) -> HeightMapShape3D:
	var expected := Vector2(zone_position) * (zones_size - 1)
	for child in collider.get_children():
		if child is CollisionShape3D and child.shape is HeightMapShape3D:
			if Vector2(child.position.x, child.position.z).distance_to(expected) < 0.5:
				return child.shape
	return null


func _collision_heights(zone, water_factor: float) -> PackedFloat32Array:
	var heights: Image = zone.heightMapImage.duplicate()
	heights.convert(Image.FORMAT_RF)
	var data := heights.get_data().to_float32_array()
	if zone.waterImage != null and water_factor != 0.0 and zone.waterImage.get_width() == heights.get_width():
		var water: Image = zone.waterImage.duplicate()
		water.convert(Image.FORMAT_RF)
		var w := water.get_data().to_float32_array()
		for i in data.size():
			data[i] -= w[i] * water_factor
	if zone_has_holes(zone):
		var rg: PackedFloat32Array = zone.heightMapImage.get_data().to_float32_array()
		for i in data.size():
			if rg[i * 2 + 1] > 0.0:
				data[i] = NAN
	return data


func zone_has_holes(zone) -> bool:
	if _hole_cache.has(zone.zonePosition):
		return _hole_cache[zone.zonePosition]
	var rg: PackedFloat32Array = zone.heightMapImage.get_data().to_float32_array()
	var found := false
	var i := 1
	while i < rg.size():
		if rg[i] > 0.0:
			found = true
			break
		i += 2
	_hole_cache[zone.zonePosition] = found
	return found


func save_files() -> int:
	var saved := 0
	for image in _file_dirty.keys():
		if image != null and image.resource_path != "" and not image.resource_path.contains("::"):
			if ResourceSaver.save(image, image.resource_path) == OK:
				saved += 1
	_file_dirty.clear()
	return saved


func height_pixel(gx: int, gy: int) -> float:
	var n := height_size
	var zx := floori(float(gx) / (n - 1))
	var zy := floori(float(gy) / (n - 1))
	for attempt in 4:
		var zp := Vector2i(zx - (attempt & 1), zy - (attempt >> 1))
		var zone = get_zone(zp)
		if zone == null:
			continue
		var px := gx - zp.x * (n - 1)
		var py := gy - zp.y * (n - 1)
		if px >= 0 and py >= 0 and px < n and py < n:
			return zone.heightMapImage.get_pixel(px, py).r
	return NAN


func height_local(lx: float, lz: float) -> float:
	var g := local_to_grid(Vector2(lx, lz), height_size)
	var x0 := floori(g.x)
	var y0 := floori(g.y)
	var fx := g.x - x0
	var fy := g.y - y0
	var a := height_pixel(x0, y0)
	var b := height_pixel(x0 + 1, y0)
	var c := height_pixel(x0, y0 + 1)
	var d := height_pixel(x0 + 1, y0 + 1)
	if is_nan(a):
		return NAN
	if is_nan(b):
		b = a
	if is_nan(c):
		c = a
	if is_nan(d):
		d = lerpf(b, c, 0.5)
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)


func hole_at(world: Vector3) -> bool:
	var local := terrain.to_local(world)
	var g := local_to_grid(Vector2(local.x, local.z), height_size)
	var gx := roundi(g.x)
	var gy := roundi(g.y)
	var n := height_size
	var zone = get_zone(Vector2i(floori(float(gx) / (n - 1)), floori(float(gy) / (n - 1))))
	if zone == null:
		return true
	var px := clampi(gx - zone.zonePosition.x * (n - 1), 0, n - 1)
	var py := clampi(gy - zone.zonePosition.y * (n - 1), 0, n - 1)
	return zone.heightMapImage.get_pixel(px, py).g > 0.0


func height_at(world: Vector3) -> float:
	var local := terrain.to_local(world)
	var h := height_local(local.x, local.z)
	return h if is_nan(h) else terrain.to_global(Vector3(local.x, h, local.z)).y


func height_range() -> Vector2:
	var lo := INF
	var hi := -INF
	var collider = terrain.getTerrainCollider() if is_instance_valid(terrain) else null
	if collider != null:
		for child in collider.get_children():
			if child is CollisionShape3D and child.shape is HeightMapShape3D:
				lo = minf(lo, child.shape.get_min_height())
				hi = maxf(hi, child.shape.get_max_height())
	if lo > hi:
		return Vector2(-2000.0, 2000.0)
	return Vector2(lo - 64.0, hi + 64.0)


func raycast(from: Vector3, direction: Vector3, max_distance := 6000.0) -> Variant:
	if not is_valid():
		return null
	var inv := terrain.global_transform.affine_inverse()
	var o := inv * from
	var d := (inv.basis * direction).normalized()
	var bounds := local_bounds()
	var h_range := height_range()
	var box := AABB(Vector3(bounds.position.x, h_range.x, bounds.position.y), Vector3(bounds.size.x, h_range.y - h_range.x, bounds.size.y))
	var span := _ray_box(o, d, box)
	if span.x > span.y:
		return null
	var t := maxf(span.x, 0.0)
	var t_end := minf(span.y, max_distance)
	var step_min := cell_size(height_size) * 0.25
	var prev_t := t
	var prev_above := true
	for i in 1024:
		var p := o + d * t
		var h := height_local(p.x, p.z)
		var above := is_nan(h) or p.y > h
		if not above and prev_above and i > 0:
			var lo := prev_t
			var hi := t
			for j in 12:
				var mid := (lo + hi) * 0.5
				var q := o + d * mid
				var hm := height_local(q.x, q.z)
				if is_nan(hm) or q.y > hm:
					lo = mid
				else:
					hi = mid
			var hit := o + d * hi
			return terrain.global_transform * Vector3(hit.x, height_local(hit.x, hit.z), hit.z)
		prev_t = t
		prev_above = above
		var gap := (p.y - h) if not is_nan(h) else cell_size(height_size) * 4.0
		t += clampf(absf(gap) * 0.5, step_min, 24.0)
		if t > t_end:
			break
	return null


func _ray_box(o: Vector3, d: Vector3, box: AABB) -> Vector2:
	var t0 := -INF
	var t1 := INF
	for axis in 3:
		var lo := box.position[axis]
		var hi := box.end[axis]
		if absf(d[axis]) < 1e-8:
			if o[axis] < lo or o[axis] > hi:
				return Vector2(1.0, 0.0)
		else:
			var a := (lo - o[axis]) / d[axis]
			var b := (hi - o[axis]) / d[axis]
			t0 = maxf(t0, minf(a, b))
			t1 = minf(t1, maxf(a, b))
	return Vector2(t0, t1)


func ground_material() -> ShaderMaterial:
	return _ground_material


static func strip_runtime(material: ShaderMaterial) -> Dictionary:
	var kept := {}
	if material == null:
		return kept
	for param in RUNTIME_PARAMS:
		var value = material.get_shader_parameter(param)
		if value != null:
			kept[param] = value
			material.set_shader_parameter(param, null)
	return kept


static func restore_runtime(material: ShaderMaterial, kept: Dictionary) -> void:
	if material == null:
		return
	for param in kept:
		if material.get_shader_parameter(param) == null:
			material.set_shader_parameter(param, kept[param])


func bind_material(material: ShaderMaterial) -> void:
	if material == null or not is_valid():
		return
	var heights = _arrays.get(&"HeightmapTextures", [])
	if not heights.is_empty():
		material.set_shader_parameter(&"HeightmapTextures", heights[0])
	var splats = _arrays.get(&"Splatmaps", [])
	if not splats.is_empty():
		material.set_shader_parameter(&"Splatmaps", splats[0])
	var water = _arrays.get(&"WaterTextures", [])
	var has_water: bool = not water.is_empty() and water[0].get_layers() > 0 and terrain.waterDefinition != null
	if has_water:
		material.set_shader_parameter(&"WaterTextures", water[0])
	material.set_shader_parameter(&"LandscapeHasWater", has_water)
	if _zones_map != null:
		material.set_shader_parameter(&"ZonesMap", _zones_map)
	material.set_shader_parameter(&"ZonesSize", float(zones_size))
	material.set_shader_parameter(&"Resolution", float(resolution))
	material.set_shader_parameter(&"NumberOfZones", float(zone_list.size()))
	material.set_shader_parameter(&"LandscapeOrigin", terrain.global_position if terrain.is_inside_tree() else terrain.position)
	material.set_shader_parameter(&"LandscapeTextureCount", texture_count)
	material.set_shader_parameter(&"LandscapeMaskCount", masks.size())
	if _mask_array != null:
		material.set_shader_parameter(&"LandscapeMasks", _mask_array)
