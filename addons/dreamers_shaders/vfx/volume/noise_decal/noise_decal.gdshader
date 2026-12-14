// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_noise_decal.gdshader
// Based on "Raymarched 3D Noise Decal" by Lateasusual and its fork by graphific (CC0), https://godotshaders.com/shader/raymarched-3d-noise-decal/ and https://godotshaders.com/shader/raymarched-3d-noise-decal-fork/
shader_type spatial;
render_mode unshaded, depth_test_disabled, cull_front, blend_mix, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sdf_noise/sdf_noise.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float col_distance_scale = 1.0;
uniform vec3 col_near : source_color = vec3(1.0, 0.6, 0.9);
uniform vec3 col_far : source_color = vec3(0.1, 0.05, 0.25);
uniform float emission_boost = 2.0;
uniform float noise_scale = 1.0;
uniform int detail = 4;
uniform float rough = 0.5;
uniform float inflate = 0.1;
uniform float smooth_fac = 0.2;
uniform float step_mult = 1.0;
uniform float drift = 0.1;

uniform float radius_start = 0.12;
uniform float radius_end = 0.5;
instance uniform float progress = 0.0;

float sdf_map(vec3 pos, float radius) {
	float sphere = length(pos) - radius;
	vec3 offset = vec3(0.0, -TIME * drift, 0.0);
	pos = sdn_y_rot(pos.y * 10.0) * pos;
	pos = pos * noise_scale + offset;
	return -sdn_fbm(pos, detail, rough, inflate, smooth_fac, sphere);
}

void fragment() {
	float depth = texture(depth_tex, SCREEN_UV).r;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	view.xyz /= view.w;
	vec3 world = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	mat4 inv_model = inverse(MODEL_MATRIX);
	vec3 obj = (inv_model * vec4(world, 1.0)).xyz;
	vec3 cam = (inv_model * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	vec3 dir = normalize(obj - cam);
	float radius = mix(radius_start, radius_end, 1.0 - pow(1.0 - clamp(progress * 2.5, 0.0, 1.0), 3.0));
	float fade = 1.0 - smoothstep(0.55, 1.0, progress);
	vec3 cur = obj;
	for (int i = 0; i < 50; i++) {
		float off = sdf_map(cur, radius);
		if (off < -0.005) {
			break;
		}
		cur += dir * off * step_mult;
	}
	float d = sdf_map(cur, radius);
	float a = 1.0 - clamp(d * -100.0, 0.0, 1.0);
	float vol = distance(obj, cur);
	float mixf = pow(1.0 - exp(-col_distance_scale * vol), 2.0);
	ALBEDO = mix(col_near, col_far, mixf) * emission_boost;
	ALPHA = pow(a, 2.0) * fade;
}
