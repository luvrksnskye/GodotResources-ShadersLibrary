// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_clover.gdshader
shader_type spatial;
render_mode cull_disabled, specular_disabled;

#include "res://addons/terrabrush_landscape/shaders/landscape_grass.gdshaderinc"

group_uniforms Clover;
uniform vec4 mark_color : source_color = vec4(0.86, 0.97, 0.84, 1.0);

uniform float mark_amount : hint_range(0.0, 1.0) = 0.45;
uniform float mark_chance : hint_range(0.0, 1.0) = 0.6;

uniform float edge_ink : hint_range(0.0, 1.0) = 0.22;
uniform float midrib : hint_range(0.0, 1.0) = 0.18;
uniform float leaf_variation : hint_range(0.0, 0.5) = 0.14;
uniform float stem_darken : hint_range(0.0, 1.0) = 0.1;
uniform float leaf_roundness : hint_range(0.0, 1.0) = 0.6;
uniform float night_mark_glow : hint_range(0.0, 2.0) = 0.35;

uniform float ground_light : hint_range(0.0, 1.0) = 0.55;

uniform float stem_distance = 12.0;

uniform float value_match : hint_range(0.0, 1.0) = 0.6;

uniform float twilight_lift : hint_range(0.0, 1.0) = 0.4;

varying float v_tip;
varying vec3 v_base;
varying float v_press;
varying float v_rand;
varying float v_gust;
varying vec4 v_ground;
varying vec3 v_ground_n;
varying float v_shade;
varying float v_height;
varying vec3 v_leaf_n;

void vertex() {
	vec3 base0 = MODEL_MATRIX[3].xyz + vec3(INSTANCE_CUSTOM.x, 0.0, INSTANCE_CUSTOM.y);
	vec2 cell = floor(base0.xz / max(spacing, 0.01) + 0.5);
	float yaw = g_hash(cell + 5.3) * 6.2831;
	vec2 rx = vec2(cos(yaw), sin(yaw));
	v_leaf_n = normalize(vec3(NORMAL.x * rx.x - NORMAL.z * rx.y, NORMAL.y, NORMAL.x * rx.y + NORMAL.z * rx.x));
	v_height = clamp(VERTEX.y / max(mesh_height, 0.001), 0.0, 1.0);
	float tip;
	vec3 base;
	float press;
	float rnd;
	float gust;
	vec4 ground;
	vec3 ground_n;
	float shade;
	grass_vertex(MODEL_MATRIX, INSTANCE_CUSTOM, CAMERA_POSITION_WORLD, VERTEX, NORMAL, UV, COLOR, tip, base, press, rnd, gust, ground, ground_n, shade);
	v_tip = tip;
	v_base = base;
	v_press = press;
	v_rand = rnd;
	v_gust = gust;
	v_ground = ground;
	v_ground_n = ground_n;
	v_shade = shade;
}

float clover_leaf(vec2 p) {

	float lobes = min(length(p - vec2(-0.3, 0.52)) - 0.48, length(p - vec2(0.3, 0.52)) - 0.48);
	float wedge = max(abs(p.x) - p.y * 0.95, p.y - 0.55);
	return min(lobes, wedge);
}

void fragment() {
	bool stem = UV.x > 1.5;
	vec2 p = vec2(UV.x * 2.0 - 1.0, UV.y);
	float d = stem ? -1.0 : clover_leaf(p);
	ALPHA = stem ? 1.0 - smoothstep(stem_distance * 0.8, stem_distance, -VERTEX.z) : 1.0 - smoothstep(-0.02, 0.02, d);
	ALPHA_SCISSOR_THRESHOLD = 0.5;

	float leaf_seed = fract(COLOR.r * 7.31 + v_rand * 3.7);
	float tip = stem ? v_height * 0.7 : mix(0.65, 1.0, v_height);
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 col = grass_color(world, tip, v_base, v_press, v_rand, COLOR.r, v_ground, v_shade);
	if (ground_enabled) {
		float gl = grass_luma(v_ground.rgb);
		col *= mix(1.0, clamp(gl / max(grass_luma(col), 0.001), 0.7, 2.4), value_match);
	}
	float twi = clamp(sky_phase_weights.z + sky_phase_weights.x * 0.35, 0.0, 1.0) * twilight_lift;
	col = mix(col, vec3(grass_luma(col)) * 1.1 + col * 0.35 + 0.05, twi);
	float mark = 0.0;
	if (stem) {
		col *= 1.0 - stem_darken;
	} else {
		col *= 1.0 + (leaf_seed - 0.5) * 2.0 * leaf_variation;

		float v_line = abs(abs(p.x) * 0.85 - (p.y - 0.34));
		mark = (1.0 - smoothstep(0.035, 0.075, v_line)) * smoothstep(0.3, 0.42, p.y) * (1.0 - smoothstep(0.62, 0.75, p.y)) * step(1.0 - mark_chance, leaf_seed);
		col = mix(col, col * 0.4 + mark_color.rgb * sky_sun_color.rgb * 0.6, mark * mark_amount);
		col *= 1.0 - (1.0 - smoothstep(0.0, 0.035, abs(p.x))) * smoothstep(0.1, 0.5, p.y) * midrib;
		col *= 1.0 - smoothstep(-0.09, 0.0, d) * edge_ink;
	}
	col = grass_aerial(grass_day_color(col), world, CAMERA_POSITION_WORLD);
	ALBEDO = col;

	vec3 n = normalize((VIEW_MATRIX * vec4(mix(vec3(0.0, 1.0, 0.0), v_leaf_n, stem ? 1.0 : leaf_roundness), 0.0)).xyz);
	if (dot(n, VIEW) < 0.0) {
		n = -n;
	}
	NORMAL = normalize(mix(n, (VIEW_MATRIX * vec4(v_ground_n, 0.0)).xyz, mass_normal));
	vec3 nwf = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 vw = normalize(CAMERA_POSITION_WORLD - world);
	float e_fade = 1.0 - smoothstep(emission_distance * 0.75, emission_distance, -VERTEX.z);
	vec3 e = vec3(0.0);
	if (e_fade > 0.001) {
		e = grass_emission(col, tip, v_gust, nwf, vw, v_base, v_press);
		float night = smoothstep(0.4, 1.0, sky_phase_weights.w);
		e += mix(moon_rim_color.rgb, mark_color.rgb, 0.4) * mark * night * night_mark_glow * 0.3;
	}
	EMISSION = e * e_fade;
	ROUGHNESS = 0.9;
}

void light() {
	vec3 d = vec3(0.0);
	grass_light_any(normalize(NORMAL), normalize(LIGHT), normalize(VIEW), LIGHT_COLOR.rgb, ATTENUATION, 0.8, LIGHT_IS_DIRECTIONAL, d);
	float toon = smoothstep(-ground_roughness, max(ground_roughness, 0.01), dot(normalize((VIEW_MATRIX * vec4(v_ground_n, 0.0)).xyz), normalize(LIGHT))) * ATTENUATION;
	DIFFUSE_LIGHT += mix(d, toon * LIGHT_COLOR.rgb / PI, ground_light);
}
