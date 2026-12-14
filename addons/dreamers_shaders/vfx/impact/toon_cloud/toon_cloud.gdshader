// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_toon_cloud.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.45;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 rim_warm : source_color = vec4(1.0, 0.95, 0.82, 1.0);
uniform vec4 rim_pink : source_color = vec4(1.0, 0.42, 0.88, 1.0);
uniform vec4 rim_blue : source_color = vec4(0.45, 0.62, 1.0, 1.0);
uniform vec4 inner_color : source_color = vec4(0.32, 0.12, 0.72, 0.6);
uniform float lobes = 10.0;
uniform float outline_sharp = 110.0;
uniform float emission = 1.7;
instance uniform float progress = 0.0;
instance uniform float seed = 0.0;

float h1(float n) {
	return fract(sin(n * 127.1 + seed * 31.7) * 43758.5453);
}

float h2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 7.3) * 43758.5453);
}

void vertex() {
	mat4 face = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	vec3 scale = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * face * mat4(vec4(scale.x, 0.0, 0.0, 0.0), vec4(0.0, scale.y, 0.0, 0.0), vec4(0.0, 0.0, scale.z, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

float cloud(vec2 p, float grow) {
	float d = length(p) - 0.5 * grow;
	for (int i = 0; i < 14; i++) {
		if (float(i) >= lobes) {
			break;
		}
		float fi = float(i);
		float ang = fi / lobes * TAU + h1(fi) * 0.5;
		float dist = (0.5 + h1(fi + 20.0) * 0.12) * grow;
		float rad = (0.17 + h1(fi + 40.0) * 0.1) * grow * (1.0 + 0.06 * sin(TIME * 3.0 + fi));
		d = min(d, length(p - vec2(cos(ang), sin(ang)) * dist) - rad);
	}
	return d;
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float grow = 1.0 - pow(1.0 - smoothstep(0.0, 0.32, progress), 3.0);
	grow *= 0.92 + progress * 0.12;
	float boil = (texture(noise_tex, p * 1.3 + vec2(TIME * 0.2, seed)).g - 0.5) * 0.05;
	float d = cloud(p, grow) + boil;
	float ang = atan(p.y, p.x);
	float fade = 1.0 - smoothstep(0.55, 1.0, progress);
	float breakup = step(smoothstep(0.45, 1.0, progress), texture(noise_tex, vec2(ang / TAU * 6.0 + seed, progress * 0.6)).r);
	float line = exp(-abs(d) * outline_sharp) * breakup;
	float halo = exp(-abs(d) * 22.0) * 0.45 * breakup;
	float t = 0.5 + 0.5 * sin(ang + seed * 6.0);
	vec3 rim = mix(rim_warm.rgb, rim_pink.rgb, smoothstep(0.0, 0.55, t));
	rim = mix(rim, rim_blue.rgb, smoothstep(0.55, 1.0, t));
	rim = mix(rim, vec3(1.0), line * 0.18);
	float inside = 1.0 - smoothstep(-0.01, 0.01, d);
	float smoke = texture(noise_tex, p * 0.9 + vec2(-TIME * 0.05, TIME * 0.04) + seed).r;
	vec3 fill = inner_color.rgb * (0.55 + smoke * 0.9) * (0.7 + 0.6 * smoothstep(-0.25, 0.0, d));
	vec2 cell = floor((p + 2.0) * 26.0);
	float spark = step(0.985, h2(cell)) * (0.5 + 0.5 * sin(TIME * 8.0 + h2(cell + 3.0) * 30.0));
	vec3 col = fill * inside + vec3(0.9, 0.85, 1.0) * spark * inside * 2.0 + rim * (line * 2.2 + halo) * emission;
	float a = inside * inner_color.a * (0.6 + smoke * 0.5) * fade + (line + halo) * fade;
	ALBEDO = SKY_LIT(col, sky_react);
	ALPHA = clamp(a, 0.0, 1.0);
}
