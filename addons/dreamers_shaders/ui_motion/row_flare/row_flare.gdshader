// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Core/UI/Motion/row_flare.gdshader
shader_type canvas_item;

uniform vec2 frame = vec2(800.0, 300.0);
uniform vec4 row = vec4(200.0, 120.0, 400.0, 46.0);
uniform float fill = 0.0;
uniform float plate = 0.0;
uniform float flash = 0.0;
uniform float glow = 0.0;
uniform float streak = 0.0;
uniform float sparks = 0.0;
uniform float seed = 0.0;
uniform vec4 white_col : source_color = vec4(1.0);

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

void fragment() {
	vec2 p = UV * frame;
	vec2 lp = (p - row.xy) / row.zw;
	float inside = step(0.0, lp.x) * step(lp.x, 1.0) * step(0.0, lp.y) * step(lp.y, 1.0);
	float a = 0.0;
	if (fill > 0.0) {
		float aspect = row.z / row.w;
		vec2 q = vec2(lp.x * aspect, 1.0 - lp.y);
		float front = fill * (aspect + 0.6) * 1.08;
		float n = vnoise(p / 22.0 + seed) * 0.55 + vnoise(p / 8.0 - seed) * 0.3 + vnoise(p / 3.5 + seed * 2.0) * 0.15;
		float d = q.x + q.y * 0.6 - front + (n - 0.5) * 1.3;
		float spill = step(-0.35, lp.y) * step(lp.y, 1.45) * step(-0.05, lp.x) * step(lp.x, 1.0);
		float deep = step(d, -0.9);
		float liquid = step(d, 0.0) * mix(inside, spill, deep);
		float drops = step(0.86, vnoise(p / 8.0 + seed * 2.0)) * step(d, 1.2) * spill;
		float vein = smoothstep(0.62, 0.7, vnoise(p / 11.0 + vec2(seed, -seed))) * 0.35;
		a = max(a, max(liquid * (1.0 - vein), drops));
	}
	a = max(a, plate * inside);
	if (glow > 0.0) {
		vec2 c = clamp(p, row.xy, row.xy + row.zw);
		float dist = length(p - c);
		a = max(a, exp(-dist / (row.w * 1.3)) * glow * 0.85);
	}
	if (streak > 0.0) {
		float cy = row.y + row.w * 0.5;
		float cx = row.x + row.z * 0.5;
		float len = row.z * (0.55 + 0.6 * streak);
		for (int i = 0; i < 4; i++) {
			float fi = float(i);
			float off = (hash(vec2(fi, seed)) - 0.5) * row.w * 0.9;
			float th = mix(1.5, 4.0, hash(vec2(fi, seed + 1.0)));
			float l = len * mix(0.7, 1.0, hash(vec2(fi, seed + 2.0)));
			float dy = abs(p.y - cy - off);
			float dxn = abs(p.x - cx) / l;
			float line = (1.0 - smoothstep(th * 0.5, th * 0.5 + 1.5, dy)) * (1.0 - smoothstep(0.55, 1.0, dxn));
			a = max(a, line * streak);
		}
	}
	if (sparks > 0.0) {
		vec2 cell = floor(p / 4.0);
		float lit = step(0.993, hash(cell + floor(seed * 7.0)));
		vec2 c = clamp(p, row.xy, row.xy + row.zw);
		float near = 1.0 - smoothstep(row.w * 0.4, row.w * 1.8, length(p - c));
		a = max(a, lit * near * sparks);
	}
	a = max(a, flash * inside);
	COLOR = vec4(white_col.rgb, a * white_col.a);
}
