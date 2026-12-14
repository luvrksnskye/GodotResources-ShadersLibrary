# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Editor/landscape_panel.gd
@tool
extends VBoxContainer

const MODE_LABELS := ["Manage", "Sculpt", "Paint", "Foliage", "Water"]
const MODE_ICONS := [["Tools", "GridContainer"], ["CurveEdit", "Edit"], ["Paint", "CanvasItem", "Edit"], ["MultiMeshInstance3D", "Node3D"], ["WorldEnvironment", "Environment", "Node3D"]]
const MODE_COLORS := [Color(1.0, 0.82, 0.35), Color(0.45, 0.8, 1.0), Color(0.55, 1.0, 0.55), Color(0.95, 0.6, 0.85), Color(0.35, 0.75, 1.0)]
const BG := Color(0.07, 0.08, 0.1, 0.9)
const CARD := Color(0.12, 0.13, 0.16, 0.85)
const TEXT_DIM := Color(1, 1, 1, 0.6)

var controller

var _body: VBoxContainer
var _tool_box: VBoxContainer
var _brush_box: VBoxContainer
var _layer_box: VBoxContainer
var _manage_box: VBoxContainer
var _message: Label
var _mode_buttons: Array = []
var _tool_buttons := {}
var _brush_controls := {}
var _option_controls := {}
var _layer_list: ItemList
var _layer_details: Label
var _layer_view_check: CheckBox
var _new_dialog: ConfirmationDialog
var _new_fields := {}
var _foliage_list: ItemList
var _water_list: ItemList
var _grass_list: ItemList
var _inspector: EditorInspector
var _inspector_box: VBoxContainer
var _show_guide := true
var _folds := {"foliage": true, "grass": true, "water": true, "puddles": true, "details": true, "brush": true, "tool": true, "layers": true, "manage": true, "io": true, "resize": false, "shortcuts": false}


func _ready() -> void:
	size_flags_vertical = SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(280, 0)
	add_theme_constant_override("separation", 6)
	LandscapeI18n.ensure_loaded()
	if Engine.is_editor_hint():
		_show_guide = bool(EditorInterface.get_editor_settings().get_project_metadata(LandscapeI18n.META_SECTION, "guide", true))


func _t(text: String, context := "") -> String:
	return LandscapeI18n.t(text, context)


func _accent() -> Color:
	return MODE_COLORS[clampi(int(controller.mode), 0, 4)] if controller != null else MODE_COLORS[1]


func _icon(names: Array) -> Texture2D:
	var theme := EditorInterface.get_editor_theme()
	for n in names:
		if theme.has_icon(n, "EditorIcons"):
			return theme.get_icon(n, "EditorIcons")
	return null


func _tool_icon(t: LandscapeTool) -> Texture2D:
	if t.icon_path != "" and ResourceLoader.exists(t.icon_path):
		return load(t.icon_path)
	return _icon([t.icon_name, "Edit"])


func _box(bg: Color, border := Color(0, 0, 0, 0), bottom := 0, radius := 6, pad := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_bottom = bottom
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad * 0.6
	sb.content_margin_bottom = pad * 0.6
	return sb


func _card(parent: Control, bg := CARD, border := Color(0, 0, 0, 0), side := 0) -> VBoxContainer:
	var panel := PanelContainer.new()
	var sb := _box(bg)
	if side > 0:
		sb.border_color = border
		sb.border_width_left = side
	panel.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	parent.add_child(panel)
	return box


func _label(text: String, color := Color(1, 1, 1, 0.85), font_size := 0, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	if font_size > 0:
		l.add_theme_font_size_override("font_size", font_size)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _accent_button(b: BaseButton, color: Color) -> void:
	b.add_theme_stylebox_override("normal", _box(CARD, Color(0, 0, 0, 0), 0, 6, 6))
	b.add_theme_stylebox_override("hover", _box(CARD.lightened(0.12), Color(color.r, color.g, color.b, 0.5), 2, 6, 6))
	b.add_theme_stylebox_override("pressed", _box(Color(color.r, color.g, color.b, 0.22), color, 3, 6, 6))
	b.add_theme_stylebox_override("hover_pressed", _box(Color(color.r, color.g, color.b, 0.3), color, 3, 6, 6))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_pressed_color", color.lerp(Color.WHITE, 0.45))
	b.add_theme_color_override("font_hover_pressed_color", color.lerp(Color.WHITE, 0.45))


func rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_mode_buttons.clear()
	_tool_buttons.clear()
	_brush_controls.clear()
	_option_controls.clear()
	_tool_box = null
	_layer_list = null
	_layer_details = null
	_layer_view_check = null
	_foliage_list = null
	_water_list = null
	_grass_list = null
	_inspector = null
	_message = null
	_build_header()
	if controller == null or controller.landscape == null:
		_empty_state()
		return
	if controller.data == null or not controller.data.is_valid():
		var warn := _card(self, Color(0.3, 0.18, 0.08, 0.6), Color(1.0, 0.6, 0.3), 3)
		warn.add_child(_label(_t("This Landscape is not linked to a loaded TerraBrush terrain yet. Make it a child of a TerraBrush node or set terrain_path.")))
		return
	_build_modes()
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 6)
	scroll.add_child(_body)
	if _show_guide:
		_build_guide()
	_tool_box = VBoxContainer.new()
	_body.add_child(_tool_box)
	_brush_box = VBoxContainer.new()
	_body.add_child(_brush_box)
	_layer_box = VBoxContainer.new()
	_body.add_child(_layer_box)
	_manage_box = VBoxContainer.new()
	_body.add_child(_manage_box)
	_build_shortcuts()
	_build_status()
	rebuild_tool()
	if controller.mode == LandscapeTool.Mode.PAINT:
		_build_layers()
	if controller.mode == LandscapeTool.Mode.MANAGE:
		_build_manage()
	if controller.mode == LandscapeTool.Mode.FOLIAGE:
		_build_foliage()
	if controller.mode == LandscapeTool.Mode.WATER:
		_build_water()


func _build_header() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(BG, _accent(), 2, 6, 8))
	var header := HBoxContainer.new()
	panel.add_child(header)
	header.add_child(_label("LANDSCAPE", Color(0.88, 0.94, 1.0), 15, false))
	var target := _label("", TEXT_DIM, 0, false)
	target.size_flags_horizontal = SIZE_EXPAND_FILL
	target.clip_text = true
	target.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if controller != null and controller.landscape != null and controller.landscape.get_parent() != null:
		target.text = "  " + String(controller.landscape.get_parent().name)
	header.add_child(target)
	var help := Button.new()
	help.icon = _icon(["Help", "HelpSearch"])
	help.toggle_mode = true
	help.flat = true
	help.button_pressed = _show_guide
	help.tooltip_text = _t("Show the guide")
	help.toggled.connect(_set_guide)
	header.add_child(help)
	var language := Button.new()
	language.text = "ES" if LandscapeI18n.lang == "es" else "EN"
	language.tooltip_text = "%s: Español / English" % _t("Language")
	language.custom_minimum_size = Vector2(38, 0)
	_accent_button(language, _accent())
	language.pressed.connect(_toggle_language)
	header.add_child(language)
	add_child(panel)


func _toggle_language() -> void:
	LandscapeI18n.toggle()
	if is_instance_valid(_new_dialog):
		_new_dialog.queue_free()
	_new_dialog = null
	_new_fields.clear()
	rebuild()
	if controller != null:
		controller.update_overlays()


func _set_guide(on: bool) -> void:
	_show_guide = on
	if Engine.is_editor_hint():
		EditorInterface.get_editor_settings().set_project_metadata(LandscapeI18n.META_SECTION, "guide", on)
	rebuild.call_deferred()


func _build_modes() -> void:
	var group := ButtonGroup.new()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	for i in 5:
		var b := Button.new()
		b.text = _t(MODE_LABELS[i])
		b.icon = _icon(MODE_ICONS[i])
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.expand_icon = false
		b.clip_text = true
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = controller.mode == i
		b.custom_minimum_size = Vector2(0, 50)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 11)
		b.add_theme_color_override("icon_pressed_color", MODE_COLORS[i])
		b.tooltip_text = "%s\n%s" % [_t("%s mode (Shift+%d)") % [_t(MODE_LABELS[i]), i + 1], LandscapeI18n.long("mode:" + MODE_LABELS[i])]
		_accent_button(b, MODE_COLORS[i])
		b.pressed.connect(controller.set_mode.bind(i))
		row.add_child(b)
		_mode_buttons.append(b)
	add_child(row)
	var desc := _label(LandscapeI18n.long("mode:" + MODE_LABELS[controller.mode]), _accent().lerp(Color.WHITE, 0.35), 12)
	add_child(desc)


func _build_guide() -> void:
	var box := _card(_body, Color(0.1, 0.14, 0.2, 0.85), Color(0.5, 0.75, 1.0), 3)
	var top := HBoxContainer.new()
	var head := _label(_t("Getting Started"), Color(0.75, 0.88, 1.0), 13, false)
	head.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(head)
	var hide_button := Button.new()
	hide_button.text = _t("Hide")
	hide_button.flat = true
	hide_button.pressed.connect(_set_guide.bind(false))
	top.add_child(hide_button)
	box.add_child(top)
	box.add_child(_label(LandscapeI18n.long("guide"), Color(1, 1, 1, 0.82), 12))


func _build_shortcuts() -> void:
	var content := _section(_body, "shortcuts", _t("Shortcuts"))
	content.add_child(_label(LandscapeI18n.long("shortcuts"), Color(1, 1, 1, 0.75), 12))


func _build_status() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(BG, Color(0, 0, 0, 0), 0, 6, 8))
	_message = _label(_t("Changes: Ctrl+Z undoes them, saving the scene keeps them."), Color(0.75, 0.95, 0.8), 12)
	panel.add_child(_message)
	add_child(panel)


func _empty_state() -> void:
	var box := _card(self)
	box.add_child(_label(_t("Select a Landscape node to start editing."), Color(1, 1, 1, 0.9), 13))
	box.add_child(_label(_t("New terrain: Project > Tools > Landscape: New Landscape..."), TEXT_DIM))
	box.add_child(_label(_t("Existing TerraBrush: select it, then Project > Tools > Landscape: Add Editor To Selected TerraBrush."), TEXT_DIM))
	var create := Button.new()
	create.text = _t("New Landscape...")
	create.icon = _icon(["Add"])
	create.pressed.connect(open_new_landscape_dialog)
	box.add_child(create)
	if _show_guide:
		var guide := _card(self, Color(0.1, 0.14, 0.2, 0.85), Color(0.5, 0.75, 1.0), 3)
		guide.add_child(_label(_t("Getting Started"), Color(0.75, 0.88, 1.0), 13, false))
		guide.add_child(_label(LandscapeI18n.long("guide"), Color(1, 1, 1, 0.82), 12))


func rebuild_tool() -> void:
	if _tool_box == null:
		return
	for child in _tool_box.get_children():
		_tool_box.remove_child(child)
		child.queue_free()
	for child in _brush_box.get_children():
		_brush_box.remove_child(child)
		child.queue_free()
	_tool_buttons.clear()
	_option_controls.clear()
	_brush_controls.clear()
	var accent := _accent()
	var list: Array = controller.get_tools(controller.mode)
	if list.size() > 1:
		_tool_box.add_child(_label(_t("Tools").to_upper(), accent.lerp(Color.WHITE, 0.3), 11, false))
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 4)
		grid.add_theme_constant_override("v_separation", 4)
		var group := ButtonGroup.new()
		for i in list.size():
			var t: LandscapeTool = list[i]
			var b := Button.new()
			b.text = _t(t.title)
			b.icon = _tool_icon(t)
			b.expand_icon = false
			b.add_theme_constant_override("icon_max_width", 24)
			b.add_theme_font_size_override("font_size", 12)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			b.toggle_mode = true
			b.button_group = group
			b.button_pressed = controller.tool == t
			b.custom_minimum_size = Vector2(78, 54)
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.tooltip_text = "%s  (%d)\n%s" % [_t(t.title), (i + 1) % 10, _t(t.hint)]
			_accent_button(b, accent)
			b.pressed.connect(controller.set_tool.bind(t.id))
			grid.add_child(b)
			_tool_buttons[t.id] = b
		_tool_box.add_child(grid)
	var tool: LandscapeTool = controller.tool
	if tool == null:
		return
	_build_howto(tool, accent)
	if tool.uses_brush:
		_build_brush()
	var opts := tool.options()
	if not opts.is_empty():
		var content := _section(_brush_box, "tool", _t("%s Settings") % _t(tool.title))
		for option in opts:
			_option_row(content, tool, option)


func _build_howto(t: LandscapeTool, accent: Color) -> void:
	var box := _card(_brush_box, CARD, accent, 3)
	var top := HBoxContainer.new()
	var tool_icon := TextureRect.new()
	tool_icon.texture = _tool_icon(t)
	tool_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	tool_icon.modulate = accent
	top.add_child(tool_icon)
	var title_label := _label(_t(t.title), accent.lerp(Color.WHITE, 0.3), 14, false)
	title_label.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(title_label)
	top.add_child(_label(_t("How To Use"), TEXT_DIM, 11, false))
	box.add_child(top)
	box.add_child(_label(_t(t.hint), Color(1, 1, 1, 0.85), 12))
	var keys: Array = []
	if t.uses_brush and t.continuous:
		keys.append(["Left click + drag", "apply the tool"])
		keys.append(["Shift + drag", "invert (lower, erase)"])
		keys.append(["[  ]", "brush size"])
		keys.append(["Shift + [  ]", "strength"])
		keys.append(["Alt + [  ]", "falloff"])
	else:
		keys.append(["Left click", "use the tool"])
	keys.append(["Ctrl + Z", "undo"])
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 3)
	for pair in keys:
		var chip := _label(_t(pair[0]), Color(1, 1, 1, 0.92), 11, false)
		chip.add_theme_stylebox_override("normal", _box(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 0, 4, 5))
		chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(chip)
		var what := _label(_t(pair[1]), TEXT_DIM, 11, false)
		what.size_flags_horizontal = SIZE_EXPAND_FILL
		grid.add_child(what)
	box.add_child(grid)


func _section(parent: Control, key: String, text: String) -> VBoxContainer:
	var head := Button.new()
	head.text = text
	head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.icon = _icon(["GuiTreeArrowDown" if _folds.get(key, true) else "GuiTreeArrowRight"])
	head.add_theme_color_override("font_color", Color(0.82, 0.9, 1.0))
	head.add_theme_stylebox_override("normal", _box(Color(1, 1, 1, 0.05), Color(0, 0, 0, 0), 0, 5, 6))
	head.add_theme_stylebox_override("hover", _box(Color(1, 1, 1, 0.1), Color(0, 0, 0, 0), 0, 5, 6))
	head.add_theme_stylebox_override("pressed", _box(Color(1, 1, 1, 0.1), Color(0, 0, 0, 0), 0, 5, 6))
	head.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	parent.add_child(head)
	var content := VBoxContainer.new()
	content.visible = _folds.get(key, true)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_bottom", 4)
	margin.add_child(content)
	parent.add_child(margin)
	head.pressed.connect(func():
		_folds[key] = not _folds.get(key, true)
		content.visible = _folds[key]
		head.icon = _icon(["GuiTreeArrowDown" if _folds[key] else "GuiTreeArrowRight"]))
	return content


func _slider(label: String, min_v: float, max_v: float, step: float, value: float, on_change: Callable, exponential := false) -> EditorSpinSlider:
	var s := EditorSpinSlider.new()
	s.label = label
	s.min_value = min_v
	s.max_value = max_v
	s.step = step
	s.exp_edit = exponential
	s.allow_greater = true
	s.value = value
	s.size_flags_horizontal = SIZE_EXPAND_FILL
	s.value_changed.connect(on_change)
	return s


func _build_brush() -> void:
	var b: LandscapeBrush = controller.brush
	var content := _section(_brush_box, "brush", _t("Brush"))
	var shape := OptionButton.new()
	shape.add_icon_item(_icon(["CircleShape2D", "Sphere"]), _t("Circle"), 0)
	var names := b.alpha_names()
	for i in names.size():
		var tex := b.alpha_texture(i)
		shape.add_icon_item(tex, _t("Alpha: ") + names[i], i + 1)
	shape.select(b.alpha_index + 1)
	shape.item_selected.connect(func(i): b.alpha_index = i - 1)
	shape.add_theme_constant_override("icon_max_width", 20)
	content.add_child(_row(_t("Brush Type"), shape))
	var falloff := OptionButton.new()
	for f in ["Smooth", "Linear", "Spherical", "Tip"]:
		falloff.add_item(_t(f, "falloff"))
	falloff.select(b.falloff_type)
	falloff.item_selected.connect(func(i): b.falloff_type = i)
	content.add_child(_row(_t("Falloff Type"), falloff))
	_brush_controls["size"] = _slider(_t("Brush Size"), 1.0, 1024.0, 0.5, b.size, func(v): b.size = v, true)
	_brush_controls["strength"] = _slider(_t("Tool Strength"), 0.0, 1.0, 0.01, b.strength, func(v): b.strength = v)
	_brush_controls["falloff"] = _slider(_t("Brush Falloff"), 0.0, 1.0, 0.01, b.falloff, func(v): b.falloff = v)
	_brush_controls["spacing"] = _slider(_t("Spacing"), 0.02, 2.0, 0.01, b.spacing, func(v): b.spacing = v)
	for key in ["size", "strength", "falloff", "spacing"]:
		_brush_controls[key].tooltip_text = LandscapeI18n.long("tip:" + key)
		content.add_child(_brush_controls[key])
	if b.alpha_index >= 0:
		_brush_controls["rotation"] = _slider(_t("Alpha Rotation"), -180.0, 180.0, 1.0, rad_to_deg(b.alpha_rotation), func(v): b.alpha_rotation = deg_to_rad(v))
		content.add_child(_brush_controls["rotation"])


func _row(label_text: String, control: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := _label(label_text, Color(1, 1, 1, 0.8), 0, false)
	label.custom_minimum_size = Vector2(104, 0)
	label.clip_text = true
	label.tooltip_text = label_text
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(label)
	control.size_flags_horizontal = SIZE_EXPAND_FILL
	if control is OptionButton:
		control.fit_to_longest_item = false
		control.clip_text = true
		control.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(control)
	return row


func _option_row(parent: Control, t: LandscapeTool, option: Dictionary) -> void:
	var key: String = option.key
	var text := _t(option.label)
	match option.type:
		"float", "int":
			var s := _slider(text, option.min, option.max, option.step, float(t.settings[key]), func(v):
				t.settings[key] = int(v) if option.type == "int" else v
				controller.redraw())
			if option.type == "int":
				s.rounded = true
			parent.add_child(s)
			_option_controls[key] = s
		"bool":
			var c := CheckBox.new()
			c.text = text
			c.button_pressed = t.settings[key]
			c.toggled.connect(func(v):
				t.settings[key] = v
				controller.redraw())
			parent.add_child(c)
			_option_controls[key] = c
		"enum":
			var o := OptionButton.new()
			for item in option.items:
				o.add_item(_t(item))
			o.select(int(t.settings[key]))
			o.item_selected.connect(func(i):
				t.settings[key] = i
				controller.redraw())
			parent.add_child(_row(text, o))
			_option_controls[key] = o
		"button":
			var b := Button.new()
			b.text = text
			_accent_button(b, _accent())
			b.pressed.connect(controller.on_tool_action.bind(key))
			parent.add_child(b)


func refresh_brush() -> void:
	var b: LandscapeBrush = controller.brush
	for key in ["size", "strength", "falloff", "spacing"]:
		var s = _brush_controls.get(key)
		if is_instance_valid(s):
			s.set_value_no_signal(b.get(key))
	controller.update_overlays()


func refresh_options() -> void:
	var t: LandscapeTool = controller.tool
	if t == null:
		return
	for key in _option_controls.keys():
		var c = _option_controls[key]
		if not is_instance_valid(c):
			continue
		if c is EditorSpinSlider:
			c.set_value_no_signal(float(t.settings[key]))
		elif c is CheckBox:
			c.set_pressed_no_signal(t.settings[key])
		elif c is OptionButton:
			c.select(int(t.settings[key]))


func _buttons(parent: Control, specs: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	for spec in specs:
		var b := Button.new()
		b.text = _t(spec[0])
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.clip_text = true
		b.tooltip_text = _t(spec[2]) if spec.size() > 2 else b.text
		b.pressed.connect(spec[1])
		row.add_child(b)
	parent.add_child(row)
	return row


func _build_layers() -> void:
	var content := _section(_layer_box, "layers", _t("Target Layers"))
	_layer_list = ItemList.new()
	_layer_list.custom_minimum_size = Vector2(0, 170)
	_layer_list.fixed_icon_size = Vector2i(28, 28)
	_layer_list.item_selected.connect(controller.set_paint_layer)
	content.add_child(_layer_list)
	_layer_details = _label("", Color(1, 1, 1, 0.75))
	content.add_child(_layer_details)
	_layer_view_check = CheckBox.new()
	_layer_view_check.text = _t("Layer View (L)")
	_layer_view_check.tooltip_text = _t("Tint the terrain with the selected layer weight. Texture layers show while Alt is held.")
	_layer_view_check.button_pressed = controller.show_layer_view
	_layer_view_check.toggled.connect(controller.set_layer_view)
	content.add_child(_layer_view_check)
	_buttons(content, [
		["Fill", func(): controller.fill_layer(false), "Fill the whole landscape with this layer"],
		["Clear", func(): controller.fill_layer(true), "Clear this layer everywhere"],
		["Info", controller.refresh_layer_info, "Measure how much of the landscape each layer covers"],
	])
	var mask_row := HBoxContainer.new()
	var mask_name := LineEdit.new()
	mask_name.placeholder_text = _t("new mask (puddles, wetness...)")
	mask_name.size_flags_horizontal = SIZE_EXPAND_FILL
	mask_row.add_child(mask_name)
	var add := Button.new()
	add.icon = _icon(["Add"])
	add.tooltip_text = _t("Add a non weight-blended mask layer for grass, puddles or water modules")
	add.pressed.connect(func(): controller.add_mask_layer(mask_name.text))
	mask_row.add_child(add)
	var remove := Button.new()
	remove.icon = _icon(["Remove"])
	remove.tooltip_text = _t("Remove the selected mask layer")
	remove.pressed.connect(func():
		if not controller.paint_layer.is_empty() and controller.paint_layer.kind == LandscapeData.Channel.MASK:
			controller.remove_mask_layer(controller.paint_layer.index))
	mask_row.add_child(remove)
	content.add_child(mask_row)
	_buttons(content, [
		["Import Weightmap", func(): controller.ask_file(false, PackedStringArray(LandscapeIO.WEIGHT_FILTERS), func(p): show_message(controller.import_weightmap(p)))],
		["Export", func(): controller.ask_file(true, PackedStringArray(LandscapeIO.WEIGHT_FILTERS), func(p): show_message(controller.export_weightmap(p)))],
	])
	_fill_layer_list()


func _fill_layer_list() -> void:
	if _layer_list == null:
		return
	_layer_list.clear()
	for i in controller.paint_layers.size():
		var layer: Dictionary = controller.paint_layers[i]
		var icon: Texture2D = layer.get("icon")
		if icon == null:
			icon = _icon([layer.get("icon_name", "ImageTexture"), "ImageTexture"])
		var cov = controller.layer_info.get([layer.kind, layer.index])
		var text: String = _t(layer.name) if cov == null else "%s   %d%%" % [_t(layer.name), int(round(cov * 100.0))]
		_layer_list.add_item(text, icon)
		_layer_list.set_item_custom_fg_color(i, layer.color.lerp(Color.WHITE, 0.55))
		_layer_list.set_item_tooltip(i, _t(layer.blend))
		if not controller.paint_layer.is_empty() and controller.paint_layer.kind == layer.kind and controller.paint_layer.index == layer.index:
			_layer_list.select(i)
	if controller.paint_layers.is_empty():
		_layer_list.add_item(_t("No layers: assign textureSets on the TerraBrush node"))
		_layer_list.set_item_disabled(0, true)


func refresh_layer_details() -> void:
	_fill_layer_list()
	if _layer_details == null:
		return
	var layer: Dictionary = controller.paint_layer
	if layer.is_empty():
		_layer_details.text = _t("Pick a layer to paint.")
		return
	var cov = controller.layer_info.get([layer.kind, layer.index])
	_layer_details.text = _t("%s\nBlend: %s%s") % [_t(layer.name), _t(layer.blend), "" if cov == null else _t("\nCoverage: %.1f%%") % (cov * 100.0)]
	if _layer_view_check != null:
		_layer_view_check.set_pressed_no_signal(controller.show_layer_view)


func _build_manage() -> void:
	var d: LandscapeData = controller.data
	var content := _section(_manage_box, "manage", _t("Landscape"))
	var bounds := d.local_bounds()
	var stats := GridContainer.new()
	stats.columns = 2
	stats.add_theme_constant_override("h_separation", 10)
	for pair in [
		["Zones", str(d.zone_list.size())],
		["Zone size", str(d.zones_size)],
		["Resolution", str(d.resolution)],
		["Height grid", "%d %s" % [d.height_size, _t("px per zone")]],
		["World size", "%.0f x %.0f m" % [bounds.size.x, bounds.size.y]],
		["Texture layers", str(d.texture_count)],
		["Foliage", str(d.foliage_count)],
		["Masks", str(d.masks.size())],
	]:
		stats.add_child(_label(_t(pair[0]), TEXT_DIM, 0, false))
		stats.add_child(_label(pair[1], Color(1, 1, 1, 0.9), 0, false))
	content.add_child(stats)
	_buttons(content, [["New...", open_new_landscape_dialog], ["Rebuild", controller.rebuild_terrain], ["Save Data", func(): show_message(_t("Saved %d landscape files.") % controller.save_landscape())]])
	var quality := OptionButton.new()
	for q in ["Low", "Medium", "High", "Ultra"]:
		quality.add_item(_t(q, "quality"))
	quality.select(Landscape.get_quality())
	quality.tooltip_text = _t("Preview the landscape at another quality. Games set it with Landscape.set_quality or the rendering/landscape/quality project setting.")
	quality.item_selected.connect(func(i): Landscape.set_quality(get_tree(), i))
	content.add_child(_row(_t("Quality"), quality))
	var resize := _section(_manage_box, "resize", _t("Change Zone Size"))
	var size_box := SpinBox.new()
	size_box.min_value = 17
	size_box.max_value = 4097
	size_box.value = d.zones_size
	resize.add_child(_row(_t("Zone Size"), size_box))
	var res_box := OptionButton.new()
	for r in [1, 2, 4, 8]:
		res_box.add_item(str(r), r)
	res_box.select([1, 2, 4, 8].find(d.resolution) if [1, 2, 4, 8].has(d.resolution) else 0)
	resize.add_child(_row(_t("Resolution"), res_box))
	var method := OptionButton.new()
	method.add_item(_t("Resample (stretch)"))
	method.add_item(_t("Crop / Extend (keep detail)"))
	resize.add_child(_row(_t("Method"), method))
	var apply := Button.new()
	apply.text = _t("Apply")
	_accent_button(apply, _accent())
	apply.pressed.connect(func():
		var msg: String = controller.resize_landscape(int(size_box.value), res_box.get_item_id(res_box.selected), method.selected == 1)
		show_message(msg if msg != "" else "Landscape resized. Undo with Ctrl+Z."))
	resize.add_child(apply)
	var io := _section(_manage_box, "io", _t("Import / Export Heightmap"))
	var low := _slider(_t("Import Min"), -4000.0, 4000.0, 0.01, 0.0, func(_v): pass)
	low.allow_lesser = true
	var high := _slider(_t("Import Max"), -4000.0, 4000.0, 0.01, 100.0, func(_v): pass)
	var offset := _slider(_t("Height Offset"), -4000.0, 4000.0, 0.01, 0.0, func(_v): pass)
	offset.allow_lesser = true
	for s in [low, high, offset]:
		io.add_child(s)
	io.add_child(_label(_t("Min and Max scale normalized files (R16, PNG). EXR keeps its real heights."), Color(1, 1, 1, 0.55)))
	_buttons(io, [
		["Import...", func(): controller.ask_file(false, PackedStringArray(LandscapeIO.IMPORT_HEIGHT_FILTERS), func(p): show_message(controller.import_heightmap(p, low.value, high.value, offset.value)))],
		["Export...", func(): controller.ask_file(true, PackedStringArray(LandscapeIO.HEIGHT_FILTERS), func(p): show_message(controller.export_heightmap(p)))],
	])


func show_message(text: String) -> void:
	if is_instance_valid(_message):
		_message.text = _t(text)
	else:
		print("Landscape: ", text)


func open_new_landscape_dialog() -> void:
	if _new_dialog == null:
		_new_dialog = ConfirmationDialog.new()
		_new_dialog.title = _t("New Landscape")
		_new_dialog.ok_button_text = _t("Create")
		var box := VBoxContainer.new()
		box.custom_minimum_size = Vector2(380, 0)
		_new_fields.name = LineEdit.new()
		_new_fields.name.text = "Terrain"
		box.add_child(_row(_t("Name"), _new_fields.name))
		_new_fields.zones_size = SpinBox.new()
		_new_fields.zones_size.min_value = 17
		_new_fields.zones_size.max_value = 4097
		_new_fields.zones_size.value = 257
		box.add_child(_row(_t("Zone Size"), _new_fields.zones_size))
		_new_fields.zones_x = SpinBox.new()
		_new_fields.zones_x.min_value = 1
		_new_fields.zones_x.max_value = 16
		_new_fields.zones_x.value = 2
		box.add_child(_row(_t("Zones X"), _new_fields.zones_x))
		_new_fields.zones_z = SpinBox.new()
		_new_fields.zones_z.min_value = 1
		_new_fields.zones_z.max_value = 16
		_new_fields.zones_z.value = 2
		box.add_child(_row(_t("Zones Z"), _new_fields.zones_z))
		_new_fields.base_height = SpinBox.new()
		_new_fields.base_height.min_value = -1000
		_new_fields.base_height.max_value = 1000
		_new_fields.base_height.step = 0.1
		box.add_child(_row(_t("Base Height"), _new_fields.base_height))
		_new_fields.data_path = LineEdit.new()
		box.add_child(_row(_t("Data Folder"), _new_fields.data_path))
		_new_fields.textures = EditorResourcePicker.new()
		_new_fields.textures.base_type = "TextureSetsResource"
		box.add_child(_row(_t("Texture Sets"), _new_fields.textures))
		_new_fields.toon = CheckBox.new()
		_new_fields.toon.text = _t("Use the painterly toon terrain material")
		_new_fields.toon.button_pressed = true
		box.add_child(_new_fields.toon)
		_new_dialog.add_child(box)
		_new_dialog.confirmed.connect(_on_new_confirmed)
		EditorInterface.get_base_control().add_child(_new_dialog)
	var root := EditorInterface.get_edited_scene_root()
	var base := root.scene_file_path.get_base_dir() if root != null and root.scene_file_path != "" else "res://"
	_new_fields.data_path.text = base.path_join("TerrainData_" + _new_fields.name.text.to_snake_case())
	_new_dialog.popup_centered()


func _on_new_confirmed() -> void:
	if EditorInterface.get_edited_scene_root() == null:
		show_message("Open a 3D scene first.")
		return
	controller.create_landscape({
		"name": _new_fields.name.text,
		"zones_size": int(_new_fields.zones_size.value),
		"zones": Vector2i(int(_new_fields.zones_x.value), int(_new_fields.zones_z.value)),
		"base_height": _new_fields.base_height.value,
		"data_path": _new_fields.data_path.text,
		"texture_sets": _new_fields.textures.edited_resource,
		"toon_material": _new_fields.toon.button_pressed,
	})


func inspect(object: Object) -> void:
	if not is_instance_valid(_inspector):
		return
	_inspector.edit(object)
	_inspector_box.visible = object != null


func _build_inspector(parent: Control) -> void:
	var content := _section(parent, "details", _t("Details"))
	_inspector_box = content
	_inspector = EditorInspector.new()
	_inspector.custom_minimum_size = Vector2(0, 320)
	_inspector.size_flags_vertical = SIZE_EXPAND_FILL
	content.add_child(_inspector)
	_inspector_box.visible = false


func _build_foliage() -> void:
	var content := _section(_manage_box, "foliage", _t("Foliage Types"))
	_foliage_list = ItemList.new()
	_foliage_list.select_mode = ItemList.SELECT_MULTI
	_foliage_list.custom_minimum_size = Vector2(0, 160)
	_foliage_list.fixed_icon_size = Vector2i(40, 40)
	_foliage_list.icon_mode = ItemList.ICON_MODE_LEFT
	_foliage_list.multi_selected.connect(func(_i, _s): _on_foliage_selection())
	_foliage_list.set_drag_forwarding(Callable(), _can_drop_files, _drop_files)
	_foliage_list.tooltip_text = _t("Selected types are the ones you paint. Drop meshes or scenes here to add them.")
	content.add_child(_foliage_list)
	var picker := EditorResourcePicker.new()
	picker.base_type = "Mesh,PackedScene"
	picker.size_flags_horizontal = SIZE_EXPAND_FILL
	picker.resource_changed.connect(func(res):
		if res != null:
			controller.add_foliage_type(res)
			picker.edited_resource = null)
	content.add_child(_row(_t("Add Type"), picker))
	_buttons(content, [["Add Selected Files", _add_selected_files], ["Remove", _remove_foliage], ["Clear Instances", _clear_foliage]])
	var grass := _section(_manage_box, "grass", _t("Procedural Grass and Flowers"))
	grass.add_child(_label(_t("Grass grows on its own wherever a layer is painted, bends around characters and follows sculpting live."), TEXT_DIM))
	var source := OptionButton.new()
	source.add_item(_t("Everywhere"))
	for layer in controller.paint_layers:
		if int(layer.kind) == LandscapeData.Channel.SPLAT or int(layer.kind) == LandscapeData.Channel.MASK:
			source.add_item(_t(layer.name))
			source.set_item_metadata(source.item_count - 1, layer)
	grass.add_child(_row(_t("Grows On"), source))
	var flower := EditorResourcePicker.new()
	flower.base_type = "Mesh"
	grass.add_child(_row(_t("Flower Mesh"), flower))
	var add_grass := Button.new()
	add_grass.text = _t("Add Grass")
	add_grass.icon = _icon(["Add"])
	_accent_button(add_grass, _accent())
	add_grass.pressed.connect(func():
		var meta = source.get_item_metadata(source.selected)
		controller.add_grass(meta if meta is Dictionary else {}, flower.edited_resource))
	grass.add_child(add_grass)
	var flower_set := OptionButton.new()
	for set_name in Landscape.flower_sets().keys():
		flower_set.add_item(_t(set_name, "flowers"))
		flower_set.set_item_metadata(flower_set.item_count - 1, set_name)
	grass.add_child(_row(_t("Flower Set"), flower_set))
	var add_flowers := Button.new()
	add_flowers.text = _t("Add Flowers")
	add_flowers.icon = _icon(["Add"])
	_accent_button(add_flowers, _accent())
	add_flowers.pressed.connect(func():
		var meta = source.get_item_metadata(source.selected)
		controller.add_flowers(meta if meta is Dictionary else {}, String(flower_set.get_item_metadata(flower_set.selected))))
	grass.add_child(add_flowers)
	var add_clovers := Button.new()
	add_clovers.text = _t("Add Clovers")
	add_clovers.icon = _icon(["Add"])
	_accent_button(add_clovers, _accent())
	add_clovers.pressed.connect(func():
		var meta = source.get_item_metadata(source.selected)
		controller.add_clovers(meta if meta is Dictionary else {}))
	grass.add_child(add_clovers)
	var t: Node3D = controller.data.terrain
	if t.foliages.size() > 0:
		var from := OptionButton.new()
		for i in t.foliages.size():
			var f = t.foliages[i]
			var label := "%s %d" % [_t("Foliage"), i]
			if f != null and f.definition != null and f.definition.resource_path != "":
				label = f.definition.resource_path.get_file().get_basename().capitalize()
			from.add_item(label, i)
		grass.add_child(_row(_t("Same As"), from))
		var copy := Button.new()
		copy.text = _t("Add Grass From TerraBrush Foliage")
		copy.clip_text = true
		copy.tooltip_text = _t("Same mesh, colors and painted areas as this map's TerraBrush grass, drawn with the Landscape grass (trails, LOD, GPU).")
		copy.pressed.connect(func(): controller.add_grass_from_foliage(from.get_selected_id()))
		grass.add_child(copy)
	_grass_list = ItemList.new()
	_grass_list.custom_minimum_size = Vector2(0, 70)
	_grass_list.item_selected.connect(func(i): inspect(controller.get_grass_nodes()[i]))
	grass.add_child(_grass_list)
	var remove_grass := Button.new()
	remove_grass.text = _t("Remove Selected Grass")
	remove_grass.pressed.connect(func():
		var sel := _grass_list.get_selected_items()
		if not sel.is_empty():
			controller._remove_child_undoable(controller.get_grass_nodes()[sel[0]], "Remove Grass"))
	grass.add_child(remove_grass)
	grass.add_child(_label(_t("Natural variation: each clump gets its own size, width, tilt, slope alignment and depth in the ground, like painted foliage. Fine-tune it in Details > Natural Variation."), TEXT_DIM))
	_buttons(grass, [["Natural Look", _grass_look.bind(true), "Gives the selected grass the natural variation that suits it (grass, flowers or clovers). One undo step."], ["Even Look", _grass_look.bind(false), "Every clump the same size, upright and resting on the ground, as before. One undo step."]])
	var air := _section(_manage_box, "atmosphere", _t("Atmosphere"))
	air.add_child(_label(_t("Low mist that hugs the ground, and fireflies at night. Both follow the camera and the sky's time of day."), TEXT_DIM))
	_buttons(air, [["Add Mist", controller.add_atmosphere.bind("mist")], ["Add Fireflies", controller.add_atmosphere.bind("fireflies")], ["Add Petals", controller.add_atmosphere.bind("petals")]])
	_buttons(air, [["Add Rain", controller.add_atmosphere.bind("rain")], ["Add Star Shower", controller.add_atmosphere.bind("stars")], ["Add God Rays", controller.add_atmosphere.bind("rays")], ["Add Water Vapor", controller.add_atmosphere.bind("vapor")], ["Add Test Kit", controller.add_test_kit, "Adds mist, fireflies, petals, rain and a tester with keys to try everything while playing"]])
	for node in controller.landscape.get_children():
		if node is LandscapeMist or node is LandscapeFireflies or node is LandscapePetals or node is LandscapeRain or node is LandscapeStarShower or node is LandscapeGodRays or node is LandscapeWaterVapor:
			var edit := Button.new()
			edit.text = "%s %s" % [_t("Edit"), node.name]
			edit.pressed.connect(inspect.bind(node))
			air.add_child(edit)
	_build_inspector(_manage_box)
	refresh_foliage()


func _grass_look(natural: bool) -> void:
	var nodes: Array = controller.get_grass_nodes()
	var sel := _grass_list.get_selected_items() if is_instance_valid(_grass_list) else PackedInt32Array()
	var g: LandscapeGrass = null
	if not sel.is_empty() and sel[0] < nodes.size():
		g = nodes[sel[0]]
	elif nodes.size() == 1:
		g = nodes[0]
	if g == null:
		show_message("Select a grass in the list first.")
		return
	controller.set_grass_variation(g, g.natural_preset() if natural else g.even_preset(), "Grass Natural Look" if natural else "Grass Even Look")
	inspect(g)
	show_message((_t("Natural look on %s. Edit it in Details > Natural Variation.") % g.name) if natural else (_t("Even look on %s.") % g.name))


func refresh_foliage() -> void:
	if not is_instance_valid(_foliage_list):
		return
	_foliage_list.clear()
	var f = controller.get_foliage(false)
	if f != null and f.data != null:
		for i in f.data.types.size():
			var type: LandscapeFoliageType = f.data.types[i]
			if type == null:
				_foliage_list.add_item(_t("(empty)"))
				continue
			_foliage_list.add_item("%s   %d" % [type.label(), f.data.count(i)], _icon(["MeshInstance3D"]))
			if type.source != null and type.source.resource_path != "":
				EditorInterface.get_resource_previewer().queue_resource_preview(type.source.resource_path, self, "_on_foliage_preview", i)
			if controller.foliage_active.has(i):
				_foliage_list.select(i, false)
	if _foliage_list.item_count == 0:
		_foliage_list.add_item(_t("Drop meshes or scenes here, or use Add Type"))
		_foliage_list.set_item_disabled(0, true)
	if is_instance_valid(_grass_list):
		_grass_list.clear()
		for g in controller.get_grass_nodes():
			_grass_list.add_item(g.name, _icon(["MultiMeshInstance3D"]))


func _on_foliage_preview(_path: String, _preview: Texture2D, thumbnail: Texture2D, index) -> void:
	if is_instance_valid(_foliage_list) and index < _foliage_list.item_count and thumbnail != null:
		_foliage_list.set_item_icon(index, thumbnail)


func _on_foliage_selection() -> void:
	var sel := _foliage_list.get_selected_items()
	controller.foliage_active = Array(sel)
	var f = controller.get_foliage(false)
	if f != null and not sel.is_empty() and sel[0] < f.data.types.size():
		inspect(f.data.types[sel[0]])
	controller.redraw()


func _can_drop_files(_pos: Vector2, data) -> bool:
	return data is Dictionary and data.get("type") == "files"


func _drop_files(_pos: Vector2, data) -> void:
	for path in data.files:
		var res = load(path)
		if res is Mesh or res is PackedScene:
			controller.add_foliage_type(res)


func _add_selected_files() -> void:
	var added := 0
	for path in EditorInterface.get_selected_paths():
		if ResourceLoader.exists(path):
			var res = load(path)
			if res is Mesh or res is PackedScene:
				controller.add_foliage_type(res)
				added += 1
	show_message(_t("Added %d foliage types.") % added if added > 0 else "Select meshes or scenes in the FileSystem dock first.")


func _remove_foliage() -> void:
	var sel := _foliage_list.get_selected_items()
	if sel.is_empty():
		return
	inspect(null)
	controller.remove_foliage_type(sel[0])


func _clear_foliage() -> void:
	for i in _foliage_list.get_selected_items():
		controller.clear_foliage_type(i)


func _build_water() -> void:
	var content := _section(_manage_box, "water", _t("Water Bodies"))
	_water_list = ItemList.new()
	_water_list.custom_minimum_size = Vector2(0, 110)
	_water_list.item_selected.connect(func(i):
		controller.active_water = controller.get_water_bodies()[i]
		controller.water_drawing = false
		inspect(controller.active_water)
		controller.redraw())
	content.add_child(_water_list)
	_buttons(content, [
		["Carve Terrain", func(): show_message(controller.carve_water(controller.active_water)), "Dig the bed and raise the banks under the selected water"],
		["Finish", controller.finish_water, "Close the shape you are drawing"],
		["Delete", func(): controller.delete_water_body(controller.active_water), "Delete the selected lake or river"],
	])
	var puddles := _section(_manage_box, "puddles", _t("Puddles and Interaction"))
	puddles.add_child(_label(_t("Puddles read the Puddles mask. Interaction lets nodes in the grass_interactors group bend grass and ripple water and puddles."), TEXT_DIM))
	_buttons(puddles, [["Add Puddles", controller.create_puddles], ["Add Interaction", controller.ensure_interaction]])
	for node in controller.landscape.get_children():
		if node is LandscapePuddles:
			var edit := Button.new()
			edit.text = _t("Edit Puddles")
			edit.pressed.connect(inspect.bind(node))
			puddles.add_child(edit)
	_build_inspector(_manage_box)
	refresh_water()


func refresh_water() -> void:
	if not is_instance_valid(_water_list):
		return
	_water_list.clear()
	var bodies: Array = controller.get_water_bodies()
	for i in bodies.size():
		var b: LandscapeWaterBody = bodies[i]
		_water_list.add_item(_t("%s   %d points") % [b.name, b.points.size()], _icon(["WorldEnvironment", "Node3D"]))
		if b == controller.active_water:
			_water_list.select(i)
	if bodies.is_empty():
		_water_list.add_item(_t("Use Lake or River and click on the terrain"))
		_water_list.set_item_disabled(0, true)
	if is_instance_valid(controller.active_water):
		inspect(controller.active_water)
