// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Terrain/Shaders/terrain_painterly_toon.gdshader
shader_type spatial;
render_mode cull_back, diffuse_toon, specular_schlick_ggx;

#define PASTEL_VALUE_LIFT 0.06
#include "res://addons/dreamers_shaders/environment/terrain/terrain_painterly/terrain_painterly.gdshaderinc"

group_uniforms Grass_Blend;
uniform bool grass_blend_enabled = true;
uniform vec3 grass_tint_color : source_color = vec3(0.36, 0.4, 0.18);
uniform float grass_tint_strength : hint_range(0.0, 1.0) = 0.7;
uniform float grass_preserve_detail : hint_range(0.0, 1.0) = 0.6;
uniform float grass_slope_min : hint_range(0.0, 1.0) = 0.55;
uniform float grass_slope_max : hint_range(0.0, 1.0) = 0.85;
uniform float grass_height_min = -1000.0;
uniform float grass_height_max = 1000.0;
uniform float grass_height_fade : hint_range(0.01, 30.0) = 2.0;
uniform float grass_noise_scale : hint_range(0.0, 5.0) = 0.6;
uniform float grass_noise_amount : hint_range(0.0, 1.0) = 0.35;
group_uniforms;

float blend_hash(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float blend_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = blend_hash(i);
	float b = blend_hash(i + vec2(1.0, 0.0));
	float c = blend_hash(i + vec2(0.0, 1.0));
	float d = blend_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

vec3 apply_grass_blend(vec3 base, vec3 world, vec3 normal) {
	float slope = smoothstep(grass_slope_min, grass_slope_max, clamp(normalize(normal).y, 0.0, 1.0));
	float low = smoothstep(grass_height_min - grass_height_fade, grass_height_min + grass_height_fade, world.y);
	float high = 1.0 - smoothstep(grass_height_max - grass_height_fade, grass_height_max + grass_height_fade, world.y);
	float noise = mix(1.0, blend_noise(world.xz * grass_noise_scale), grass_noise_amount);
	float mask = clamp(slope * low * high * noise * grass_tint_strength, 0.0, 1.0);
	vec3 recolor = grass_tint_color * (pt_luma(base) / max(pt_luma(grass_tint_color), 0.0001));
	return mix(base, mix(grass_tint_color, recolor, grass_preserve_detail), mask);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 base = terrain_base(v_world, v_world_normal);
	if (grass_blend_enabled) {
		base = apply_grass_blend(base, v_world, v_world_normal);
	}
	ALBEDO = terrain_finish(base);
	ROUGHNESS = roughness;
	SPECULAR = specular;
}
