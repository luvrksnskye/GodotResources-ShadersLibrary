# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_manage.gd
@tool
class_name LandscapeManage
extends RefCounted

const TOON_SHADER := "res://addons/terrabrush_landscape/shaders/landscape_terrain_toon.gdshader"
const SKIP_COPY: Array[String] = ["zonesSize", "resolution", "script", "owner", "unique_name_in_owner"]


static func image_size(zones_size: int, resolution: int) -> int:
	return int(ceil(float(zones_size) / float(maxi(resolution, 1))))


static func make_heightmap(terrain: Node3D, zone_position: Vector2i, fill: float) -> Image:
	var size := image_size(terrain.zonesSize, terrain.resolution)
	var image := Image.create_empty(size, size, false, Image.FORMAT_RGF)
	image.fill(Color(fill, 0.0, 0.0, 0.0))
	return _store(image, terrain.dataPath, "Heightmap_%d_%d.res" % [zone_position.x, zone_position.y])


static func _store(image: Image, data_path: String, file: String) -> Image:
	if data_path == "":
		return image
	DirAccess.make_dir_recursive_absolute(data_path)
	var path := data_path.path_join(file)
	ResourceSaver.save(image, path)
	var loaded: Image = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)
	return loaded if loaded != null else image


static func neighbour_height(data: LandscapeData, zone_position: Vector2i) -> float:
	var total := 0.0
	var count := 0
	var n := data.height_size
	for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var zone = data.get_zone(zone_position + o)
		if zone == null:
			continue
		var image: Image = zone.heightMapImage
		for i in n:
			var p := Vector2i(i, n - 1)
			if o.x == 1:
				p = Vector2i(0, i)
			elif o.x == -1:
				p = Vector2i(n - 1, i)
			elif o.y == 1:
				p = Vector2i(i, 0)
			total += image.get_pixelv(p).r
			count += 1
	return total / count if count > 0 else 0.0


static func create_zone(data: LandscapeData, zone_position: Vector2i) -> Resource:
	var zone: Resource = ClassDB.instantiate("ZoneResource")
	zone.zonePosition = zone_position
	zone.heightMapImage = make_heightmap(data.terrain, zone_position, neighbour_height(data, zone_position))
	return zone


static func zones_with(zones: Array, zone: Resource) -> Array:
	var list := zones.duplicate()
	list.append(zone)
	return list


static func zones_without(zones: Array, zone_position: Vector2i) -> Array:
	var list: Array = []
	for z in zones:
		if z != null and z.zonePosition != zone_position:
			list.append(z)
	return list


static func set_zones(terrain: Node3D, zones: Array) -> void:
	if terrain.terrainZones == null:
		terrain.terrainZones = ClassDB.instantiate("ZonesResource")
	terrain.terrainZones.zones = zones
	terrain.onUpdateTerrainSettings()


static func new_landscape(settings: Dictionary) -> Node3D:
	var terrain: Node3D = ClassDB.instantiate("TerraBrush")
	terrain.name = settings.get("name", "Terrain")
	terrain.zonesSize = int(settings.zones_size)
	if int(settings.get("resolution", 1)) > 1:
		terrain.resolution = int(settings.resolution)
	terrain.dataPath = settings.data_path
	DirAccess.make_dir_recursive_absolute(settings.data_path)
	var zones: Array = []
	var count: Vector2i = settings.zones
	var start := -Vector2i((count.x - 1) / 2, (count.y - 1) / 2)
	for y in count.y:
		for x in count.x:
			var zone: Resource = ClassDB.instantiate("ZoneResource")
			var zp := start + Vector2i(x, y)
			zone.zonePosition = zp
			zone.heightMapImage = make_heightmap(terrain, zp, float(settings.get("base_height", 0.0)))
			zones.append(zone)
	var zones_resource: Resource = ClassDB.instantiate("ZonesResource")
	zones_resource.zones = zones
	terrain.terrainZones = zones_resource
	if settings.get("toon_material", true) and ResourceLoader.exists(TOON_SHADER):
		var material := ShaderMaterial.new()
		material.shader = load(TOON_SHADER)
		terrain.customShader = material
	if settings.get("texture_sets") != null:
		terrain.textureSets = settings.texture_sets
	var hub := Landscape.new()
	hub.name = "Landscape"
	terrain.add_child(hub)
	return terrain


static func capture_images(terrain: Node3D) -> Array:
	var out: Array = []
	if terrain.terrainZones == null:
		return out
	for zone in terrain.terrainZones.zones:
		if zone == null:
			continue
		for entry in _zone_images(zone):
			out.append([entry[0], entry[0].duplicate(), entry[1]])
	return out


static func _zone_images(zone) -> Array:
	var out: Array = []
	if zone.heightMapImage != null:
		out.append([zone.heightMapImage, "height"])
	for image in zone.splatmapsImage:
		out.append([image, "full"])
	for image in zone.foliagesImage:
		out.append([image, "full"])
	for image in zone.objectsImage:
		out.append([image, "full"])
	if zone.colorImage != null:
		out.append([zone.colorImage, "full"])
	if zone.waterImage != null:
		out.append([zone.waterImage, "res"])
	if zone.snowImage != null:
		out.append([zone.snowImage, "res"])
	if zone.metaInfoImage != null:
		out.append([zone.metaInfoImage, "res"])
	return out


static func resized_images(captured: Array, zones_size: int, resolution: int, crop: bool) -> Array:
	var out: Array = []
	var res_size := image_size(zones_size, resolution)
	for entry in captured:
		var source: Image = entry[1]
		var target := zones_size if entry[2] == "full" else res_size
		var image := source.duplicate()
		if image.get_width() != target:
			if crop:
				image = _crop_extend(source, target)
			else:
				image.resize(target, target, Image.INTERPOLATE_CUBIC if entry[2] == "height" else Image.INTERPOLATE_BILINEAR)
		out.append([entry[0], image])
	return out


static func _crop_extend(source: Image, target: int) -> Image:
	var image := Image.create_empty(target, target, false, source.get_format())
	var s := source.get_width()
	var offset := (s - target) / 2
	for y in target:
		for x in target:
			var sx := clampi(x + offset, 0, s - 1)
			var sy := clampi(y + offset, 0, s - 1)
			image.set_pixel(x, y, source.get_pixel(sx, sy))
	return image


static func apply_images(pairs: Array) -> void:
	for pair in pairs:
		pair[0].copy_from(pair[1])


static func save_images(pairs: Array) -> void:
	for pair in pairs:
		var image: Image = pair[0]
		if image.resource_path != "" and not image.resource_path.contains("::"):
			ResourceSaver.save(image, image.resource_path)


static func rebuilt_terrain(old: Node3D, zones_size: int, resolution: int) -> Node3D:
	var fresh: Node3D = ClassDB.instantiate("TerraBrush")
	fresh.zonesSize = zones_size
	fresh.resolution = resolution
	for prop in old.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_STORAGE) or SKIP_COPY.has(prop.name):
			continue
		fresh.set(prop.name, old.get(prop.name))
	fresh.name = old.name
	return fresh


static func swap_terrain(old: Node3D, fresh: Node3D, root: Node) -> void:
	var parent := old.get_parent()
	if parent == null:
		return
	var index := old.get_index()
	var moved: Array = []
	for child in old.get_children():
		if child.owner == root:
			moved.append(child)
	var owned: Array = []
	for child in moved:
		_collect_owned(child, root, owned)
	parent.remove_child(old)
	parent.add_child(fresh)
	parent.move_child(fresh, index)
	fresh.owner = root
	for child in moved:
		old.remove_child(child)
		fresh.add_child(child)
	for node in owned:
		node.owner = root


static func _collect_owned(node: Node, root: Node, out: Array) -> void:
	if node.owner == root:
		out.append(node)
	for child in node.get_children():
		_collect_owned(child, root, out)


static func carve_water(data: LandscapeData, body: LandscapeWaterBody) -> Array:
	body.rebuild()
	var b := body.world_bounds()
	var n := data.height_size
	var g0 := data.world_to_grid(Vector3(b.position.x, 0, b.position.y), n)
	var g1 := data.world_to_grid(Vector3(b.end.x, 0, b.end.y), n)
	var lo := Vector2i(floori(minf(g0.x, g1.x)), floori(minf(g0.y, g1.y)))
	var hi := Vector2i(ceili(maxf(g0.x, g1.x)), ceili(maxf(g0.y, g1.y)))
	var rect := Rect2i(lo, hi - lo + Vector2i.ONE).intersection(data.grid_bounds(n))
	if rect.size.x <= 0 or rect.size.y <= 0:
		return [Rect2i(), 0]
	var h := data.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var t := data.terrain
	var i := 0
	var changed := 0
	for y in rect.size.y:
		for x in rect.size.x:
			var world := data.grid_to_world(Vector2(rect.position.x + x, rect.position.y + y), n, h[i * 2])
			var prof := body.carve_profile(world)
			if not is_nan(prof.x):
				var target := t.to_local(Vector3(world.x, prof.x, world.z)).y
				var cur := h[i * 2]
				var nv := cur
				if prof.y >= 1.0:
					nv = minf(cur, target)
				elif cur < target:
					nv = lerpf(cur, target, prof.y)
				if absf(nv - cur) > 1e-5:
					h[i * 2] = nv
					changed += 1
			i += 1
	if changed > 0:
		data.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
		data.flush_gpu()
		data.update_collision()
	return [rect, changed]
