// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/tree_crown_core.gdshader
shader_type spatial;
render_mode cull_back, specular_disabled;

#include "res://addons/dreamers_shaders/environment/foliage/tree_cards/tree_foliage.gdshaderinc"

group_uniforms Core;
uniform float core_pattern : hint_range(0.0, 1.0) = 0.25;
uniform float core_pattern_scale = 0.12;
uniform float core_edge : hint_range(0.0, 1.0) = 0.5;
group_uniforms;

varying vec3 v_obj;
varying vec3 v_obj_n;

void vertex() {
	v_obj = VERTEX;
	v_obj_n = NORMAL;
	v_rand = COLOR.r;
	v_depth = COLOR.g;
	v_h = clamp(VERTEX.y / max(crown_height, 0.01), 0.0, 1.0);
	v_radial = clamp(length(VERTEX.xz) / max(crown_radius, 0.01), 0.0, 1.0);
	VERTEX = foliage_sway(VERTEX, NORMAL, UV, MODEL_MATRIX, v_rand, v_h, v_radial, 0.0);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 an = abs(v_obj_n);
	vec2 tp = an.y > max(an.x, an.z) ? v_obj.xz : (an.x > an.z ? v_obj.zy : v_obj.xy);
	float pat = texture(leaf_mask, tp * core_pattern_scale).r;
	float graze = 1.0 - abs(dot(normalize(NORMAL), normalize(-VERTEX)));
	ALPHA = mix(1.0, pat * 1.8, smoothstep(core_edge, 1.0, graze));
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = foliage_albedo(v_h, v_rand, v_depth, v_world, mix(1.0 - core_pattern, 1.0, pat));
	ROUGHNESS = 0.9;
}
