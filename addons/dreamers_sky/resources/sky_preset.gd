# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/SkyTime/SkyPreset.gd
@tool
class_name SkyPreset
extends Resource

@export_category("Time Durations")
@export var dawn_duration: float = 5400.0
@export var noon_duration: float = 5400.0
@export var dusk_duration: float = 5400.0
@export var night_duration: float = 5400.0
@export var deep_night_duration: float = 5400.0

@export_category("Sky Colors")
@export var sky_top_dawn: Color = Color(0.65, 0.55, 0.85)
@export var sky_horizon_dawn: Color = Color(1.00, 0.78, 0.72)
@export var sun_color_dawn: Color = Color(1.00, 0.82, 0.68)

@export var sky_top_noon: Color = Color(0.32, 0.62, 0.92)
@export var sky_horizon_noon: Color = Color(0.85, 0.93, 1.00)
@export var sun_color_noon: Color = Color(1.00, 0.97, 0.90)

@export var sky_top_dusk: Color = Color(0.45, 0.30, 0.65)
@export var sky_horizon_dusk: Color = Color(1.00, 0.58, 0.55)
@export var sun_color_dusk: Color = Color(1.00, 0.55, 0.40)

@export var sky_top_night: Color = Color(0.06, 0.07, 0.20)
@export var sky_horizon_night: Color = Color(0.25, 0.20, 0.45)
@export var sun_color_night: Color = Color(0.55, 0.65, 1.00)

@export var sky_top_deep_night: Color = Color(0.02, 0.03, 0.10)
@export var sky_horizon_deep_night: Color = Color(0.10, 0.12, 0.30)
@export var sun_color_deep_night: Color = Color(0.40, 0.50, 0.95)

@export_category("Ambient Lighting")
@export var sky_contribution: float = 0.0
@export var desaturate: float = 0.35
@export var horizon_bias: float = 0.5
@export var ambient_energy_day: float = 1.0
@export var ambient_energy_night: float = 0.4
