# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Tools/components_tool.gd
@tool
extends LandscapeTool

var hover_zone: Variant = null


func _init() -> void:
	id = &"components"
	title = "Components"
	icon_name = "GridContainer"
	mode = Mode.MANAGE
	hint = "Click an empty cell to add a zone. Shift+Click a zone to remove it."
	uses_brush = false
	continuous = false
	super()


func options() -> Array:
	return [
		{"key": "show_grid", "label": "Show Zone Grid", "type": "bool", "default": true},
	]


func handle_input(event: InputEvent, _grid: Variant) -> bool:
	var plane: Variant = controller.hover_plane
	hover_zone = null
	if plane != null:
		var d := data()
		var local: Vector3 = d.terrain.to_local(plane)
		var span := float(d.zones_size - 1)
		hover_zone = Vector2i(floori((local.x + span * 0.5) / span), floori((local.z + span * 0.5) / span))
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if hover_zone != null:
			if event.shift_pressed:
				controller.remove_zone(hover_zone)
			elif data().get_zone(hover_zone) == null:
				controller.add_zone(hover_zone)
		return true
	controller.redraw()
	return false


func draw_gizmo(gizmo) -> void:
	gizmo.draw_zones(hover_zone, settings.show_grid)


func status() -> String:
	if hover_zone == null:
		return LandscapeI18n.t("Point at the landscape plane")
	var exists := data().get_zone(hover_zone) != null
	return LandscapeI18n.t("Zone %s  |  %s") % [hover_zone, LandscapeI18n.t("Shift+Click to remove") if exists else LandscapeI18n.t("Click to add")]
