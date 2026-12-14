// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/grass_placement.gdshader
shader_type canvas_item;
render_mode blend_disabled, unshaded;

#define GRASS_PLACEMENT_PASS

#include "res://addons/terrabrush_landscape/shaders/landscape_grass.gdshaderinc"

varying flat vec4 placement_data;

void vertex() {
	int n = int(placement_rect.z);
	vec2 t = vec2(float(VERTEX_ID % n), float(VERTEX_ID / n));
	VERTEX = t + 0.5;
	POINT_SIZE = 1.0;
	vec2 cell = placement_rect.xy + t;
	placement_data = grass_place_texel(cell, g_jitter(cell) - 0.5);
}

void fragment() {
	COLOR = placement_data;
}
