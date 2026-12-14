// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_land_puff.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 lit_color : source_color = vec3(1.0, 0.97, 0.93);
uniform vec3 shade_color : source_color = vec3(0.6, 0.58, 0.82);
uniform vec3 rim_color : source_color = vec3(1.0, 1.0, 1.0);
uniform float opacity : hint_range(0.0, 1.0) = 0.8;
uniform float edge_softness : hint_range(0.01, 0.5) = 0.16;
uniform float lumps : hint_range(0.0, 1.0) = 0.45;
uniform float cel : hint_range(0.0, 1.0) = 0.7;
uniform float erode_start : hint_range(0.0, 1.0) = 0.35;
uniform float soft_distance : hint_range(0.0, 2.0) = 0.35;
uniform float sky_react : hint_range(0.0, 1.0) = 0.6;
uniform vec3 key_light_dir = vec3(0.4, 1.0, 0.3);

instance uniform float progress : hint_range(-1.0, 1.0) = -1.0;

varying float v_life;
varying float v_seed;
varying float v_angle;
varying vec2 v_light;

void vertex() {
	v_life = progress >= 0.0 ? progress : INSTANCE_CUSTOM.y;
	v_angle = INSTANCE_CUSTOM.x;
	v_seed = fract(float(INSTANCE_ID) * 0.6180339);
	mat4 face = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	vec3 scale = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * face * mat4(vec4(scale.x, 0.0, 0.0, 0.0), vec4(0.0, scale.y, 0.0, 0.0), vec4(0.0, 0.0, scale.z, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	vec3 l = (VIEW_MATRIX * vec4(normalize(key_light_dir + vec3(0.0, 0.0001, 0.0)), 0.0)).xyz;
	v_light = normalize(l.xy + vec2(0.0, 0.6));
}

float puff(vec2 p) {
	float d = length(p) - 0.55;
	for (int i = 0; i < 5; i++) {
		float fi = float(i);
		float a = fi * TAU / 5.0 + v_seed * TAU;
		vec2 c = vec2(cos(a), sin(a) * 0.8 + 0.12) * (0.32 + 0.08 * fract(v_seed * 7.0 + fi * 0.37));
		float r = 0.3 + 0.08 * fract(v_seed * 13.0 + fi * 0.71);
		d = min(d, length(p - c) - r);
	}
	return d;
}

void fragment() {
	vec2 p = vec2(UV.x - 0.5, 0.5 - UV.y) * 2.0;
	float ca = cos(v_angle * 0.25);
	float sa = sin(v_angle * 0.25);
	p = mat2(vec2(ca, sa), vec2(-sa, ca)) * p;

	float n = texture(noise_tex, p * 0.45 + vec2(v_seed * 3.7, v_seed * 1.9)).r;
	float d = puff(p) + (n - 0.5) * lumps * 0.5;
	float body = 1.0 - smoothstep(-edge_softness, edge_softness * 0.35, d);

	vec3 nrm = vec3(p * 0.9, sqrt(max(1.0 - dot(p * 0.9, p * 0.9), 0.0)));
	float l = dot(normalize(nrm), normalize(vec3(v_light, 0.18)));
	float tone = mix(smoothstep(-0.35, 0.6, l), smoothstep(0.02, 0.12, l), cel);
	vec3 col = mix(shade_color, lit_color, tone);
	float rim = smoothstep(-0.12, 0.0, d) * smoothstep(0.0, 0.5, l);
	col = mix(col, rim_color, rim * 0.5);
	col = SKY_LIT(col, sky_react);

	float e = texture(noise_tex, p * 0.35 + vec2(v_seed * 5.1, v_life * 0.15)).g;
	float cut = smoothstep(erode_start, 1.0, v_life);
	float erode = smoothstep(cut - 0.04, cut + 0.04, e * 0.75 + (1.0 - length(p)) * 0.35);

	float soft = 1.0;
	if (soft_distance > 0.0) {
		float scene = texture(depth_tex, SCREEN_UV).r;
		vec4 sv = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, scene, 1.0);
		soft = clamp((VERTEX.z - sv.z / sv.w) / soft_distance, 0.0, 1.0);
	}

	ALBEDO = col;
	ALPHA = clamp(body * erode * opacity * COLOR.a * soft, 0.0, 1.0);
}
