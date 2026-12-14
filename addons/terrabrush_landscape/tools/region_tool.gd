# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/region_tool.gd
@tool
extends LandscapeTool

var selection := Rect2i()
var _drag_from: Variant = null
var clipboard := {}
var pasting := false
var hover: Variant = null


func _init() -> void:
	id = &"region"
	title = "Copy/Paste"
	icon_name = "ActionCopy"
	hint = "Drag to select. Ctrl+C copy, Ctrl+V paste mode, click to stamp, Esc cancels."
	continuous = false
	uses_brush = false
	super()


func options() -> Array:
	return [
		{"key": "height_mode", "label": "Paste Heights", "type": "enum", "items": ["Relative To Cursor", "Absolute", "Additive"], "default": 0},
		{"key": "rotation", "label": "Rotation", "type": "enum", "items": ["0", "90", "180", "270"], "default": 0},
		{"key": "mirror", "label": "Mirror X", "type": "bool", "default": false},
		{"key": "edge_blend", "label": "Edge Blend", "type": "float", "min": 0.0, "max": 0.5, "step": 0.01, "default": 0.15},
		{"key": "include_layers", "label": "Include Paint Layers", "type": "bool", "default": true},
		{"key": "action_copy", "label": "Copy Selection", "type": "button", "default": null},
		{"key": "action_paste", "label": "Paste Mode", "type": "button", "default": null},
		{"key": "action_export", "label": "Export Region...", "type": "button", "default": null},
		{"key": "action_import", "label": "Import Region...", "type": "button", "default": null},
	]


func on_action(key: String) -> void:
	match key:
		"action_copy":
			copy()
		"action_paste":
			pasting = not clipboard.is_empty()
		"action_export":
			controller.ask_file(true, PackedStringArray(["*.exr ; OpenEXR heights"]), _export_region)
		"action_import":
			controller.ask_file(false, PackedStringArray(["*.exr, *.png, *.hdr ; Height images"]), _import_region)
	controller.redraw()


func handle_input(event: InputEvent, grid: Variant) -> bool:
	hover = grid
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C and event.ctrl_pressed:
			copy()
			return true
		if event.keycode == KEY_V and event.ctrl_pressed:
			pasting = not clipboard.is_empty()
			controller.redraw()
			return true
		if event.keycode == KEY_ESCAPE:
			pasting = false
			selection = Rect2i()
			controller.redraw()
			return true
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and grid != null:
			if pasting:
				paste(grid)
			else:
				_drag_from = Vector2i(grid.round())
				selection = Rect2i(_drag_from, Vector2i.ONE)
			controller.redraw()
			return true
		if not event.pressed:
			_drag_from = null
			return true
	if event is InputEventMouseMotion:
		if _drag_from != null and grid != null:
			var p := Vector2i(grid.round())
			var lo: Vector2i = p.min(_drag_from)
			var hi: Vector2i = p.max(_drag_from)
			selection = Rect2i(lo, hi - lo + Vector2i.ONE)
		controller.redraw()
		return _drag_from != null
	return false


func copy() -> void:
	var d := data()
	var rect := selection.intersection(d.grid_bounds(d.height_size))
	if rect.size.x < 2 or rect.size.y < 2:
		return
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var c := Vector2(rect.get_center())
	var base_l := d.grid_to_local(c, d.height_size)
	var base := d.height_local(base_l.x, base_l.y)
	clipboard = {"size": rect.size, "heights": h, "base": 0.0 if is_nan(base) else base, "splats": []}
	if d.resolution == 1:
		for s in d.splatmap_count:
			clipboard.splats.append(d.read(LandscapeData.Channel.SPLAT, s, rect))
	pasting = true


func _source_index(x: int, y: int, size: Vector2i) -> int:
	var w := size.x
	var h := size.y
	var sx := x
	var sy := y
	match int(settings.rotation):
		1:
			sx = y
			sy = h - 1 - x
		2:
			sx = w - 1 - x
			sy = h - 1 - y
		3:
			sx = w - 1 - y
			sy = x
	if settings.mirror:
		sx = w - 1 - sx
	return sy * w + sx


func pasted_size() -> Vector2i:
	var size: Vector2i = clipboard.get("size", Vector2i.ZERO)
	return Vector2i(size.y, size.x) if int(settings.rotation) % 2 == 1 else size


func paste(grid: Vector2) -> void:
	if clipboard.is_empty():
		return
	var d := data()
	var size := pasted_size()
	var src_size: Vector2i = clipboard.size
	var origin := Vector2i(grid.round()) - size / 2
	var full := Rect2i(origin, size)
	var rect := full.intersection(d.grid_bounds(d.height_size))
	if rect.size.x <= 0 or rect.size.y <= 0:
		return
	controller.begin_record("Landscape Paste Region")
	var h := d.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var l := d.grid_to_local(grid, d.height_size)
	var cursor_h := d.height_local(l.x, l.y)
	var offset := 0.0
	if int(settings.height_mode) == 0 and not is_nan(cursor_h):
		offset = cursor_h - clipboard.base
	var src: PackedFloat32Array = clipboard.heights
	var blend: float = settings.edge_blend
	var weights := PackedFloat32Array()
	weights.resize(rect.size.x * rect.size.y)
	var i := 0
	for y in rect.size.y:
		for x in rect.size.x:
			var px := rect.position.x + x - origin.x
			var py := rect.position.y + y - origin.y
			var u := minf(px, size.x - 1 - px) / maxf(size.x * blend, 1e-5)
			var v := minf(py, size.y - 1 - py) / maxf(size.y * blend, 1e-5)
			var w := clampf(minf(u, v), 0.0, 1.0) if blend > 0.0 else 1.0
			w = w * w * (3.0 - 2.0 * w)
			weights[i] = w
			var si := _source_index(px, py, src_size)
			var value := src[si * 2]
			if int(settings.height_mode) == 2:
				value = h[i * 2] + (value - clipboard.base)
			else:
				value += offset
			h[i * 2] = lerpf(h[i * 2], value, w)
			if w > 0.5:
				h[i * 2 + 1] = src[si * 2 + 1]
			i += 1
	d.write(LandscapeData.Channel.HEIGHT, 0, rect, h)
	if settings.include_layers and not clipboard.splats.is_empty() and d.resolution == 1:
		for s in clipboard.splats.size():
			var layer := d.read(LandscapeData.Channel.SPLAT, s, rect)
			var source: PackedFloat32Array = clipboard.splats[s]
			i = 0
			for y in rect.size.y:
				for x in rect.size.x:
					var si := _source_index(rect.position.x + x - origin.x, rect.position.y + y - origin.y, src_size)
					for c in 4:
						layer[i * 4 + c] = lerpf(layer[i * 4 + c], source[si * 4 + c], weights[i])
					i += 1
			d.write(LandscapeData.Channel.SPLAT, s, rect, layer)
	controller.end_record(LandscapeData.Channel.HEIGHT, 0, rect)


func _export_region(path: String) -> void:
	if clipboard.is_empty():
		copy()
	if clipboard.is_empty():
		return
	var size: Vector2i = clipboard.size
	var image := Image.create_from_data(size.x, size.y, false, Image.FORMAT_RGF, (clipboard.heights as PackedFloat32Array).to_byte_array())
	image.convert(Image.FORMAT_RF)
	image.save_exr(path, true)


func _import_region(path: String) -> void:
	var image := Image.load_from_file(path)
	if image == null:
		return
	if image.is_compressed():
		image.decompress()
	var floats := image.get_format() in [Image.FORMAT_RF, Image.FORMAT_RGF, Image.FORMAT_RGBF, Image.FORMAT_RGBAF, Image.FORMAT_RH, Image.FORMAT_RGH, Image.FORMAT_RGBH, Image.FORMAT_RGBAH]
	image.convert(Image.FORMAT_RF)
	var values := image.get_data().to_float32_array()
	var scale := 1.0 if floats else 32.0
	var heights := PackedFloat32Array()
	heights.resize(values.size() * 2)
	var lo := INF
	for i in values.size():
		heights[i * 2] = values[i] * scale
		lo = minf(lo, values[i] * scale)
	clipboard = {"size": image.get_size(), "heights": heights, "base": lo, "splats": []}
	pasting = true
	controller.redraw()


func draw_gizmo(gizmo) -> void:
	var d := data()
	if selection.size.x > 1 and selection.size.y > 1:
		gizmo.draw_grid_rect(selection, d.height_size, Color(1.0, 0.85, 0.3))
	if pasting and hover != null and not clipboard.is_empty():
		var size := pasted_size()
		gizmo.draw_grid_rect(Rect2i(Vector2i(hover.round()) - size / 2, size), d.height_size, Color(0.4, 1.0, 0.6))


func status() -> String:
	if pasting:
		return LandscapeI18n.t("Paste: click to stamp  |  rotation %s  |  Esc to stop") % ["0", "90", "180", "270"][int(settings.rotation)]
	if selection.size.x > 1:
		return LandscapeI18n.t("Selection %d x %d  |  Ctrl+C to copy") % [selection.size.x, selection.size.y]
	return LandscapeI18n.t("Drag to select a region")
