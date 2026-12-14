// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Ark/Shaders/ark_planet_toon.gdshader
shader_type spatial;
render_mode unshaded, fog_disabled;

uniform vec3 sun_dir = vec3(0.88, 0.36, -0.3);
uniform int layer : hint_range(0, 1) = 0;
uniform vec3 night : source_color = vec3(0.05, 0.07, 0.2);
uniform vec3 dusk : source_color = vec3(1.0, 0.62, 0.32);
uniform vec3 ocean : source_color = vec3(0.16, 0.34, 0.72);
uniform vec3 land : source_color = vec3(0.42, 0.5, 0.72);
uniform vec3 land_light : source_color = vec3(0.86, 0.82, 0.7);
uniform vec3 cloud : source_color = vec3(0.95, 0.96, 1.0);
uniform vec3 cloud_shade : source_color = vec3(0.45, 0.58, 0.88);
uniform vec3 atmo : source_color = vec3(0.35, 0.7, 1.0);
uniform vec3 atmo_warm : source_color = vec3(1.0, 0.72, 0.42);
uniform float atmo_power = 3.0;
uniform float atmo_energy = 2.2;
uniform float spin = 0.003;
uniform float cloud_cover = 0.5;

varying vec3 v_obj;

float hash3(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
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
	for (int i = 0; i < 5; i++) { s += a * noise3(p); p = p * 2.03 + 1.7; a *= 0.5; }
	return s;
}

void vertex() {
	v_obj = normalize(VERTEX);
}

void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 l = normalize(sun_dir);
	float ndl = dot(n, l);
	float facing = clamp(dot(n, v), 0.0, 1.0);
	float ang = TIME * spin;
	vec3 o = vec3(v_obj.x * cos(ang) - v_obj.z * sin(ang), v_obj.y, v_obj.x * sin(ang) + v_obj.z * cos(ang));
	float day = smoothstep(-0.02, 0.06, ndl);
	float lit_band = smoothstep(0.35, 0.42, ndl);
	float term = smoothstep(-0.08, 0.0, ndl) * (1.0 - smoothstep(0.04, 0.14, ndl));
	if (layer == 0) {
		float h = fbm(o * 2.2);
		float isle = smoothstep(0.52, 0.535, h);
		vec3 base = mix(ocean, mix(land, land_light, smoothstep(0.6, 0.62, h)), isle);
		vec3 col = mix(night, base * mix(0.7, 1.0, lit_band), day);
		col = mix(col, dusk, term * 0.85);
		float rim = pow(1.0 - facing, atmo_power);
		col += mix(atmo, atmo_warm, term) * rim * smoothstep(-0.25, 0.3, ndl) * atmo_energy;
		ALBEDO = col;
		ALPHA = 1.0;
	} else {
		vec3 q = o + (vec3(fbm(o * 3.0), fbm(o * 3.0 + 5.0), fbm(o * 3.0 + 9.0)) - 0.5) * 0.25;
		float c = fbm(q * 5.0 + vec3(0.0, TIME * spin * 2.0, 0.0));
		float cl = smoothstep(1.0 - cloud_cover, 1.0 - cloud_cover + 0.02, c);
		float inner = smoothstep(1.0 - cloud_cover + 0.06, 1.0 - cloud_cover + 0.08, c);
		vec3 col = mix(cloud_shade, cloud, mix(0.0, 1.0, lit_band) * 0.6 + inner * 0.4);
		col = mix(night * 1.6, col, day);
		col = mix(col, dusk * 1.1, term * 0.7);
		ALBEDO = col;
		ALPHA = cl * 0.95;
	}
}
