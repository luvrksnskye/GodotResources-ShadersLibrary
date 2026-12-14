// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/ground_field.gdshader
shader_type canvas_item;
render_mode blend_disabled, unshaded;

#define LANDSCAPE_SPLATMAPS
#define LANDSCAPE_NORMAL

#include "res://addons/terrabrush_landscape/shaders/landscape_sampling.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_ground.gdshaderinc"

uniform vec4 rect = vec4(0.0, 0.0, 128.0, 0.0);
uniform int mode = 0;

void fragment() {
	vec2 xz = rect.xy + UV * rect.z;
	vec3 world = vec3(xz.x, 0.0, xz.y);
	world.y = landscape_height(world);
	vec3 n = landscape_normal(world);
	COLOR = mode == 0 ? vec4(ground_albedo(world, n), 1.0) : vec4(n * 0.5 + 0.5, 1.0);
}
