// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Core/UI/Motion/ink_band.gdshader
shader_type canvas_item;

uniform vec2 frame = vec2(1920.0, 1080.0);
uniform float flood = 0.0;
uniform float open = 0.0;
uniform float center = 540.0;
uniform float half_height = 230.0;
uniform float boil = 0.0;
uniform float black = 0.0;
uniform vec4 flood_color : source_color = vec4(1.0, 1.0, 1.0, 0.88);
uniform vec4 ink : source_color = vec4(0.043, 0.039, 0.071, 1.0);

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = p * 2.03 + vec2(17.1, 9.2);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = UV * frame;
	float y = (p.y - center) / half_height;
	vec2 q = vec2(p.x / 150.0, p.y / 105.0) + vec2(boil * 0.35, -boil * 0.2);
	float n = fbm(q);
	float n2 = fbm(q * 2.7 + 11.0 - vec2(0.0, boil * 0.5));
	float edge = abs(y) + (n - 0.47) * 1.15 + (n2 - 0.47) * 0.35;
	float aa = 1.5 / half_height;
	float band = (1.0 - smoothstep(open - aa, open + aa, edge)) * step(0.001, open);
	vec4 c = vec4(flood_color.rgb, flood_color.a * flood);
	c = mix(c, vec4(ink.rgb, 1.0), band);
	c = mix(c, vec4(ink.rgb, 1.0), black);
	COLOR = c;
}
