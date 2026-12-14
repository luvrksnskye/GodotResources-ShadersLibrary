// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_anime_water.gdshaderinc
#ifndef LANDSCAPE_ANIME_WATER
#define LANDSCAPE_ANIME_WATER

const int MAX_SPLASHES = 12;

uniform int splash_count = 0;
uniform vec4 splash_a[MAX_SPLASHES];
uniform vec4 splash_b[MAX_SPLASHES];

group_uniforms Anime_Splash;
uniform vec4 foam_light : source_color = vec4(0.82, 0.96, 1.0, 1.0);
uniform float foam_amount : hint_range(0.0, 1.0) = 1.0;
uniform float foam_radius = 2.4;
uniform float foam_speed = 2.8;
uniform float foam_life = 2.3;
uniform float foam_cells = 3.2;
uniform float foam_line = 0.09;
uniform vec4 foam_night : source_color = vec4(0.55, 0.95, 1.0, 1.0);
uniform vec4 foam_night_b : source_color = vec4(0.85, 0.65, 1.0, 1.0);
uniform float foam_gold : hint_range(0.0, 1.0) = 0.55;
uniform float foam_glow : hint_range(0.0, 4.0) = 1.4;

vec4 aw_hour_tint(vec4 phase, vec3 sun, vec2 p) {
	float twilight = clamp(phase.x + phase.z, 0.0, 1.0);
	float night = smoothstep(0.4, 1.0, phase.w);
	vec3 col = mix(foam_light.rgb, foam_light.rgb * 0.5 + sun * 0.6 + 0.08, twilight * foam_gold);
	float shimmer = 0.75 + 0.25 * sin(TIME * 2.0 + p.x * 3.1 + p.y * 2.3);
	vec3 night_col = mix(foam_night.rgb, foam_night_b.rgb, 0.5 + 0.5 * sin(p.x * 0.9 + p.y * 1.3 + TIME * 0.4));
	col = mix(col, night_col, night);
	return vec4(col, night * foam_glow * shimmer + twilight * 0.25);
}

vec2 aw_hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float aw_hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}

vec2 aw_voronoi(vec2 p, float smoothness) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float f1 = 8.0;
	float sf = 0.0;
	float k = max(smoothness, 0.001);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = aw_hash2(i + g);
			float d = length(g + o - f);
			f1 = min(f1, d);
			sf += exp(-d / k);
		}
	}
	return vec2(f1, -k * log(sf));
}

float aw_cut(float v, float edge) {
	float w = max(fwidth(v), 0.0001);
	return smoothstep(edge - w, edge + w, v);
}

float aw_noise1(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(aw_hash(vec2(i, 0.0)), aw_hash(vec2(i + 1.0, 0.0)), f);
}

float aw_foam_burst(vec2 p, vec2 c, float age, float strength, float seed) {
	vec2 d = p - c;
	float r = length(d);
	float reach = foam_radius * (0.6 + strength * 0.6);
	float front = min(age * foam_speed, reach);
	if (r > front + 1.6) {
		return 0.0;
	}
	float life = clamp(age / max(foam_life, 0.01), 0.0, 1.0);
	float ang = atan(d.y, d.x);
	float ang2 = atan(-d.y, -d.x);
	float k = foam_cells * 2.2;
	float lr = log(r + 0.25) * k * 0.55 - age * 0.3;
	vec2 v1 = aw_voronoi(vec2(ang * k / 3.14159, lr) + seed * 7.13, 0.15);
	vec2 v2 = aw_voronoi(vec2(ang2 * k / 3.14159, lr) + seed * 3.71, 0.15);
	float w = smoothstep(0.3, 1.2, abs(abs(ang) - 3.14159));
	float lines = mix(v2.x - v2.y, v1.x - v1.y, w);
	float band_w = 0.45 + front * 0.4;
	float band = 1.0 - smoothstep(band_w * 0.5, band_w, abs(r - front * 0.8));
	float net = aw_cut(lines, mix(foam_line * 0.35, foam_line, life)) * band;
	float outside = smoothstep(front * 0.9, front + 0.2, r) * (1.0 - smoothstep(front + 0.6, front + 1.6, r));

	vec2 arc = vec2(ang * max(r, 0.5) * 0.9, r * 2.6);
	arc += vec2(aw_noise1(r * 3.0 + seed) - 0.5, aw_noise1(ang * 5.0 + seed * 2.0) - 0.5) * 0.8;
	float blob = aw_voronoi(arc + seed * 5.0, 0.4).x;
	float patches = (1.0 - aw_cut(blob, mix(0.3, 0.1, life))) * outside * aw_cut(aw_noise1(ang * 6.0 + seed * 9.0), 0.45);
	float fade = 1.0 - smoothstep(0.6, 1.0, life);
	return max(net, patches * 0.85) * fade * clamp(strength * 1.4, 0.0, 1.0);
}

float aw_drawn_ring(vec2 p, vec2 c, float radius, float width, float seed) {
	vec2 d = p - c;
	float r = length(d);
	float ang = atan(d.y, d.x) / 6.28318 + 0.5;
	float wob = (aw_noise1(ang * 9.0 + seed * 3.0) - 0.5) * width * 2.0;
	float ring = 1.0 - aw_cut(abs(r - radius - wob), width * (0.6 + aw_noise1(ang * 13.0 + seed) * 0.6));
	float breaks = aw_cut(aw_noise1(ang * 7.0 + seed * 5.0), 0.38);
	return ring * breaks;
}

float aw_splashes(vec2 p) {
	float m = 0.0;
	for (int i = 0; i < MAX_SPLASHES; i++) {
		if (i >= splash_count) {
			break;
		}
		vec4 a = splash_a[i];
		vec4 b = splash_b[i];
		m = max(m, aw_foam_burst(p, a.xz, b.x, a.w, b.y));
		m = max(m, aw_drawn_ring(p, a.xz, b.x * foam_speed * 1.15, 0.05 + a.w * 0.04, b.y) * (1.0 - smoothstep(0.5, 1.0, b.x / max(foam_life, 0.01))));
	}
	return clamp(m * foam_amount, 0.0, 1.0);
}
#endif
