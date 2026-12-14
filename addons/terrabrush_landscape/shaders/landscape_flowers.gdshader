// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_flowers.gdshader
shader_type spatial;
render_mode cull_disabled, specular_disabled;

#define GRASS_TEXTURED
#include "res://addons/terrabrush_landscape/shaders/landscape_grass.gdshaderinc"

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
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 tex = texture(albedo_texture, UV);
	vec3 tinted = mix(tex.rgb, tex.rgb * grass_color(world, v_tip, v_base, v_press, v_rand, COLOR.r, v_ground, v_shade) * 2.0, texture_tint);
	vec3 col = apply_cloud_shadow(sky_lit(tinted, sky_response), world);
	col = mix(col, trampled_color.rgb, v_press * 0.3);
	col = grass_aerial(grass_day_color(col), world, CAMERA_POSITION_WORLD);
	ALBEDO = col;
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;

	float e_fade = 1.0 - smoothstep(emission_distance * 0.75, emission_distance, -VERTEX.z);
	EMISSION = e_fade > 0.001 ? grass_emission(col, v_tip, v_gust, normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), normalize(CAMERA_POSITION_WORLD - world), v_base, v_press) * e_fade : vec3(0.0);
	vec3 face_n = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = normalize(mix(face_n, (VIEW_MATRIX * vec4(v_ground_n, 0.0)).xyz, mass_normal));
	ROUGHNESS = 0.8;
}

void light() {
	vec3 d = vec3(0.0);
	grass_light_any(normalize(NORMAL), normalize(LIGHT), normalize(VIEW), LIGHT_COLOR.rgb, ATTENUATION, v_tip, LIGHT_IS_DIRECTIONAL, d);
	DIFFUSE_LIGHT += d;
}
