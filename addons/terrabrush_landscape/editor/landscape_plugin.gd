# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Editor/landscape_plugin.gd
@tool
extends EditorPlugin

const PANEL := preload("res://addons/terrabrush_landscape/editor/landscape_panel.gd")
const GIZMO := preload("res://addons/terrabrush_landscape/editor/landscape_gizmo.gd")
const LAYER_VIEW := preload("res://addons/terrabrush_landscape/editor/landscape_layer_view.gd")
const TOOLS_DIR := "res://addons/terrabrush_landscape/tools/"
const SCULPT_TOOLS := ["sculpt_tool", "smooth_tool", "flatten_tool", "ramp_tool", "erosion_tool", "hydro_erosion_tool", "noise_tool", "retopologize_tool", "visibility_tool", "region_tool"]
const META_SECTION := "landscape_editor"
const DAB_RATE := 1.0 / 30.0
const MODE_COLORS := [Color(1.0, 0.82, 0.35), Color(0.45, 0.8, 1.0), Color(0.55, 1.0, 0.55), Color(0.95, 0.6, 0.85), Color(0.35, 0.75, 1.0)]
const MODE_NAMES := ["MANAGE", "SCULPT", "PAINT", "FOLIAGE", "WATER"]
const INVERT_COLOR := Color(1.0, 0.45, 0.38)
const GLOBALS := {
	"sky_phase_weights": ["vec4", Vector4(0.0, 1.0, 0.0, 0.0)],
	"sky_top_color": ["color", Color(0.32, 0.62, 0.92, 1.0)],
	"sky_horizon_color": ["color", Color(0.85, 0.93, 1.0, 1.0)],
	"sky_sun_color": ["color", Color(1.0, 0.97, 0.9, 1.0)],
	"sky_sun_dir": ["vec3", Vector3(0.0, 1.0, 0.0)],
	"sky_moon_dir": ["vec3", Vector3(0.0, -1.0, 0.0)],
	"sky_night_strength": ["float", 0.0],
	"sky_cloud_shadow": ["vec4", Vector4(0.0, 0.012, 2.5, 0.42)],
	"sky_light_tint": ["color", Color(1.0, 1.0, 1.0, 0.0)],
	"sky_fog_color": ["color", Color(0.85, 0.9, 1.0, 0.0)],
	"sky_fog_params": ["vec4", Vector4(1.0, 0.0, 0.0, 0.0)],
	"sky_fog_glow": ["color", Color(0.72, 0.5, 0.95, 1.0)],
	"player_position": ["vec3", Vector3.ZERO],
	"landscape_interaction": ["sampler2D", ""],
	"landscape_interaction_rect": ["vec4", Vector4(0.0, 0.0, 128.0, 0.0)],
	"landscape_ripples": ["sampler2D", ""],
	"landscape_ripples_rect": ["vec4", Vector4(0.0, 0.0, 64.0, 0.0)],
	"landscape_ground": ["sampler2D", ""],
	"landscape_ground_normal": ["sampler2D", ""],
	"landscape_ground_rect": ["vec4", Vector4.ZERO],
	"landscape_rain": ["float", 0.0],
	"landscape_wetness": ["float", 0.0],
	"landscape_star_shower": ["float", 0.0],
	"landscape_wet_feet": ["float", 0.0],
}
const GLOBAL_TYPES := {"float": RenderingServer.GLOBAL_VAR_TYPE_FLOAT, "vec3": RenderingServer.GLOBAL_VAR_TYPE_VEC3, "vec4": RenderingServer.GLOBAL_VAR_TYPE_VEC4, "color": RenderingServer.GLOBAL_VAR_TYPE_COLOR, "sampler2D": RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D}

var landscape: Landscape
var data: LandscapeData:
	get:
		return landscape.get_data() if is_instance_valid(landscape) else null
	set(_value):
		pass
var brush := LandscapeBrush.new()
var mode := LandscapeTool.Mode.SCULPT
var tools := {}
var tool: LandscapeTool
var paint_layer := {}
var paint_layers: Array = []
var layer_info := {}
var show_layer_view := true
var hover_world: Variant = null
var hover_plane: Variant = null
var current_camera: Camera3D
var foliage_active: Array = []
var active_water: LandscapeWaterBody
var water_drawing := false

var _dock: EditorDock
var _panel
var _gizmo
var _layer_view
var _file_dialog: EditorFileDialog
var _file_callback: Callable
var _stroking := false
var _invert := false
var _stroke: LandscapeStroke
var _stroke_rect := Rect2i()
var _last_dab: Variant = null
var _dab_clock := 0.0
var _visible := false
var _overlay_dirty := false
var _active_tool_by_mode := {}
var _active := false


func _enable_plugin() -> void:
	_ensure_globals()


func _ensure_globals() -> void:
	var live := RenderingServer.global_shader_parameter_get_list()
	var added := false
	for key: String in GLOBALS:
		var entry: Array = GLOBALS[key]
		if not ProjectSettings.has_setting("shader_globals/" + key):
			ProjectSettings.set_setting("shader_globals/" + key, {"type": entry[0], "value": entry[1]})
			added = true
		if not live.has(StringName(key)):
			RenderingServer.global_shader_parameter_add(StringName(key), GLOBAL_TYPES[entry[0]], null if entry[0] == "sampler2D" else entry[1])
	if added:
		ProjectSettings.save()


func _enter_tree() -> void:
	if not ClassDB.class_exists(&"TerraBrush"):
		EditorInterface.get_editor_toaster().push_toast("Landscape needs the TerraBrush addon. Install TerraBrush, then enable this plugin again.", EditorToaster.SEVERITY_WARNING)
		return
	_active = true
	_ensure_globals()
	_build_tools()
	_load_state()
	_panel = PANEL.new()
	_panel.controller = self
	_dock = EditorDock.new()
	_dock.title = "Landscape"
	_dock.layout_key = "Landscape"
	_dock.default_slot = EditorDock.DOCK_SLOT_LEFT_UL
	_dock.icon_name = "TerrainMaterial" if EditorInterface.get_editor_theme().has_icon("TerrainMaterial", "EditorIcons") else "Node3D"
	_dock.add_child(_panel)
	add_dock(_dock)
	_file_dialog = EditorFileDialog.new()
	_file_dialog.access = EditorFileDialog.ACCESS_FILESYSTEM
	_file_dialog.file_selected.connect(_on_file_selected)
	EditorInterface.get_base_control().add_child(_file_dialog)
	add_tool_menu_item("Landscape: New Landscape...", _open_new_landscape)
	add_tool_menu_item("Landscape: Add Editor To Selected TerraBrush", _add_hub_to_selection)
	brush.changed.connect(_on_brush_changed)
	_panel.rebuild()


func _exit_tree() -> void:
	if not _active:
		return
	_active = false
	_end_stroke()
	_save_state()
	remove_tool_menu_item("Landscape: New Landscape...")
	remove_tool_menu_item("Landscape: Add Editor To Selected TerraBrush")
	_detach_helpers()
	if _dock != null:
		remove_dock(_dock)
		_dock.queue_free()
	if _file_dialog != null:
		_file_dialog.queue_free()


func _get_plugin_name() -> String:
	return "Landscape"


func _handles(object: Object) -> bool:
	return _active and object is Landscape


func _edit(object: Object) -> void:
	_end_stroke()
	_detach_helpers()
	landscape = object as Landscape
	data = null
	if landscape != null:
		data = landscape.get_data()
		if data != null:
			data.masks = landscape.mask_layers
			data.refresh()
		_attach_helpers()
		if _dock != null:
			_dock.make_visible()
	_rebuild_layers()
	_panel.rebuild()
	redraw()


func _make_visible(visible: bool) -> void:
	_visible = visible
	if not visible:
		_end_stroke()
		hover_world = null
		if _gizmo != null:
			_gizmo.hide_brush()
			_gizmo.clear()
			_gizmo.commit()
		if _layer_view != null:
			_layer_view.visible = false
	else:
		_update_layer_view()
	update_overlays()


func _attach_helpers() -> void:
	if landscape == null:
		return
	_gizmo = GIZMO.new()
	_gizmo.data = data
	landscape.add_child(_gizmo, false, Node.INTERNAL_MODE_BACK)
	_layer_view = LAYER_VIEW.new()
	_layer_view.data = data
	landscape.add_child(_layer_view, false, Node.INTERNAL_MODE_BACK)


func _detach_helpers() -> void:
	for node in [_gizmo, _layer_view]:
		if is_instance_valid(node):
			node.get_parent().remove_child(node)
			node.queue_free()
	_gizmo = null
	_layer_view = null


func _build_tools() -> void:
	tools.clear()
	var sculpt: Array = []
	for script_name in SCULPT_TOOLS:
		var t: LandscapeTool = load(TOOLS_DIR + script_name + ".gd").new()
		t.controller = self
		sculpt.append(t)
	var paint_script = load(TOOLS_DIR + "paint_tool.gd")
	var paint: Array = []
	for k in 4:
		var t: LandscapeTool = paint_script.new().setup(k)
		t.controller = self
		paint.append(t)
	var components: LandscapeTool = load(TOOLS_DIR + "components_tool.gd").new()
	components.controller = self
	var foliage_script = load(TOOLS_DIR + "foliage_tool.gd")
	var foliage: Array = []
	for k in 5:
		var t: LandscapeTool = foliage_script.new().setup(k)
		t.controller = self
		foliage.append(t)
	var water_script = load(TOOLS_DIR + "water_tool.gd")
	var water: Array = []
	for k in 3:
		var t: LandscapeTool = water_script.new().setup(k)
		t.controller = self
		water.append(t)
	tools[LandscapeTool.Mode.MANAGE] = [components]
	tools[LandscapeTool.Mode.SCULPT] = sculpt
	tools[LandscapeTool.Mode.PAINT] = paint
	tools[LandscapeTool.Mode.FOLIAGE] = foliage
	tools[LandscapeTool.Mode.WATER] = water
	tool = sculpt[0]


func get_tools(for_mode: int) -> Array:
	return tools.get(for_mode, [])


func set_mode(new_mode: int) -> void:
	if new_mode == mode and tool != null and tool.mode == mode:
		return
	_end_stroke()
	if tool != null:
		_active_tool_by_mode[mode] = tool.id
	mode = new_mode
	var list := get_tools(mode)
	var wanted = _active_tool_by_mode.get(mode, list[0].id if not list.is_empty() else &"")
	tool = null
	for t in list:
		if t.id == wanted:
			tool = t
	if tool == null and not list.is_empty():
		tool = list[0]
	if mode == LandscapeTool.Mode.PAINT:
		refresh_layer_info()
	_update_layer_view()
	_panel.rebuild()
	redraw()


func set_tool(id: StringName) -> void:
	for t in get_tools(mode):
		if t.id == id:
			_end_stroke()
			tool = t
			_active_tool_by_mode[mode] = id
			_panel.rebuild_tool()
			redraw()
			return


func set_paint_layer(index: int) -> void:
	if index < 0 or index >= paint_layers.size():
		paint_layer = {}
	else:
		paint_layer = paint_layers[index]
	_update_layer_view()
	_panel.refresh_layer_details()
	redraw()


func set_layer_view(enabled: bool) -> void:
	show_layer_view = enabled
	_update_layer_view()


func _update_layer_view() -> void:
	if _layer_view == null:
		return
	if _visible and show_layer_view and mode == LandscapeTool.Mode.PAINT and not paint_layer.is_empty() and paint_layer.kind != LandscapeData.Channel.SPLAT:
		_layer_view.data = data
		_layer_view.show_layer(paint_layer, paint_layer.color)
	elif _visible and show_layer_view and mode == LandscapeTool.Mode.PAINT and not paint_layer.is_empty() and Input.is_key_pressed(KEY_ALT):
		_layer_view.data = data
		_layer_view.show_layer(paint_layer, paint_layer.color)
	else:
		_layer_view.visible = false


func options_changed() -> void:
	_panel.refresh_options()
	redraw()


func on_tool_action(key: String) -> void:
	if tool != null and tool.has_method("on_action"):
		tool.on_action(key)


func redraw() -> void:
	_overlay_dirty = true
	if _gizmo == null or data == null:
		return
	_gizmo.data = data
	_gizmo.clear()
	if _visible and tool != null:
		if tool.uses_brush and hover_world != null:
			var color: Color = INVERT_COLOR if _invert_held() and mode != LandscapeTool.Mode.MANAGE else MODE_COLORS[mode]
			_gizmo.set_brush(hover_world, brush.radius(), brush.inner_radius(), color, brush)
		else:
			_gizmo.hide_brush()
		tool.draw_gizmo(_gizmo)
	else:
		_gizmo.hide_brush()
	_gizmo.commit()
	update_overlays()


func _invert_held() -> bool:
	return _invert if _stroking else Input.is_key_pressed(KEY_SHIFT)


func _forward_3d_gui_input(camera: Camera3D, event: InputEvent) -> int:
	if landscape == null or data == null or not _visible:
		return AFTER_GUI_INPUT_PASS
	if not data.is_valid():
		data.refresh()
		if not data.is_valid():
			return AFTER_GUI_INPUT_PASS
	if event is InputEventKey:
		if _handle_shortcut(event):
			return AFTER_GUI_INPUT_STOP
		if event.keycode == KEY_SHIFT or event.keycode == KEY_ALT:
			_update_layer_view()
			redraw()
	current_camera = camera
	if event is InputEventMouse:
		_update_hover(camera, event.position)
	var grid: Variant = _hover_grid()
	if tool != null and tool.handle_input(event, grid):
		redraw()
		return AFTER_GUI_INPUT_STOP
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if event.ctrl_pressed and event.pressed and tool != null and tool.uses_brush:
				var up: bool = event.button_index == MOUSE_BUTTON_WHEEL_UP
				if event.shift_pressed:
					brush.strength += 0.025 if up else -0.025
				else:
					brush.size *= 1.08 if up else 1.0 / 1.08
				return AFTER_GUI_INPUT_STOP
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if event.alt_pressed or tool == null or not tool.continuous or not tool.uses_brush:
					return AFTER_GUI_INPUT_PASS if event.alt_pressed else AFTER_GUI_INPUT_STOP
				if hover_world != null:
					_begin_stroke(event.shift_pressed)
				return AFTER_GUI_INPUT_STOP
			elif _stroking:
				_end_stroke()
				return AFTER_GUI_INPUT_STOP
	if event is InputEventMouseMotion:
		if _stroking and hover_world != null:
			_stroke_to(hover_world)
		redraw()
		if _stroking:
			return AFTER_GUI_INPUT_STOP
	return AFTER_GUI_INPUT_PASS


func _handle_shortcut(event: InputEventKey) -> bool:
	if not event.pressed:
		return false
	var k := event.keycode
	if event.shift_pressed and not event.ctrl_pressed and k >= KEY_1 and k <= KEY_5:
		set_mode(k - KEY_1)
		return true
	if not event.shift_pressed and not event.ctrl_pressed and not event.alt_pressed and k >= KEY_1 and k <= KEY_9:
		var list := get_tools(mode)
		var i := k - KEY_1
		if i < list.size():
			set_tool(list[i].id)
			return true
	if not event.shift_pressed and not event.ctrl_pressed and not event.alt_pressed and k == KEY_0:
		var list := get_tools(mode)
		if list.size() >= 10:
			set_tool(list[9].id)
			return true
	if k == KEY_BRACKETLEFT or k == KEY_BRACKETRIGHT:
		var up := k == KEY_BRACKETRIGHT
		if event.shift_pressed:
			brush.strength += 0.05 if up else -0.05
		elif event.alt_pressed:
			brush.falloff += 0.05 if up else -0.05
		else:
			brush.size *= 1.15 if up else 1.0 / 1.15
		return true
	if k == KEY_L and not event.ctrl_pressed and mode == LandscapeTool.Mode.PAINT:
		set_layer_view(not show_layer_view)
		_panel.refresh_layer_details()
		return true
	return false


func _update_hover(camera: Camera3D, position: Vector2) -> void:
	var from := camera.project_ray_origin(position)
	var dir := camera.project_ray_normal(position)
	hover_world = data.raycast(from, dir, camera.far)
	hover_plane = hover_world
	if hover_plane == null and is_instance_valid(data.terrain):
		var plane := Plane(data.terrain.global_basis.y.normalized(), data.terrain.global_position)
		hover_plane = plane.intersects_ray(from, dir)


func _hover_grid() -> Variant:
	if hover_world == null or tool == null:
		return null
	return data.world_to_grid(hover_world, data.grid_size(tool.channel()))


func _begin_stroke(invert: bool) -> void:
	if tool.mode == LandscapeTool.Mode.PAINT and paint_layer.is_empty():
		return
	_stroking = true
	_invert = invert
	_stroke = LandscapeStroke.new()
	_stroke.name = "Landscape %s" % tool.title
	_stroke_rect = Rect2i()
	data.touch_callback = _stroke.touch
	tool.begin_stroke(_hover_grid(), invert)
	_last_dab = hover_world
	_dab_at(hover_world)
	_dab_clock = 0.0
	data.flush_gpu()


func _end_stroke() -> void:
	if not _stroking:
		return
	_stroking = false
	tool.end_stroke()
	data.touch_callback = Callable()
	data.flush_gpu()
	data.update_collision()
	_commit_record(_stroke, tool.channel(), _stroke_rect)
	_stroke = null
	redraw()


func _process(delta: float) -> void:
	if _stroking:
		_dab_clock += delta
		if _dab_clock >= DAB_RATE and hover_world != null:
			_dab_clock = fmod(_dab_clock, DAB_RATE)
			_dab_at(hover_world)
			_last_dab = hover_world
			data.flush_gpu()
			redraw()
	elif _overlay_dirty:
		_overlay_dirty = false
		update_overlays()


func _stroke_to(target: Vector3) -> void:
	var step := maxf(brush.size * brush.spacing, data.cell_size(data.grid_size(tool.channel())))
	var from: Vector3 = _last_dab
	var dist := Vector2(target.x - from.x, target.z - from.z).length()
	var count := mini(int(dist / step), 32)
	if count <= 0:
		return
	for i in count:
		_last_dab = from.lerp(target, float(i + 1) * step / dist)
		_dab_at(_last_dab)
	_dab_clock = 0.0
	data.flush_gpu()


func _dab_at(world: Vector3) -> void:
	if tool.has_method("dab_world"):
		tool.dab_world(world, brush.radius(), _invert)
		return
	var n := data.grid_size(tool.channel())
	var g := data.world_to_grid(world, n)
	var r := brush.radius() / data.cell_size(n)
	var m := tool.margin()
	var lo := Vector2i(floori(g.x - r) - m, floori(g.y - r) - m)
	var hi := Vector2i(ceili(g.x + r) + m, ceili(g.y + r) + m)
	var rect := Rect2i(lo, hi - lo + Vector2i.ONE).intersection(data.grid_bounds(n))
	if rect.size.x <= 0 or rect.size.y <= 0:
		return
	var mask := brush.mask(rect, g, r)
	tool.dab(rect, mask, g, _invert)
	_stroke_rect = rect if _stroke_rect.size == Vector2i.ZERO else _stroke_rect.merge(rect)


func begin_record(action_name: String) -> void:
	_stroke = LandscapeStroke.new()
	_stroke.name = action_name
	data.touch_callback = _stroke.touch


func end_record(channel: int, index: int, rect: Rect2i) -> void:
	data.touch_callback = Callable()
	data.flush_gpu()
	data.update_collision()
	_commit_record(_stroke, channel, rect)
	_stroke = null
	redraw()


func _commit_record(stroke: LandscapeStroke, channel: int, rect: Rect2i) -> void:
	if stroke == null or stroke.is_empty():
		return
	var patches := stroke.build()
	var ur := get_undo_redo()
	ur.create_action(stroke.name, UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_method(self, "_apply_patches", landscape, patches, true, channel)
	ur.add_undo_method(self, "_apply_patches", landscape, patches, false, channel)
	ur.commit_action(false)
	_notify(landscape, channel, rect)


func _apply_patches(target: Landscape, patches: Array, use_after: bool, channel: int) -> void:
	if not is_instance_valid(target):
		return
	var d := target.get_data()
	if d == null:
		return
	for image in LandscapeStroke.apply(patches, use_after):
		d.mark_image_dirty(image)
	d.flush_gpu()
	d.update_collision()
	_notify(target, channel, Rect2i())
	if mode == LandscapeTool.Mode.PAINT:
		refresh_layer_info()
	redraw()


func _notify(target: Landscape, channel: int, rect: Rect2i) -> void:
	var d := target.get_data()
	var world := Rect2()
	if d != null and rect.size != Vector2i.ZERO:
		var n := d.grid_size(channel)
		var a := d.grid_to_world(Vector2(rect.position), n)
		var b := d.grid_to_world(Vector2(rect.end), n)
		world = Rect2(Vector2(a.x, a.z), Vector2(b.x - a.x, b.z - a.z)).abs()
	if channel == LandscapeData.Channel.HEIGHT:
		target.notify_heights(world)
	else:
		target.notify_layers(channel, paint_layer.get("index", 0), world)


func _forward_3d_draw_over_viewport(overlay: Control) -> void:
	if landscape == null or not _visible or tool == null:
		return
	var font := overlay.get_theme_default_font()
	var fs := 13
	var lines: Array = []
	var mode_name: String = LandscapeI18n.t(String(MODE_NAMES[mode]).capitalize()).to_upper()
	var head := LandscapeI18n.t("LANDSCAPE  ·  %s  ·  %s") % [mode_name, LandscapeI18n.t(tool.title)]
	if mode == LandscapeTool.Mode.PAINT and not paint_layer.is_empty():
		head += "  ·  " + LandscapeI18n.t(paint_layer.name)
	lines.append([head, MODE_COLORS[mode]])
	if tool.uses_brush:
		var ft: String = LandscapeI18n.t(["Smooth", "Linear", "Spherical", "Tip"][brush.falloff_type], "falloff")
		lines.append([LandscapeI18n.t("Size %.1f   Strength %.2f   Falloff %.2f %s%s") % [brush.size, brush.strength, brush.falloff, ft, LandscapeI18n.t("   Alpha") if brush.alpha_index >= 0 else ""], Color(1, 1, 1, 0.92)])
	var status := tool.status()
	lines.append([status if status != "" else LandscapeI18n.t(tool.hint), Color(1, 1, 1, 0.75)])
	if tool.uses_brush:
		lines.append([LandscapeI18n.t("[ ]  size     Shift+[ ]  strength     Alt+[ ]  falloff     Ctrl+Wheel  size     Shift  invert"), Color(1, 1, 1, 0.5)])
	var y := overlay.size.y - 16.0 - lines.size() * (fs + 6)
	var width := 0.0
	for line in lines:
		width = maxf(width, font.get_string_size(line[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	overlay.draw_rect(Rect2(10, y - fs - 6, width + 20, lines.size() * (fs + 6) + 10), Color(0.05, 0.06, 0.08, 0.62))
	for line in lines:
		overlay.draw_string(font, Vector2(20, y), line[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, line[1])
		y += fs + 6


func _on_brush_changed() -> void:
	_panel.refresh_brush()
	redraw()


func _rebuild_layers() -> void:
	paint_layers.clear()
	if data == null or not data.is_valid():
		paint_layer = {}
		return
	var t := data.terrain
	var palette := [Color(0.56, 0.82, 0.4), Color(0.85, 0.7, 0.45), Color(0.6, 0.6, 0.65), Color(0.95, 0.85, 0.6), Color(0.5, 0.75, 0.9), Color(0.85, 0.55, 0.75)]
	if t.textureSets != null:
		for i in t.textureSets.textureSets.size():
			var ts = t.textureSets.textureSets[i]
			var label: String = ts.name if ts != null and ts.name != "" else "Layer %d" % i
			paint_layers.append({"kind": LandscapeData.Channel.SPLAT, "index": i, "name": label, "icon": ts.albedoTexture if ts != null else null, "color": palette[i % palette.size()], "blend": "Weight-Blended"})
	for i in t.foliages.size():
		var f = t.foliages[i]
		var label := "Foliage %d" % i
		if f != null and f.definition != null:
			label = f.definition.resource_path.get_file().get_basename().capitalize() if f.definition.resource_path != "" else label
		paint_layers.append({"kind": LandscapeData.Channel.FOLIAGE, "index": i, "name": label, "icon": null, "icon_name": "MultiMeshInstance3D", "color": Color(0.45, 1.0, 0.45), "blend": "Density, non weight-blended"})
	if t.waterDefinition != null:
		paint_layers.append({"kind": LandscapeData.Channel.WATER, "index": 0, "name": "Lake Water", "icon": null, "icon_name": "WorldEnvironment", "color": Color(0.35, 0.65, 1.0), "blend": "Water depth, non weight-blended"})
	for i in landscape.mask_layers.size():
		var m: LandscapeMaskLayer = landscape.mask_layers[i]
		if m == null:
			continue
		paint_layers.append({"kind": LandscapeData.Channel.MASK, "index": i, "name": String(m.name).capitalize(), "icon": null, "icon_name": "ImageTexture", "color": m.preview_color, "blend": "Mask, non weight-blended"})
	var keep := -1
	for i in paint_layers.size():
		if not paint_layer.is_empty() and paint_layers[i].kind == paint_layer.kind and paint_layers[i].index == paint_layer.index:
			keep = i
	paint_layer = paint_layers[keep] if keep >= 0 else (paint_layers[0] if not paint_layers.is_empty() else {})


func refresh_layer_info() -> void:
	layer_info.clear()
	if data == null or not data.is_valid():
		return
	var paint = load(TOOLS_DIR + "paint_tool.gd").new().setup(0)
	paint.controller = self
	var saved := paint_layer
	for layer in paint_layers:
		paint_layer = layer
		var total := 0.0
		var count := 0
		for zone in data.zone_list:
			var n := data.grid_size(layer.kind)
			var rect := data.zone_rect(zone.zonePosition, n)
			var v: PackedFloat32Array = paint.read_values(rect)
			var step := maxi(floori(v.size() / 4096.0), 1)
			var i := 0
			while i < v.size():
				total += v[i]
				count += 1
				i += step
		layer_info[[layer.kind, layer.index]] = total / count if count > 0 else 0.0
	paint_layer = saved
	_panel.refresh_layer_details()


func fill_layer(clear: bool) -> void:
	if paint_layer.is_empty():
		return
	var paint = load(TOOLS_DIR + "paint_tool.gd").new().setup(0)
	paint.controller = self
	var n := data.grid_size(paint_layer.kind)
	var rect := data.grid_bounds(n)
	begin_record("Landscape %s Layer" % ("Clear" if clear else "Fill"))
	var values := PackedFloat32Array()
	values.resize(rect.size.x * rect.size.y)
	values.fill(0.0 if clear else 1.0)
	paint.write_values(rect, values)
	end_record(paint_layer.kind, paint_layer.index, rect)
	refresh_layer_info()


func add_mask_layer(mask_name: String) -> void:
	if landscape == null or mask_name.strip_edges() == "":
		return
	var layer := LandscapeMaskLayer.new()
	layer.name = StringName(mask_name.strip_edges().to_snake_case())
	layer.preview_color = Color.from_hsv(randf(), 0.55, 1.0)
	var list := landscape.mask_layers.duplicate()
	list.append(layer)
	_set_masks(list, "Landscape Add Mask Layer")


func remove_mask_layer(index: int) -> void:
	if landscape == null or index < 0 or index >= landscape.mask_layers.size():
		return
	var list := landscape.mask_layers.duplicate()
	list.remove_at(index)
	_set_masks(list, "Landscape Remove Mask Layer")


func _set_masks(list: Array, action: String) -> void:
	var typed: Array[LandscapeMaskLayer] = []
	typed.assign(list)
	var ur := get_undo_redo()
	ur.create_action(action, UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_property(landscape, "mask_layers", typed)
	ur.add_undo_property(landscape, "mask_layers", landscape.mask_layers.duplicate())
	ur.add_do_method(self, "_after_structure_change", landscape)
	ur.add_undo_method(self, "_after_structure_change", landscape)
	ur.commit_action()


func _after_structure_change(target: Landscape) -> void:
	if not is_instance_valid(target):
		return
	target.refresh()
	if target == landscape:
		data = landscape.get_data()
		if _gizmo != null:
			_gizmo.data = data
		if _layer_view != null:
			_layer_view.data = data
		_rebuild_layers()
		_panel.rebuild()
		_update_layer_view()
		redraw()


func add_zone(zone_position: Vector2i) -> void:
	var t := data.terrain
	var zone := LandscapeManage.create_zone(data, zone_position)
	var before: Array = t.terrainZones.zones.duplicate()
	var after := LandscapeManage.zones_with(before, zone)
	_zones_action("Landscape Add Zone", t, before, after)


func remove_zone(zone_position: Vector2i) -> void:
	var t := data.terrain
	if data.zone_list.size() <= 1:
		return
	var before: Array = t.terrainZones.zones.duplicate()
	var after := LandscapeManage.zones_without(before, zone_position)
	if after.size() == before.size():
		return
	_zones_action("Landscape Remove Zone", t, before, after)


func _zones_action(action: String, t: Node3D, before: Array, after: Array) -> void:
	var ur := get_undo_redo()
	ur.create_action(action, UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_method(self, "_set_zones", landscape, t, after)
	ur.add_undo_method(self, "_set_zones", landscape, t, before)
	ur.commit_action()


func _set_zones(target: Landscape, t: Node3D, zones: Array) -> void:
	if not is_instance_valid(t):
		return
	LandscapeManage.set_zones(t, zones)
	_after_structure_change(target)


func resize_landscape(zones_size: int, resolution: int, crop: bool) -> String:
	var old := data.terrain
	if zones_size == old.zonesSize and resolution == old.resolution:
		return LandscapeI18n.t("Nothing to change.")
	if resolution != 1 and not _is_pow2(zones_size - 1):
		return LandscapeI18n.t("With a resolution above 1 the zone size must be a power of two plus one (129, 257, 513, 1025).")
	var root := EditorInterface.get_edited_scene_root()
	var captured := LandscapeManage.capture_images(old)
	var original: Array = []
	for c in captured:
		original.append([c[0], c[1]])
	var resized := LandscapeManage.resized_images(captured, zones_size, resolution, crop)
	var fresh := LandscapeManage.rebuilt_terrain(old, zones_size, resolution)
	var ur := get_undo_redo()
	ur.create_action("Landscape Resize", UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_method(self, "_resize_apply", landscape, resized, old, fresh, root)
	ur.add_undo_method(self, "_resize_apply", landscape, original, fresh, old, root)
	ur.add_do_reference(fresh)
	ur.add_undo_reference(old)
	ur.commit_action()
	return ""


func _resize_apply(target: Landscape, images: Array, from: Node3D, to: Node3D, root: Node) -> void:
	LandscapeManage.apply_images(images)
	LandscapeManage.save_images(images)
	LandscapeManage.swap_terrain(from, to, root)
	if is_instance_valid(target):
		target._connect_terrain()
		_after_structure_change(target)
		_reselect.call_deferred(target)


func _reselect(target: Landscape) -> void:
	if is_instance_valid(target) and target.is_inside_tree():
		var selection := EditorInterface.get_selection()
		selection.clear()
		selection.add_node(target)
		_edit(target)


func _is_pow2(v: int) -> bool:
	return v > 0 and (v & (v - 1)) == 0


func import_heightmap(path: String, low: float, high: float, offset: float) -> String:
	var image := LandscapeIO.load_height_image(path, low, high)
	if image == null:
		return LandscapeI18n.t("Could not read %s") % path.get_file()
	var rect := data.grid_bounds(data.height_size)
	var heights := LandscapeIO.fit_to_grid(image, rect.size)
	begin_record("Landscape Import Heightmap")
	var rg := data.read(LandscapeData.Channel.HEIGHT, 0, rect)
	for i in heights.size():
		rg[i * 2] = heights[i] + offset
	data.write(LandscapeData.Channel.HEIGHT, 0, rect, rg)
	end_record(LandscapeData.Channel.HEIGHT, 0, rect)
	return LandscapeI18n.t("Imported %s (%d x %d) into %d x %d") % [path.get_file(), image.get_width(), image.get_height(), rect.size.x, rect.size.y]


func export_heightmap(path: String) -> String:
	var info := LandscapeIO.export_heightmap(data, path)
	if info.error != OK:
		return LandscapeI18n.t("Export failed (%s)") % error_string(info.error)
	return LandscapeI18n.t("Exported %d x %d, heights %.2f to %.2f") % [info.width, info.height, info.min, info.max]


func import_weightmap(path: String) -> String:
	if paint_layer.is_empty():
		return LandscapeI18n.t("Select a paint layer first.")
	var n := data.grid_size(paint_layer.kind)
	var rect := data.grid_bounds(n)
	var values := LandscapeIO.load_weightmap(path, rect.size)
	if values.is_empty():
		return LandscapeI18n.t("Could not read %s") % path.get_file()
	var paint = load(TOOLS_DIR + "paint_tool.gd").new().setup(0)
	paint.controller = self
	begin_record("Landscape Import Weightmap")
	paint.write_values(rect, values)
	end_record(paint_layer.kind, paint_layer.index, rect)
	refresh_layer_info()
	return LandscapeI18n.t("Imported weightmap into %s") % paint_layer.name


func export_weightmap(path: String) -> String:
	if paint_layer.is_empty():
		return LandscapeI18n.t("Select a paint layer first.")
	var paint = load(TOOLS_DIR + "paint_tool.gd").new().setup(0)
	paint.controller = self
	var n := data.grid_size(paint_layer.kind)
	var rect := data.grid_bounds(n)
	var err := LandscapeIO.export_weightmap(paint.read_values(rect), rect.size, path)
	return LandscapeI18n.t("Exported %s") % paint_layer.name if err == OK else LandscapeI18n.t("Export failed (%s)") % error_string(err)


func rebuild_terrain() -> void:
	if data != null and is_instance_valid(data.terrain):
		data.terrain.onUpdateTerrainSettings()
		_after_structure_change(landscape)


func save_landscape() -> int:
	return data.save_files() if data != null else 0


func ask_file(save: bool, filters: PackedStringArray, callback: Callable) -> void:
	_file_callback = callback
	_file_dialog.file_mode = EditorFileDialog.FILE_MODE_SAVE_FILE if save else EditorFileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.filters = filters
	_file_dialog.popup_file_dialog()


func _on_file_selected(path: String) -> void:
	if _file_callback.is_valid():
		_file_callback.call(path)


func _save_external_data() -> void:
	if landscape != null and data != null:
		data.save_files()
	var f := get_foliage(false)
	if f != null and f.data != null and f.data.resource_path != "" and not f.data.resource_path.contains("::"):
		ResourceSaver.save(f.data, f.data.resource_path)


func _get_unsaved_status(_for_scene: String) -> String:
	if data != null and data.has_pending_files():
		return LandscapeI18n.t("Save the edited landscape heights and layers?")
	return ""


func _open_new_landscape() -> void:
	_panel.open_new_landscape_dialog()


func create_landscape(settings: Dictionary) -> void:
	var root := EditorInterface.get_edited_scene_root()
	if root == null:
		return
	var parent: Node = root
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if selected.size() == 1 and selected[0] is Node3D and not selected[0].is_class("TerraBrush"):
		parent = selected[0]
	var terrain := LandscapeManage.new_landscape(settings)
	var hub: Node = terrain.get_node("Landscape")
	var ur := get_undo_redo()
	ur.create_action("Landscape New Landscape", UndoRedo.MERGE_DISABLE, root)
	ur.add_do_method(parent, "add_child", terrain, true)
	ur.add_do_method(terrain, "set_owner", root)
	ur.add_do_method(hub, "set_owner", root)
	ur.add_do_reference(terrain)
	ur.add_undo_method(parent, "remove_child", terrain)
	ur.commit_action()
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(hub)


func _add_hub_to_selection() -> void:
	var root := EditorInterface.get_edited_scene_root()
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if root == null or selected.size() != 1 or not selected[0].is_class("TerraBrush"):
		_panel.show_message("Select one TerraBrush node first, then use Project > Tools > Landscape: Add Editor To Selected TerraBrush.")
		return
	var terrain: Node = selected[0]
	for child in terrain.get_children():
		if child is Landscape:
			EditorInterface.get_selection().clear()
			EditorInterface.get_selection().add_node(child)
			return
	var hub := Landscape.new()
	hub.name = "Landscape"
	var ur := get_undo_redo()
	ur.create_action("Landscape Add Editor", UndoRedo.MERGE_DISABLE, root)
	ur.add_do_method(terrain, "add_child", hub, true)
	ur.add_do_method(hub, "set_owner", root)
	ur.add_do_reference(hub)
	ur.add_undo_method(terrain, "remove_child", hub)
	ur.commit_action()
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(hub)


func _load_state() -> void:
	var es := EditorInterface.get_editor_settings()
	var state = es.get_project_metadata(META_SECTION, "brush", {})
	if state is Dictionary:
		brush.load_state(state)
	var saved_mode = es.get_project_metadata(META_SECTION, "mode", LandscapeTool.Mode.SCULPT)
	mode = clampi(int(saved_mode), 0, 4)
	var list := get_tools(mode)
	tool = list[0] if not list.is_empty() else null
	var tool_state = es.get_project_metadata(META_SECTION, "tools", {})
	if tool_state is Dictionary:
		for m in tools.keys():
			for t in tools[m]:
				var s = tool_state.get(String(t.id))
				if s is Dictionary:
					for key in s.keys():
						if t.settings.has(key) and not key.begins_with("action_"):
							t.settings[key] = s[key]


func _save_state() -> void:
	var es := EditorInterface.get_editor_settings()
	es.set_project_metadata(META_SECTION, "brush", brush.save_state())
	es.set_project_metadata(META_SECTION, "mode", mode)
	var tool_state := {}
	for m in tools.keys():
		for t in tools[m]:
			var s := {}
			for key in t.settings.keys():
				if not String(key).begins_with("action_"):
					s[key] = t.settings[key]
			tool_state[String(t.id)] = s
	es.set_project_metadata(META_SECTION, "tools", tool_state)


func show_message(text: String) -> void:
	_panel.show_message(text)


func _add_child_undoable(parent: Node, node: Node, action: String) -> void:
	var root := EditorInterface.get_edited_scene_root()
	var ur := get_undo_redo()
	ur.create_action(action, UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_method(parent, "add_child", node, true)
	ur.add_do_method(node, "set_owner", root)
	ur.add_do_reference(node)
	ur.add_do_method(self, "_after_nodes_changed")
	ur.add_undo_method(parent, "remove_child", node)
	ur.add_undo_method(self, "_after_nodes_changed")
	ur.commit_action()


func _remove_child_undoable(node: Node, action: String) -> void:
	var root := EditorInterface.get_edited_scene_root()
	var parent := node.get_parent()
	var ur := get_undo_redo()
	ur.create_action(action, UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_method(parent, "remove_child", node)
	ur.add_do_method(self, "_after_nodes_changed")
	ur.add_undo_method(parent, "add_child", node, true)
	ur.add_undo_method(node, "set_owner", root)
	ur.add_undo_reference(node)
	ur.add_undo_method(self, "_after_nodes_changed")
	ur.commit_action()


func _after_nodes_changed() -> void:
	if not is_instance_valid(active_water) or not active_water.is_inside_tree():
		active_water = null
		water_drawing = false
	_panel.rebuild()
	redraw()


func get_foliage(create: bool) -> LandscapeFoliage:
	if landscape == null:
		return null
	for c in landscape.get_children():
		if c is LandscapeFoliage:
			c.ensure_data()
			return c
	if not create:
		return null
	var f := LandscapeFoliage.new()
	f.name = "Foliage"
	var fd := LandscapeFoliageData.new()
	var dp: String = data.terrain.dataPath if data != null else ""
	if dp != "":
		DirAccess.make_dir_recursive_absolute(dp)
		var path := dp.path_join("LandscapeFoliage.res")
		if not FileAccess.file_exists(path):
			ResourceSaver.save(fd, path)
		var loaded = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)
		if loaded is LandscapeFoliageData:
			fd = loaded
	f.data = fd
	_add_child_undoable(landscape, f, "Add Foliage")
	return f


func foliage_state(f: LandscapeFoliage) -> Array:
	var d := f.ensure_data()
	return [d.types.duplicate(), d.transforms.duplicate(), d.offsets.duplicate()]


func _apply_foliage_state(f: LandscapeFoliage, state: Array) -> void:
	if not is_instance_valid(f):
		return
	var d := f.ensure_data()
	d.types.assign(state[0])
	d.transforms.assign(state[1])
	d.offsets.assign(state[2])
	d.emit_changed()
	f._rebuild_all()
	foliage_active = foliage_active.filter(func(t): return t < d.types.size())
	_panel.refresh_foliage()


func add_foliage_type(res: Resource) -> void:
	if not (res is Mesh or res is PackedScene):
		show_message("Pick a Mesh or a scene (.tscn, .glb, .fbx) for the foliage type.")
		return
	var f := get_foliage(true)
	var before := foliage_state(f)
	var type := LandscapeFoliageType.new()
	type.source = res
	var size := Vector3.ZERO
	for part in type.get_parts():
		size = size.max((part[1] * (part[0] as Mesh).get_aabb()).size)
	if size.y > 3.0:
		type.density = 0.6
		type.radius = maxf(size.x, size.z) * 0.6
		type.collision_radius = clampf(minf(size.x, size.z) * 0.08, 0.2, 1.5)
		type.collision_height = size.y * 0.6
		type.cull_distance = 600.0
		type.slope_max = 30.0
	elif size.y < 0.8:
		type.density = 40.0
		type.radius = 0.25
		type.align_to_normal = 0.6
		type.cull_distance = 90.0
		type.cast_shadow = false
	var after := foliage_state(f)
	after[0].append(type)
	after[1].append(PackedFloat32Array())
	after[2].append(PackedFloat32Array())
	var ur := get_undo_redo()
	ur.create_action("Add Foliage Type", UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_method(self, "_apply_foliage_state", f, after)
	ur.add_undo_method(self, "_apply_foliage_state", f, before)
	ur.commit_action()
	foliage_active = [after[0].size() - 1]
	_panel.refresh_foliage()


func remove_foliage_type(index: int) -> void:
	var f := get_foliage(false)
	if f == null or index < 0 or index >= f.data.types.size():
		return
	var before := foliage_state(f)
	var after := foliage_state(f)
	after[0].remove_at(index)
	after[1].remove_at(index)
	after[2].remove_at(index)
	var ur := get_undo_redo()
	ur.create_action("Remove Foliage Type", UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_method(self, "_apply_foliage_state", f, after)
	ur.add_undo_method(self, "_apply_foliage_state", f, before)
	ur.commit_action()


func clear_foliage_type(index: int) -> void:
	var f := get_foliage(false)
	if f == null or index < 0 or index >= f.data.types.size():
		return
	var before := {index: f.data.snapshot(index)}
	f.data.restore(index, [PackedFloat32Array(), PackedFloat32Array()])
	f.rebuild_type(index)
	commit_foliage("Clear Foliage", before)


func commit_foliage(action: String, before: Dictionary) -> void:
	var f := get_foliage(false)
	if f == null or before.is_empty():
		return
	var after := {}
	for t in before.keys():
		after[t] = f.data.snapshot(t)
	var ur := get_undo_redo()
	ur.create_action(action, UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_method(self, "_restore_foliage", f, after)
	ur.add_undo_method(self, "_restore_foliage", f, before)
	ur.commit_action(false)
	_panel.refresh_foliage()


func _restore_foliage(f: LandscapeFoliage, states: Dictionary) -> void:
	if not is_instance_valid(f):
		return
	for t in states.keys():
		if t < f.data.types.size():
			f.data.restore(t, states[t])
			f.rebuild_type(t)
	_panel.refresh_foliage()


func get_water_bodies() -> Array:
	var out: Array = []
	if landscape == null:
		return out
	for node in landscape.get_children():
		if node is LandscapeWaterBody:
			out.append(node)
	return out


func create_water_body(kind: int, first_point: Vector3) -> void:
	var body := LandscapeWaterBody.new()
	body.name = "Lake" if kind == LandscapeWaterBody.Kind.LAKE else "River"
	body.kind = kind
	body.points = PackedVector3Array([landscape.to_local(first_point)])
	_add_child_undoable(landscape, body, "Add %s" % body.name)
	active_water = body
	water_drawing = true
	redraw()


func finish_water() -> void:
	water_drawing = false
	if is_instance_valid(active_water) and active_water.points.size() < (3 if active_water.kind == LandscapeWaterBody.Kind.LAKE else 2):
		show_message("That shape needs more points. It stays selected so you can keep editing it.")
	_panel.refresh_water()
	redraw()


func water_selection_changed() -> void:
	_panel.refresh_water()


func set_water_points(body: LandscapeWaterBody, before: PackedVector3Array, after: PackedVector3Array, action: String) -> void:
	var ur := get_undo_redo()
	ur.create_action(action, UndoRedo.MERGE_DISABLE, landscape)
	ur.add_do_property(body, "points", after)
	ur.add_undo_property(body, "points", before)
	ur.add_do_method(self, "redraw")
	ur.add_undo_method(self, "redraw")
	ur.commit_action()


func delete_water_body(body: LandscapeWaterBody) -> void:
	if not is_instance_valid(body):
		return
	if active_water == body:
		active_water = null
		water_drawing = false
	_remove_child_undoable(body, "Delete Water Body")


func carve_water(body: LandscapeWaterBody) -> String:
	if not is_instance_valid(body) or body.points.size() < 2:
		return LandscapeI18n.t("Select a finished lake or river first.")
	begin_record("Carve %s" % body.name)
	var result := LandscapeManage.carve_water(data, body)
	end_record(LandscapeData.Channel.HEIGHT, 0, result[0])
	if result[1] == 0:
		return LandscapeI18n.t("Nothing to carve: the water is outside the landscape or already below the surface.")
	return LandscapeI18n.t("Carved %d points for %s.") % [result[1], body.name]


func get_grass_nodes() -> Array:
	var out: Array = []
	if landscape == null:
		return out
	for node in landscape.get_children():
		if node is LandscapeGrass:
			out.append(node)
	return out


func set_grass_variation(node: LandscapeGrass, values: Dictionary, action: String) -> void:
	if node == null:
		return
	var before := node.variation()
	var ur := get_undo_redo()
	ur.create_action(action, UndoRedo.MERGE_DISABLE, landscape)
	for key: String in values:
		ur.add_do_property(node, key, values[key])
		ur.add_undo_property(node, key, before.get(key, values[key]))
	ur.commit_action()


func add_grass(layer: Dictionary, flowers_mesh: Mesh = null) -> void:
	var grass := LandscapeGrass.new()
	grass.name = "Grass"
	if layer.is_empty():
		grass.source = LandscapeGrass.Source.EVERYWHERE
	elif int(layer.kind) == LandscapeData.Channel.MASK:
		grass.source = LandscapeGrass.Source.MASK
		grass.mask_name = landscape.mask_layers[layer.index].name
		grass.name = "Grass" + String(grass.mask_name).to_pascal_case()
	else:
		grass.source = LandscapeGrass.Source.TEXTURE_LAYER
		grass.source_index = int(layer.index)
		grass.name = "Grass" + String(layer.name).to_pascal_case()
	if flowers_mesh != null:
		grass.blade_mesh = flowers_mesh
		grass.density = 2.0
	elif ResourceLoader.exists(Landscape.default_grass()):
		grass.apply_terrabrush_definition(load(Landscape.default_grass()))
	_add_child_undoable(landscape, grass, "Add Grass")


func add_flowers(layer: Dictionary, set_name: String) -> void:
	var path: String = str(Landscape.flower_sets().get(set_name, ""))
	if path == "" or not ResourceLoader.exists(path):
		show_message("That flower set is missing.")
		return
	var flowers := LandscapeGrass.new()
	flowers.name = "Flowers" + set_name
	if layer.is_empty():
		flowers.source = LandscapeGrass.Source.EVERYWHERE
	elif int(layer.kind) == LandscapeData.Channel.MASK:
		flowers.source = LandscapeGrass.Source.MASK
		flowers.mask_name = landscape.mask_layers[layer.index].name
	else:
		flowers.source = LandscapeGrass.Source.TEXTURE_LAYER
		flowers.source_index = int(layer.index)
	_add_child_undoable(landscape, flowers, "Add Flowers")
	flowers.flower_set = load(path)
	show_message("Flowers added. They grow in patches over the grass and share its wind, light and night.")


func add_clovers(layer: Dictionary) -> void:
	var clovers := LandscapeGrass.new()
	clovers.name = "Clovers"
	if layer.is_empty():
		clovers.source = LandscapeGrass.Source.EVERYWHERE
	elif int(layer.kind) == LandscapeData.Channel.MASK:
		clovers.source = LandscapeGrass.Source.MASK
		clovers.mask_name = landscape.mask_layers[layer.index].name
	else:
		clovers.source = LandscapeGrass.Source.TEXTURE_LAYER
		clovers.source_index = int(layer.index)
	_add_child_undoable(landscape, clovers, "Add Clovers")
	clovers.clover = true
	show_message("Clovers added. They grow low under the grass in soft patches and share its wind, light and night.")


func add_grass_from_foliage(index: int) -> void:
	var t := data.terrain
	if index < 0 or index >= t.foliages.size() or t.foliages[index] == null or t.foliages[index].definition == null:
		return
	var definition: Resource = t.foliages[index].definition
	var grass := LandscapeGrass.new()
	grass.name = "Grass" + definition.resource_path.get_file().get_basename().to_pascal_case()
	grass.source = LandscapeGrass.Source.FOLIAGE_LAYER
	grass.source_index = index
	grass.apply_terrabrush_definition(definition)
	_add_child_undoable(landscape, grass, "Add Grass From Foliage")


func create_puddles() -> void:
	if landscape.get_mask_index(&"puddles") < 0:
		add_mask_layer("puddles")
	for node in landscape.get_children():
		if node is LandscapePuddles:
			show_message("Puddles are already here. Paint the Puddles mask in Paint mode.")
			return
	var p := LandscapePuddles.new()
	p.name = "Puddles"
	_add_child_undoable(landscape, p, "Add Puddles")
	show_message("Puddles added. Paint the Puddles mask in Paint mode.")


func add_atmosphere(kind: String) -> void:
	for node in landscape.get_children():
		if (kind == "mist" and node is LandscapeMist) or (kind == "fireflies" and node is LandscapeFireflies) or (kind == "petals" and node is LandscapePetals) or (kind == "rain" and node is LandscapeRain) or (kind == "stars" and node is LandscapeStarShower) or (kind == "rays" and node is LandscapeGodRays) or (kind == "vapor" and node is LandscapeWaterVapor):
			show_message("This landscape already has it. Select it in the list to edit.")
			_panel.inspect(node)
			return
	var node: Node3D
	match kind:
		"mist":
			node = LandscapeMist.new()
			node.name = "Mist"
		"petals":
			node = LandscapePetals.new()
			node.name = "Petals"
		"rain":
			node = LandscapeRain.new()
			node.name = "Rain"
		"stars":
			node = LandscapeStarShower.new()
			node.name = "StarShower"
		"rays":
			node = LandscapeGodRays.new()
			node.name = "GodRays"
		"vapor":
			node = LandscapeWaterVapor.new()
			node.name = "WaterVapor"
		_:
			node = LandscapeFireflies.new()
			node.name = "Fireflies"
	_add_child_undoable(landscape, node, "Add %s" % node.name)
	match kind:
		"mist":
			show_message("Mist added. It is thickest at dawn and at night.")
		"petals":
			show_message("Petals added. They ride the grass wind and fly from impacts.")
		"vapor":
			show_message("Water vapor added. It rises from lakes at dawn and at night.")
		"rays":
			show_message("God rays added. They follow the sun and the moon through the day.")
		"stars":
			show_message("Star shower added. Fragments fall between night and deep night.")
		"rain":
			show_message("Rain added. It falls when the sky's weather rains, or with T if the scene has a LandscapeTester.")
		_:
			show_message("Fireflies added. They come out at dusk and at night.")


func add_test_kit() -> void:
	var root := EditorInterface.get_edited_scene_root()
	if root == null or landscape == null:
		return
	var added: Array = []
	var wanted := {"Mist": LandscapeMist, "Fireflies": LandscapeFireflies, "Petals": LandscapePetals, "Rain": LandscapeRain, "StarShower": LandscapeStarShower, "GodRays": LandscapeGodRays, "WaterVapor": LandscapeWaterVapor}
	for node_name in wanted.keys():
		var exists := false
		for node in landscape.get_children():
			if is_instance_of(node, wanted[node_name]):
				exists = true
		if not exists:
			var node: Node3D = wanted[node_name].new()
			node.name = node_name
			_add_child_undoable(landscape, node, "Add %s" % node_name)
			added.append(node_name)
	var has_tester := false
	for node in root.find_children("*", "", true, false):
		if node is LandscapeTester:
			has_tester = true
	if not has_tester:
		var tester := LandscapeTester.new()
		tester.name = "LandscapeTester"
		_add_child_undoable(root, tester, "Add Landscape Tester")
		added.append("LandscapeTester")
	show_message("Test kit ready. Play the scene: T rain, Q quality, 1 to 6 time of day, F fast time." if not added.is_empty() else "The test kit is already in this scene. Play it: T rain, Q quality, 1 to 6 time of day.")


func ensure_interaction() -> void:
	var root := EditorInterface.get_edited_scene_root()
	if root == null:
		return
	for node in root.find_children("*", "", true, false):
		if node is LandscapeInteraction:
			show_message("This scene already has a LandscapeInteraction.")
			return
	var field := LandscapeInteraction.new()
	field.name = "LandscapeInteraction"
	_add_child_undoable(root, field, "Add Landscape Interaction")
	show_message("Interaction added. Nodes in the grass_interactors group bend grass and ripple water.")


func inspect(object: Object) -> void:
	_panel.inspect(object)
