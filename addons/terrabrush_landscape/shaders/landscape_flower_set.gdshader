// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_flower_set.gdshader
shader_type spatial;
render_mode cull_disabled, specular_disabled;

#include "res://addons/terrabrush_landscape/shaders/landscape_grass.gdshaderinc"

group_uniforms Flower_Textures;
uniform sampler2D _mask : source_color, filter_linear_mipmap, repeat_disable, hint_default_white;
uniform sampler2D _rgb : source_color, filter_linear_mipmap, repeat_disable, hint_default_black;
uniform sampler2D _gradient : filter_linear_mipmap, repeat_disable, hint_default_white;
uniform int flower_mode = 0;
uniform float alpha_cutoff : hint_range(0.0, 1.0) = 0.45;

group_uniforms Flower_Colors;
uniform vec4 flower_color_r : source_color = vec4(0.98, 0.82, 0.85, 1.0);
uniform vec4 flower_color_g : source_color = vec4(1.0, 0.97, 0.92, 1.0);
uniform vec4 flower_color_b : source_color = vec4(0.85, 0.83, 0.95, 1.0);
uniform vec4 center_color : source_color = vec4(0.95, 0.85, 0.55, 1.0);
uniform float center_glow : hint_range(0.0, 4.0) = 0.0;
uniform float gradient_strength : hint_range(0.0, 1.0) = 0.6;
uniform float stem_grass_match : hint_range(0.0, 1.0) = 0.8;
uniform float petal_variation : hint_range(0.0, 0.4) = 0.12;

group_uniforms Flower_Night;

uniform vec4 night_glow_color : source_color = vec4(0.7, 0.9, 1.0, 1.0);
uniform float night_center_glow : hint_range(0.0, 4.0) = 1.2;
uniform float night_petal_glow : hint_range(0.0, 2.0) = 0.25;

varying float v_tip;
varying vec3 v_base;
varying float v_press;
varying float v_rand;
varying float v_gust;
varying vec4 v_ground;
varying vec3 v_ground_n;
varying float v_shade;

void vertex() {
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

void fragment() {
	float alpha = texture(_mask, UV).r;
	vec3 m = texture(_rgb, UV).rgb;
	float grad = texture(_gradient, UV).r;
	float petal = max(max(m.r, m.g), m.b);
	float center;
	vec3 petals;
	if (flower_mode == 1) {

		center = m.r * m.b;
		float spike_small = m.r * (1.0 - m.b);
		petals = (flower_color_r.rgb * spike_small + flower_color_g.rgb * m.g + flower_color_b.rgb * m.b) / max(spike_small + m.g + m.b, 0.001);
	} else {
		center = clamp(((m.r * m.b) + (m.g * m.b) + (m.r * m.g)) * 3.0, 0.0, 1.0);
		petals = (flower_color_r.rgb * m.r + flower_color_g.rgb * m.g + flower_color_b.rgb * m.b) / max(m.r + m.g + m.b, 0.001);
	}
	petals = mix(petals, center_color.rgb, center);
	petals *= 1.0 + (v_rand - 0.5) * 2.0 * petal_variation;
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;

	vec3 stem = grass_color(world, v_tip, v_base, v_press, v_rand, COLOR.r, v_ground, v_shade);
	stem *= mix(1.0 - gradient_strength, 1.0, grad);
	vec3 leaf = mix(vec3(0.42, 0.6, 0.38), stem, stem_grass_match);
	vec3 col = mix(leaf, petals, petal);
	col = grass_aerial(grass_day_color(col), world, CAMERA_POSITION_WORLD);
	ALBEDO = col;
	ALPHA = alpha;
	ALPHA_SCISSOR_THRESHOLD = alpha_cutoff;
	vec3 face_n = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = normalize(mix(face_n, (VIEW_MATRIX * vec4(v_ground_n, 0.0)).xyz, max(mass_normal, 0.7)));
	vec3 nw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 vw = normalize(CAMERA_POSITION_WORLD - world);
	float e_fade = 1.0 - smoothstep(emission_distance * 0.75, emission_distance, -VERTEX.z);
	vec3 e = vec3(0.0);
	if (e_fade > 0.001) {
		e = grass_emission(col, v_tip, v_gust, nw, vw, v_base, v_press) * (1.0 - petal * 0.6);
		float night = smoothstep(0.4, 1.0, sky_phase_weights.w);
		float pulse = 0.75 + 0.25 * sin(TIME * 1.1 + v_rand * 30.0);
		e += center_color.rgb * center * center_glow * 0.25;
		e += mix(night_glow_color.rgb, petals, 0.5) * night * pulse * (center * night_center_glow + petal * night_petal_glow) * 0.4;
	}
	EMISSION = e * e_fade;
	ROUGHNESS = 0.9;
}

void light() {
	vec3 d = vec3(0.0);
	grass_light_any(normalize(NORMAL), normalize(LIGHT), normalize(VIEW), LIGHT_COLOR.rgb, ATTENUATION, max(v_tip, 0.6), LIGHT_IS_DIRECTIONAL, d);
	DIFFUSE_LIGHT += d;
}
