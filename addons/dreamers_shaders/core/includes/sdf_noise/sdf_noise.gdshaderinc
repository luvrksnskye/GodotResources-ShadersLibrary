// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_sdf_noise.gdshaderinc
// Based on Inigo Quilez's articles, https://iquilezles.org/articles/smin and https://iquilezles.org/articles/fbmsdf
float sdn_smin(float a, float b, float k) {
	float h = max(k - abs(a - b), 0.0);
	return min(a, b) - h * h * 0.25 / k;
}

float sdn_smax(float a, float b, float k) {
	float h = max(k - abs(a - b), 0.0);
	return max(a, b) + h * h * 0.25 / k;
}

float sdn_sph(vec3 i, vec3 f, vec3 c) {
	vec3 p = 17.0 * fract((i + c) * 0.3183099 + vec3(0.11, 0.17, 0.13));
	float w = fract(p.x * p.y * p.z * (p.x + p.y + p.z));
	float r = 0.7 * w * w;
	return length(f - c) - r;
}

float sdn_base(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	return min(min(min(sdn_sph(i, f, vec3(0, 0, 0)), sdn_sph(i, f, vec3(0, 0, 1))), min(sdn_sph(i, f, vec3(0, 1, 0)), sdn_sph(i, f, vec3(0, 1, 1)))),
			min(min(sdn_sph(i, f, vec3(1, 0, 0)), sdn_sph(i, f, vec3(1, 0, 1))), min(sdn_sph(i, f, vec3(1, 1, 0)), sdn_sph(i, f, vec3(1, 1, 1)))));
}

float sdn_fbm(vec3 p, int detail, float rough, float inflate, float smooth_fac, float d) {
	float s = 1.0;
	for (int i = 0; i < min(detail, 8); i++) {
		float n = s * sdn_base(p);
		n = sdn_smax(n, d - inflate * s, smooth_fac * s);
		d = sdn_smin(n, d, smooth_fac * s);
		p = mat3(vec3(0.00, 1.60, 1.20), vec3(-1.60, 0.72, -0.96), vec3(-1.20, -0.96, 1.280)) * p;
		s = rough * s;
	}
	return d;
}

mat3 sdn_y_rot(float angle) {
	return mat3(vec3(cos(angle), 0.0, -sin(angle)), vec3(0.0, 1.0, 0.0), vec3(sin(angle), 0.0, cos(angle)));
}
