# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/foliage_tool.gd
@tool
extends LandscapeTool

enum Kind { PAINT, ERASE, SINGLE, FILL, REAPPLY }

var kind := Kind.PAINT
var _rng := RandomNumberGenerator.new()
var _before := {}


func setup(foliage_kind: int) -> LandscapeTool:
	kind = foliage_kind
	mode = Mode.FOLIAGE
	match kind:
		Kind.PAINT:
			id = &"foliage_paint"
			title = "Paint"
			icon_path = "res://addons/terrabrush/Assets/Icons/foliage_add.png"
			hint = "Paint the checked foliage types. Hold Shift to erase."
		Kind.ERASE:
			id = &"foliage_erase"
			title = "Erase"
			icon_path = "res://addons/terrabrush/Assets/Icons/foliage_remove.png"
			hint = "Remove instances of the checked types under the brush."
		Kind.SINGLE:
			id = &"foliage_single"
			title = "Single"
			icon_path = "res://addons/terrabrush/Assets/Icons/object_add.png"
			hint = "Click to place one instance of the first checked type."
			continuous = false
			uses_brush = false
		Kind.FILL:
			id = &"foliage_fill"
			title = "Fill"
			icon_name = "Bucket"
			hint = "Fill the whole landscape with the checked types, using their density and filters."
			continuous = false
			uses_brush = false
		Kind.REAPPLY:
			id = &"foliage_reapply"
			title = "Reapply"
			icon_name = "Reload"
			hint = "Re-roll scale, rotation and alignment of instances under the brush."
	settings.clear()
	for option in options():
		settings[option.key] = option.default
	return self


func options() -> Array:
	match kind:
		Kind.FILL:
			return [
				{"key": "replace", "label": "Clear Before Filling", "type": "bool", "default": false},
				{"key": "action_fill", "label": "Fill Landscape", "type": "button", "default": null},
			]
		Kind.ERASE:
			return [{"key": "erase_all_types", "label": "Erase Every Type", "type": "bool", "default": false}]
	return []


func on_action(key: String) -> void:
	if key == "action_fill":
		fill()


func foliage() -> LandscapeFoliage:
	return controller.get_foliage(true)


func active_types() -> Array:
	var f := foliage()
	if f == null:
		return []
	var out: Array = []
	for t in controller.foliage_active:
		if t >= 0 and t < f.data.types.size() and f.data.types[t] != null:
			out.append(t)
	if kind == Kind.ERASE and settings.get("erase_all_types", false):
		out = range(f.data.types.size())
	return out


func begin_stroke(_grid: Vector2, _invert: bool) -> void:
	_rng.randomize()
	_before.clear()
	var f := foliage()
	if f == null:
		return
	for t in active_types():
		_before[t] = f.data.snapshot(t)


func end_stroke() -> void:
	if not _before.is_empty():
		controller.commit_foliage("Foliage %s" % title, _before)
	_before = {}


func dab_world(center: Vector3, radius: float, invert: bool) -> void:
	var f := foliage()
	if f == null:
		return
	var erase := kind == Kind.ERASE or (kind == Kind.PAINT and invert)
	var touched := {}
	for t in active_types():
		if not _before.has(t):
			_before[t] = f.data.snapshot(t)
		var changed := false
		if erase:
			changed = _erase(f, t, center, radius)
		elif kind == Kind.REAPPLY:
			changed = _reapply(f, t, center, radius)
		else:
			changed = _paint(f, t, center, radius)
		if changed:
			touched[t] = true
	var cells := f.cells_near(f.to_local(center), radius)
	for t in touched.keys():
		f.rebuild_type(t, cells)


func _paint(f: LandscapeFoliage, t: int, center: Vector3, radius: float) -> bool:
	var type: LandscapeFoliageType = f.data.types[t]
	var area := PI * radius * radius
	var target := type.density * area / 100.0
	var local_c := f.to_local(center)
	var existing := 0
	var arr: PackedFloat32Array = f.data.transforms[t]
	for i in floori(arr.size() / 12.0):
		var dx := arr[i * 12 + 3] - local_c.x
		var dz := arr[i * 12 + 11] - local_c.z
		if dx * dx + dz * dz < radius * radius:
			existing += 1
	var need := target - existing
	if need < 0.5:
		return false
	var attempts := clampi(int(ceil(need * clampf(brush().strength, 0.05, 1.0))), 1, 256)
	var adds := PackedFloat32Array()
	var offs := PackedFloat32Array()
	for n in attempts:
		var ang := _rng.randf() * TAU
		var dist := sqrt(_rng.randf()) * radius
		if _rng.randf() > brush().weight(dist, radius):
			continue
		var p := center + Vector3(cos(ang) * dist, 0.0, sin(ang) * dist)
		try_place(f, t, p, true, adds, offs)
	f.append_instances(t, adds, offs)
	return not adds.is_empty()


func try_place(f: LandscapeFoliage, t: int, world: Vector3, check_spacing: bool, adds: PackedFloat32Array, offs: PackedFloat32Array) -> bool:
	var type: LandscapeFoliageType = f.data.types[t]
	var hub: Landscape = controller.landscape
	var d: LandscapeData = controller.data
	var h := d.height_at(world)
	if is_nan(h):
		return false
	var ground := Vector3(world.x, h, world.z)
	if type.avoid_holes and d.hole_at(ground):
		return false
	if h < type.height_min or h > type.height_max:
		return false
	var n := hub.get_normal(ground)
	var slope := rad_to_deg(acos(clampf(n.y, -1.0, 1.0)))
	if slope < type.slope_min or slope > type.slope_max:
		return false
	if type.layer_index >= 0 and hub.get_layer_weight(type.layer_index, ground) < type.layer_min_weight:
		return false
	var local := f.to_local(ground)
	if check_spacing and type.radius > 0.0:
		if f.has_neighbour(t, local, type.radius):
			return false
		var r2 := type.radius * type.radius
		for i in floori(adds.size() / 12.0):
			var dx := adds[i * 12 + 3] - local.x
			var dz := adds[i * 12 + 11] - local.z
			if dx * dx + dz * dz < r2:
				return false
	for w in controller.get_water_bodies():
		if not is_nan(w.surface_at(ground)):
			return false
	var offset := _rng.randf_range(type.z_offset_min, type.z_offset_max)
	adds.append_array(LandscapeFoliageData.pack(_make_xform(f, type, ground, n, offset)))
	offs.append(offset)
	return true


func _make_xform(f: LandscapeFoliage, type: LandscapeFoliageType, ground: Vector3, normal: Vector3, offset: float) -> Transform3D:
	var up := Vector3.UP.slerp(normal, type.align_to_normal).normalized()
	var basis := Basis()
	if up.distance_to(Vector3.UP) > 1e-4:
		basis = Basis(Quaternion(Vector3.UP, up))
	if type.random_yaw:
		basis = basis * Basis(Vector3.UP, _rng.randf() * TAU)
	if type.random_pitch > 0.0:
		basis = basis * Basis(Vector3.RIGHT, deg_to_rad(_rng.randf_range(-type.random_pitch, type.random_pitch)))
	basis = basis.scaled(Vector3.ONE * _rng.randf_range(type.scale_min, maxf(type.scale_min, type.scale_max)))
	var world := Transform3D(basis, ground + up * offset)
	return f.global_transform.affine_inverse() * world


func _erase(f: LandscapeFoliage, t: int, center: Vector3, radius: float) -> bool:
	var local_c := f.to_local(center)
	var s := clampf(brush().strength * 1.5, 0.05, 1.0)
	var b := brush()
	return f.remove_where(t, func(p: Vector3, _i: int) -> bool:
		var dist := Vector2(p.x - local_c.x, p.z - local_c.z).length()
		if dist >= radius:
			return true
		return _rng.randf() > s * maxf(b.weight(dist, radius), 0.25)) > 0


func _reapply(f: LandscapeFoliage, t: int, center: Vector3, radius: float) -> bool:
	var type: LandscapeFoliageType = f.data.types[t]
	var local_c := f.to_local(center)
	var arr: PackedFloat32Array = f.data.transforms[t]
	var off: PackedFloat32Array = f.data.offsets[t]
	var hub: Landscape = controller.landscape
	var changed := false
	for i in floori(arr.size() / 12.0):
		var lp := Vector3(arr[i * 12 + 3], arr[i * 12 + 7], arr[i * 12 + 11])
		if Vector2(lp.x - local_c.x, lp.z - local_c.z).length() >= radius:
			continue
		if _rng.randf() > brush().strength:
			continue
		var world := f.to_global(lp)
		var o := off[i] if i < off.size() else 0.0
		var ground := world - Vector3.UP * o
		var xf := _make_xform(f, type, ground, hub.get_normal(ground), o)
		var o12 := i * 12
		var packed := LandscapeFoliageData.pack(xf)
		for k in 12:
			arr[o12 + k] = packed[k]
		changed = true
	if changed:
		f.data.transforms[t] = arr
	return changed


func handle_input(event: InputEvent, _grid: Variant) -> bool:
	if kind == Kind.SINGLE and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var hit: Variant = controller.hover_world
		var types := active_types()
		if hit != null and not types.is_empty():
			var f := foliage()
			_rng.randomize()
			var t: int = types[0]
			var before := {t: f.data.snapshot(t)}
			var adds := PackedFloat32Array()
			var offs := PackedFloat32Array()
			if try_place(f, t, hit, false, adds, offs):
				f.append_instances(t, adds, offs)
				f.rebuild_type(t, f.cells_near(f.to_local(hit), 1.0))
				controller.commit_foliage("Foliage Single", before)
		return true
	return false


func fill() -> void:
	var f := foliage()
	var types := active_types()
	if f == null or types.is_empty():
		controller.show_message("Check at least one foliage type first.")
		return
	_rng.randomize()
	var d: LandscapeData = controller.data
	var bounds := d.local_bounds()
	var before := {}
	var placed := 0
	for t in types:
		before[t] = f.data.snapshot(t)
		if settings.replace:
			f.data.transforms[t] = PackedFloat32Array()
			f.data.offsets[t] = PackedFloat32Array()
			f._grids.erase(t)
		var type: LandscapeFoliageType = f.data.types[t]
		var step := sqrt(100.0 / maxf(type.density, 0.0001))
		var y := bounds.position.y
		while y < bounds.end.y:
			var adds := PackedFloat32Array()
			var offs := PackedFloat32Array()
			var x := bounds.position.x
			while x < bounds.end.x:
				var local := Vector3(x + _rng.randf() * step, 0.0, y + _rng.randf() * step)
				var world := d.terrain.to_global(local)
				if try_place(f, t, world, true, adds, offs):
					placed += 1
				x += step
			f.append_instances(t, adds, offs)
			y += step
		f.rebuild_type(t)
	controller.commit_foliage("Foliage Fill", before)
	controller.show_message(LandscapeI18n.t("Placed %d instances.") % placed)


func status() -> String:
	var f: LandscapeFoliage = controller.get_foliage(false)
	if f == null or f.data == null or f.data.types.is_empty():
		return LandscapeI18n.t("Add a foliage type in the panel first")
	if active_types().is_empty():
		return LandscapeI18n.t("Check the foliage types you want to paint")
	return LandscapeI18n.t("%d instances in this landscape") % f.data.total()
