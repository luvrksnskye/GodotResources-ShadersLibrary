// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Ark/Shaders/ark_space_sky.gdshader
shader_type sky;

uniform vec3 deep : source_color = vec3(0.008, 0.014, 0.045);
uniform vec3 mid : source_color = vec3(0.03, 0.055, 0.15);
uniform vec3 zone : source_color = vec3(0.1, 0.15, 0.34);
uniform vec3 zone_gold : source_color = vec3(1.0, 0.7, 0.32);
uniform vec3 zone_dir = vec3(-0.75, 0.12, -0.65);
uniform float zone_size = 1.6;
uniform float zone_gold_amount = 0.12;
uniform float steps = 5.0;

group_uniforms Galaxy;
uniform vec3 galaxy_normal = vec3(0.35, 0.85, 0.4);
uniform float galaxy_width = 0.22;
uniform vec3 galaxy_inner : source_color = vec3(0.95, 0.8, 0.6);
uniform vec3 galaxy_outer : source_color = vec3(0.25, 0.4, 0.85);
uniform float galaxy_amount = 0.35;

group_uniforms Stars;
uniform vec3 star_cool : source_color = vec3(0.75, 0.85, 1.0);
uniform vec3 star_warm : source_color = vec3(1.0, 0.85, 0.55);
uniform float star_amount = 1.0;
uniform float twinkle = 0.45;

float hash3(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}
vec4 hash34(vec3 p) {
	return fract(sin(vec4(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)), dot(p, vec3(19.3, 47.1, 91.7)))) * 43758.5453);
}
float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), u.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), u.x), u.y);
	float b = mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), u.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), u.x), u.y);
	return mix(a, b, u.z);
}
float fbm(vec3 p) {
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) { s += a * noise3(p); p = p * 2.03 + 1.7; a *= 0.5; }
	return s;
}
float soft_steps(float x, float n) {
	float v = x * n;
	return (floor(v) + smoothstep(0.35, 0.65, fract(v))) / n;
}

vec3 star_layer(vec3 d, float cells, float size, float keep, float bright, float glint_keep, bool animate) {
	vec3 p = d * cells;
	vec3 id = floor(p);
	vec4 h = hash34(id);
	if (h.w < keep) {
		return vec3(0.0);
	}
	vec3 c = id + 0.2 + 0.6 * h.xyz;
	vec3 dir = normalize(c);
	vec3 t1 = normalize(cross(dir, abs(dir.y) < 0.95 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
	vec3 t2 = cross(dir, t1);
	vec3 off = (d - dir) * cells;
	vec2 q = vec2(dot(off, t1), dot(off, t2));
	float r = length(q);
	float core = smoothstep(size, 0.0, r);
	core *= core;
	float glint = 0.0;
	if (h.w > glint_keep) {
		float k = 40.0 / size;
		glint = max(exp(-k * abs(q.x)) * exp(-k * 0.08 * abs(q.y)), exp(-k * abs(q.y)) * exp(-k * 0.08 * abs(q.x))) * 0.9;
	}
	float tw = animate ? (1.0 - twinkle) + twinkle * (0.5 + 0.5 * sin(TIME * (1.0 + 3.0 * h.y) + h.x * 6.28)) : 1.0;
	vec3 tint = mix(star_cool, star_warm, step(0.6, h.z));
	return tint * (core + glint) * bright * tw;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	vec3 z = normalize(zone_dir);
	float zd = 1.0 - clamp(dot(d, z) * 0.5 + 0.5, 0.0, 1.0);
	float zg = pow(clamp(1.0 - zd * zone_size, 0.0, 1.0), 2.0);
	float shape = fbm(d * 2.2) * 0.35;
	float level = soft_steps(clamp(zg + shape * zg, 0.0, 1.0), steps);
	vec3 col = mix(deep, mid, smoothstep(-0.6, 0.4, d.y * 0.4 + level * 0.8));
	col = mix(col, zone, level);
	col += zone_gold * pow(zg, 6.0) * zone_gold_amount;
	vec3 gn = normalize(galaxy_normal);
	float band = exp(-pow(dot(d, gn) / galaxy_width, 2.0));
	float gnoise = fbm(d * 5.0 + vec3(3.0)) * fbm(d * 11.0);
	float gm = pow(clamp(band * (0.35 + gnoise * 1.6), 0.0, 1.0), 2.2);
	float core = pow(band, 6.0) * smoothstep(0.35, 0.7, fbm(d * 3.0 + 9.0));
	col += mix(galaxy_outer, galaxy_inner, core) * soft_steps(gm, 4.0) * galaxy_amount * 0.35;
	if (!AT_CUBEMAP_PASS) {
		vec3 s = star_layer(d, 260.0, 0.28, 0.88, 0.7, 2.0, false);
		s += star_layer(d, 90.0, 0.2, 0.93, 2.4, 0.99, true);
		s += star_layer(d, 34.0, 0.12, 0.975, 8.0, 0.985, true);
		col += s * star_amount * (0.6 + 0.8 * band);
	}
	COLOR = col;
}
