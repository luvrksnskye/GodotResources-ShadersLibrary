// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_metaballs.gdshader
// Based on "Metaballs" by Davidoron (CC0), https://godotshaders.com/shader/metaballs/
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, fog_disabled;

const int BALLS = 8;
uniform vec3 ball_pos[BALLS];
uniform float radi[BALLS];
uniform float blend_r = 0.15;
uniform vec3 base_color : source_color = vec3(0.12, 0.05, 0.3);
uniform vec3 fresnel_color : source_color = vec3(1.0, 0.45, 0.85);
uniform float fresnel_strength = 2.0;
uniform float fresnel_emission = 3.0;

const float EPS = 0.001;

bool box_hit(vec3 ro, vec3 rd, vec3 bmin, vec3 bmax, out float tmin, out float tmax) {
	vec3 t1 = (bmin - ro) / rd;
	vec3 t2 = (bmax - ro) / rd;
	vec3 lo = min(t1, t2);
	vec3 hi = max(t1, t2);
	tmax = min(hi.x, min(hi.y, hi.z));
	tmin = max(lo.x, max(lo.y, lo.z));
	return tmax >= tmin;
}

float s_min(float a, float b, float k) {
	float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
	return mix(b, a, h) - k * h * (1.0 - h);
}

float field(vec3 p) {
	float d = length(p - ball_pos[0]) - radi[0];
	for (int i = 1; i < BALLS; i++) {
		d = s_min(d, length(p - ball_pos[i]) - radi[i], blend_r);
	}
	return d;
}

vec3 field_normal(vec3 p) {
	return normalize(vec3(
		field(p + vec3(EPS, 0.0, 0.0)) - field(p - vec3(EPS, 0.0, 0.0)),
		field(p + vec3(0.0, EPS, 0.0)) - field(p - vec3(0.0, EPS, 0.0)),
		field(p + vec3(0.0, 0.0, EPS)) - field(p - vec3(0.0, 0.0, EPS))));
}

void fragment() {
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	mat4 inv_model = inverse(MODEL_MATRIX);
	vec3 ro = (inv_model * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	vec3 rd = normalize((inv_model * vec4(world - CAMERA_POSITION_WORLD, 0.0)).xyz);
	float tmin;
	float tmax;
	if (!box_hit(ro, rd, vec3(-0.5), vec3(0.5), tmin, tmax)) {
		discard;
	}
	if (!FRONT_FACING && tmin > 0.0) {
		discard;
	}
	float t = max(tmin, 0.0);
	vec3 p = ro;
	bool hit = false;
	for (int i = 0; i < 64; i++) {
		p = ro + t * rd;
		float d = field(p);
		if (d < 0.001) {
			hit = true;
			break;
		}
		t += d;
		if (t > tmax) {
			break;
		}
	}
	if (!hit) {
		discard;
	}
	vec3 n = field_normal(p);
	float fres = pow(1.0 - clamp(dot(n, -rd), 0.0, 1.0), fresnel_strength);
	ALBEDO = base_color + fresnel_color * fres * fresnel_emission;
	vec4 clip = PROJECTION_MATRIX * VIEW_MATRIX * MODEL_MATRIX * vec4(p, 1.0);
	DEPTH = clip.z / clip.w;
}
