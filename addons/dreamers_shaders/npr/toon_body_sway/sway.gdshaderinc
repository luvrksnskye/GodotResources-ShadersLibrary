// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Flowers/npr_daisy_sway_include.gdshaderinc
#ifndef TOON_SWAY_INC
#define TOON_SWAY_INC
group_uniforms Sway_Bend;
uniform float plant_height : hint_range(0.05, 4.0) = 0.5;
uniform float bend_exponent : hint_range(0.5, 4.0) = 1.4;
uniform bool use_vertex_color_mask = false;

group_uniforms Sway_Head;
uniform float head_start_height : hint_range(0.0, 1.0) = 0.55;
uniform float head_nod_strength : hint_range(0.0, 1.0) = 0.12;
uniform float head_droop : hint_range(0.0, 0.5) = 0.05;

group_uniforms Sway_Wind;
uniform vec2 wind_direction = vec2(1.0, 0.35);
uniform float wind_strength : hint_range(0.0, 2.0) = 0.14;
uniform float wind_speed : hint_range(0.0, 10.0) = 1.7;
uniform float wind_wavelength : hint_range(0.5, 40.0) = 6.0;
uniform float gust_strength : hint_range(0.0, 2.0) = 0.22;
uniform float gust_speed : hint_range(0.0, 5.0) = 0.7;
uniform float gust_scale : hint_range(0.005, 1.0) = 0.12;

group_uniforms Sway_Petal;
uniform float flutter_strength : hint_range(0.0, 0.3) = 0.03;
uniform float flutter_speed : hint_range(0.0, 24.0) = 9.0;
uniform float breath_strength : hint_range(0.0, 0.2) = 0.015;
uniform float breath_speed : hint_range(0.0, 6.0) = 1.1;

group_uniforms Sway_Stability;
uniform float length_preservation : hint_range(0.0, 1.0) = 0.5;
uniform float instance_variation : hint_range(0.0, 1.0) = 1.0;

float sway_hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float sway_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = sway_hash12(i);
	float b = sway_hash12(i + vec2(1.0, 0.0));
	float c = sway_hash12(i + vec2(0.0, 1.0));
	float d = sway_hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

vec2 sway_norm2(vec2 v) {
	float len = length(v);
	if (len < 0.0001) {
		return vec2(1.0, 0.0);
	}
	return v / len;
}

void apply_sway(inout vec3 vertex, vec3 normal, vec3 world_origin, float color_r) {
	float rel_h = clamp(vertex.y / max(plant_height, 0.001), 0.0, 1.0);
	float bend_mask = pow(rel_h, bend_exponent);
	if (use_vertex_color_mask) {
		bend_mask *= color_r;
	}
	float head_mask = smoothstep(head_start_height, 1.0, rel_h);

	float inst_seed = sway_hash12(world_origin.xz * 7.31) * instance_variation;
	float inst_phase = inst_seed * TAU;

	vec2 wdir = sway_norm2(wind_direction);
	float travel = dot(world_origin.xz + vertex.xz, wdir) / max(wind_wavelength, 0.1);
	float wt = TIME * wind_speed + inst_phase;
	float sway = sin(wt - travel * TAU) * 0.6
			+ sin(wt * 0.53 + inst_phase * 1.7 - travel * TAU * 0.5) * 0.4;
	float gust = sway_noise((world_origin.xz + vertex.xz) * gust_scale - wdir * TIME * gust_speed) * 2.0 - 1.0;

	vec2 stem_offset = wdir * (sway * wind_strength + gust * gust_strength) * bend_mask;
	vec2 head_offset = wdir * sway * head_nod_strength * head_mask;
	vec2 offset_xz = stem_offset + head_offset;
	float head_dip = head_droop * head_mask * (0.5 + 0.5 * sway);

	float breath = sin(TIME * breath_speed + inst_phase) * breath_strength * head_mask;

	float vertex_seed = sway_hash12(vertex.xz * 13.7 + vec2(vertex.y * 5.3, inst_seed));
	float flutter = sin(TIME * flutter_speed + vertex_seed * TAU + vertex.y * 3.0)
			* flutter_strength * head_mask;

	float dip = dot(offset_xz, offset_xz) * 0.5 * length_preservation / max(plant_height, 0.001);

	vertex.x += offset_xz.x;
	vertex.z += offset_xz.y;
	vertex.y += breath - head_dip - dip;
	vertex += normal * flutter;
}
#endif
