# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/dj_audio/audio_dock.gd
@tool
extends TabContainer

const EXTS: Array[String] = ["ogg", "mp3", "wav"]

var library: AudioLibrary
var _files: PackedStringArray = []
var _file_list: ItemList
var _id: LineEdit
var _output: OptionButton
var _tags: LineEdit
var _volume: SpinBox
var _pitch_lo: SpinBox
var _pitch_hi: SpinBox
var _loop: CheckBox
var _one_each: CheckBox
var _search: LineEdit
var _tree: Tree
var _preview: AudioStreamPlayer
var _outputs_box: VBoxContainer
var _new_bus: LineEdit


func _ready() -> void:
	custom_minimum_size = Vector2(260, 420)
	_preview = AudioStreamPlayer.new()
	add_child(_preview)
	_load_library()
	_build_create()
	_build_collection()
	_build_outputs()
	set_tab_title(0, "Create")
	set_tab_title(1, "Collection")
	set_tab_title(2, "Outputs")
	tab_changed.connect(func(_i: int) -> void: _refresh())
	_refresh()


func _load_library() -> void:
	library = AudioLibrary.load_default()


func _save() -> void:
	var p := AudioLibrary.path()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(p.get_base_dir()))
	ResourceSaver.save(library, p)


func _box(parent: Control) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	return v


func _row(parent: Control, label: String, field: Control) -> void:
	var h := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.custom_minimum_size.x = 70
	h.add_child(l)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(field)
	parent.add_child(h)


func _spin(lo: float, hi: float, step: float, value: float) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = value
	return s


func _build_create() -> void:
	var v := _box(self)
	var hint := Label.new()
	hint.text = "Drag audio files here from the FileSystem, or select them there and press Use selected."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(hint)
	_file_list = ItemList.new()
	_file_list.custom_minimum_size.y = 120
	_file_list.set_drag_forwarding(Callable(), _can_drop_data, _drop_data)
	v.add_child(_file_list)
	var h := HBoxContainer.new()
	var use := Button.new()
	use.text = "Use selected"
	use.pressed.connect(_use_selected)
	h.add_child(use)
	var clear := Button.new()
	clear.text = "Clear"
	clear.pressed.connect(_clear_files)
	h.add_child(clear)
	v.add_child(h)
	_id = LineEdit.new()
	_id.placeholder_text = "hit, ui_pop, music_street..."
	_row(v, "Name", _id)
	_output = OptionButton.new()
	_row(v, "Output", _output)
	_tags = LineEdit.new()
	_tags.placeholder_text = "combat, ui, music"
	_row(v, "Tags", _tags)
	_volume = _spin(-40.0, 12.0, 0.5, 0.0)
	_row(v, "Volume dB", _volume)
	_pitch_lo = _spin(0.5, 2.0, 0.01, 1.0)
	_row(v, "Pitch from", _pitch_lo)
	_pitch_hi = _spin(0.5, 2.0, 0.01, 1.0)
	_row(v, "Pitch to", _pitch_hi)
	_loop = CheckBox.new()
	_loop.text = "Loop"
	v.add_child(_loop)
	_one_each = CheckBox.new()
	_one_each.text = "One entry per file (named after the file)"
	v.add_child(_one_each)
	var make := Button.new()
	make.text = "Create audio"
	make.pressed.connect(_create)
	v.add_child(make)


func _build_collection() -> void:
	var v := VBoxContainer.new()
	add_child(v)
	_search = LineEdit.new()
	_search.placeholder_text = "Search name or tag"
	_search.text_changed.connect(func(_t: String) -> void: _fill_tree())
	v.add_child(_search)
	_tree = Tree.new()
	_tree.columns = 3
	_tree.hide_root = true
	_tree.column_titles_visible = true
	_tree.set_column_title(0, "Name")
	_tree.set_column_title(1, "Output")
	_tree.set_column_title(2, "Clips")
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree.item_activated.connect(_edit_selected)
	v.add_child(_tree)
	var h := HBoxContainer.new()
	for pair: Array in [["Play", _play_selected], ["Stop", func() -> void: _preview.stop()], ["Edit", _edit_selected], ["Delete", _delete_selected]]:
		var b := Button.new()
		b.text = String(pair[0])
		b.pressed.connect(pair[1])
		h.add_child(b)
	v.add_child(h)


func _build_outputs() -> void:
	var v := _box(self)
	_outputs_box = VBoxContainer.new()
	v.add_child(_outputs_box)
	var h := HBoxContainer.new()
	_new_bus = LineEdit.new()
	_new_bus.placeholder_text = "New output name"
	_new_bus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(_new_bus)
	var add := Button.new()
	add.text = "Add"
	add.pressed.connect(_add_bus)
	h.add_child(add)
	v.add_child(h)
	var save := Button.new()
	save.text = "Save outputs"
	save.pressed.connect(func() -> void: ResourceSaver.save(AudioServer.generate_bus_layout(), str(ProjectSettings.get_setting("audio/buses/default_bus_layout", "res://default_bus_layout.tres"))))
	v.add_child(save)


func _refresh() -> void:
	_output.clear()
	for i in AudioServer.bus_count:
		_output.add_item(AudioServer.get_bus_name(i))
	_output.select(maxi(_bus_index(&"SFX"), 0))
	_fill_tree()
	_fill_outputs()


func _bus_index(bus_name: StringName) -> int:
	for i in AudioServer.bus_count:
		if AudioServer.get_bus_name(i) == bus_name:
			return i
	return -1


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("type") in ["files", "files_and_dirs"]


func _drop_data(_at: Vector2, data: Variant) -> void:
	for f: String in data.get("files", []):
		_take(f)
	_show_files()


func _clear_files() -> void:
	_files.clear()
	_show_files()


func _use_selected() -> void:
	for f: String in EditorInterface.get_selected_paths():
		_take(f)
	_show_files()


func _take(path: String) -> void:
	if DirAccess.dir_exists_absolute(path):
		for f: String in DirAccess.get_files_at(path):
			_take(path.path_join(f))
		return
	if path.get_extension().to_lower() in EXTS and not _files.has(path):
		_files.append(path)


func _show_files() -> void:
	_file_list.clear()
	for f: String in _files:
		_file_list.add_item(f.get_file())
	if _id.text.is_empty() and not _files.is_empty():
		_id.text = _files[0].get_file().get_basename().to_snake_case()


func _entry_for(paths: PackedStringArray) -> AudioEntry:
	var e := AudioEntry.new()
	for p: String in paths:
		var st := load(p) as AudioStream
		if st:
			e.clips.append(st)
	e.output = StringName(_output.get_item_text(_output.selected)) if _output.selected >= 0 else &"SFX"
	e.volume_db = _volume.value
	e.pitch_min = _pitch_lo.value
	e.pitch_max = _pitch_hi.value
	e.loop = _loop.button_pressed
	var tags: PackedStringArray = []
	for t: String in _tags.text.split(",", false):
		tags.append(t.strip_edges())
	e.tags = tags
	return e


func _create() -> void:
	if _files.is_empty():
		return
	if _one_each.button_pressed:
		for f: String in _files:
			library.add(StringName(f.get_file().get_basename().to_snake_case()), _entry_for(PackedStringArray([f])))
	else:
		var id := _id.text.strip_edges().to_snake_case()
		if id.is_empty():
			return
		library.add(StringName(id), _entry_for(_files))
	_save()
	_files.clear()
	_id.text = ""
	_show_files()
	_fill_tree()


func _fill_tree() -> void:
	if _tree == null:
		return
	_tree.clear()
	var root := _tree.create_item()
	var q := _search.text.strip_edges().to_lower()
	for id: StringName in library.ids():
		var e := library.entry(id)
		if e == null:
			continue
		if q != "" and not String(id).to_lower().contains(q) and not ",".join(e.tags).to_lower().contains(q):
			continue
		var it := _tree.create_item(root)
		it.set_text(0, String(id))
		it.set_text(1, String(e.output))
		it.set_text(2, str(e.clips.size()))
		it.set_metadata(0, id)


func _selected_id() -> StringName:
	var it := _tree.get_selected()
	return StringName(it.get_metadata(0)) if it else &""


func _play_selected() -> void:
	var e := library.entry(_selected_id())
	if e == null:
		return
	_preview.stream = e.pick()
	_preview.bus = e.output
	_preview.volume_db = e.volume_db
	_preview.pitch_scale = e.pitch()
	_preview.play()


func _edit_selected() -> void:
	var e := library.entry(_selected_id())
	if e:
		EditorInterface.edit_resource(e)


func _delete_selected() -> void:
	var id := _selected_id()
	if id != &"":
		library.remove(id)
		_save()
		_fill_tree()


func _fill_outputs() -> void:
	for c: Node in _outputs_box.get_children():
		c.queue_free()
	for i in AudioServer.bus_count:
		var h := HBoxContainer.new()
		var l := Label.new()
		l.text = AudioServer.get_bus_name(i)
		l.custom_minimum_size.x = 80
		h.add_child(l)
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.01
		s.value = db_to_linear(AudioServer.get_bus_volume_db(i))
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.value_changed.connect(func(v: float) -> void: AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001))))
		h.add_child(s)
		var m := CheckBox.new()
		m.text = "Mute"
		m.button_pressed = AudioServer.is_bus_mute(i)
		m.toggled.connect(func(on: bool) -> void: AudioServer.set_bus_mute(i, on))
		h.add_child(m)
		_outputs_box.add_child(h)


func _add_bus() -> void:
	var n := _new_bus.text.strip_edges()
	if n.is_empty() or _bus_index(StringName(n)) >= 0:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, n)
	AudioServer.set_bus_send(i, &"Master")
	_new_bus.text = ""
	_refresh()
