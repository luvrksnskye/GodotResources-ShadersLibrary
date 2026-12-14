// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Ark/Shaders/vfx_ark_beam.gdshader
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform vec3 core : source_color = vec3(1.0, 0.97, 0.88);
uniform vec3 body : source_color = vec3(1.0, 0.55, 0.18);
uniform vec3 edge : source_color = vec3(1.0, 0.35, 0.55);
uniform float energy = 6.0;
uniform float alpha = 1.0;
uniform float softness = 1.0;
uniform float flow = 12.0;
uniform float stretch = 0.004;
uniform float lines = 1.0;
uniform float muzzle_flare = 1.0;
uniform float break_up = 0.0;
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		s += a * vnoise(p);
		p = p * 2.03 + 7.1;
		a *= 0.5;
	}
	return s;
}

void fragment() {
	float along = UV.y;
	float facing = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	float centre = pow(facing, 1.6 / max(softness, 0.05));
	vec2 q = vec2(UV.x * 6.0, along / stretch * 0.01 - TIME * flow);
	float n = fbm(q + fbm(q * 0.5 + TIME * 0.4) * 1.3);
	float streak = pow(vnoise(vec2(UV.x * 40.0, along / stretch * 0.002 - TIME * flow * 2.0)), 6.0) * lines;
	float heat = centre * (0.7 + 0.6 * n) + streak * centre * 2.0;
	float flare = muzzle_flare * exp(-along * 60.0);
	float pieces = mix(1.0, step(0.55, vnoise(vec2(along / stretch * 0.004, TIME * 0.5))), break_up);
	vec3 col = mix(edge, body, smoothstep(0.05, 0.45, heat));
	col = mix(col, core, smoothstep(0.55, 1.0, heat));
	float k = (heat + flare) * alpha * pieces * energy * (1.0 + SKY_NIGHT * night_glow_boost);
	ALBEDO = col * k;
}
