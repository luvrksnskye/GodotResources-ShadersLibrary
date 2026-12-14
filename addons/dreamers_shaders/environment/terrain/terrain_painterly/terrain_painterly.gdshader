// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Terrain/Shaders/terrain_painterly.gdshader
shader_type spatial;
render_mode cull_back, diffuse_toon, specular_schlick_ggx;

#define PASTEL_VALUE_LIFT 0.14
#include "res://addons/dreamers_shaders/environment/terrain/terrain_painterly/terrain_painterly.gdshaderinc"

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	ALBEDO = terrain_finish(terrain_base(v_world, v_world_normal));
	ROUGHNESS = roughness;
	SPECULAR = specular;
}
