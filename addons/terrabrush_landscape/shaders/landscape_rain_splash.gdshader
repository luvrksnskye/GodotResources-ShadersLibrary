// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_rain_splash.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://addons/terrabrush_landscape/shaders/landscape_sampling.gdshaderinc"

global uniform float landscape_rain;
global uniform vec4 sky_horizon_color : source_color;
global uniform vec4 sky_top_color : source_color;
global uniform vec4 sky_sun_color : source_color;
global uniform float sky_night_strength;

uniform bool glint = false;
uniform float radius = 11.0;
uniform float period = 0.7;
uniform float ring_size = 0.34;
uniform float glint_size = 0.16;
uniform float glint_lift = 0.45;
uniform float strength : hint_range(0.0, 4.0) = 0.9;
uniform float intensity_override : hint_range(0.0, 1.0) = 0.0;

varying float v_life;
varying float v_on;
varying vec2 v_quad;

float s_hash(float n) {
	return fract(sin(n) * 43758.5453);
}

void vertex() {
	float id = float(INSTANCE_ID);
	float per = period * mix(0.75, 1.3, s_hash(id * 3.17));
	float t = TIME / per + s_hash(id * 7.31);
	float cycle = floor(t);
	v_life = fract(t);
	float rain = max(landscape_rain, intensity_override);
	vec3 cam = CAMERA_POSITION_WORLD;
	vec2 off = vec2(s_hash(id * 1.7 + cycle * 13.1), s_hash(id * 5.3 + cycle * 7.7)) * 2.0 - 1.0;
	vec2 xz = cam.xz + off * radius;
	vec3 p = vec3(xz.x, 0.0, xz.y);
	bool inside = landscape_inside(p);
	p.y = inside ? landscape_height(p) + 0.025 : -1e4;
	v_on = (inside && s_hash(id * 9.9 + cycle * 3.3) < rain) ? 1.0 : 0.0;
	v_on *= 1.0 - smoothstep(radius * 0.55, radius, length(off * radius));
	v_quad = UV * 2.0 - 1.0;
	vec3 world;
	if (glint) {
		float g = glint_size * mix(0.6, 1.2, s_hash(id * 2.1 + cycle));
		vec3 right = normalize(INV_VIEW_MATRIX[0].xyz);
		vec3 up = normalize(INV_VIEW_MATRIX[1].xyz);
		world = p + vec3(0.0, mix(0.1, glint_lift, s_hash(id * 4.4 + cycle * 1.9)), 0.0) + (right * v_quad.x + up * v_quad.y) * g;
	} else {
		float r = ring_size * mix(0.2, 1.0, sqrt(v_life));
		world = p + vec3(v_quad.x, 0.0, v_quad.y) * r;
	}
	if (v_on <= 0.0) {
		world = vec3(0.0, -10000.0, 0.0);
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	vec3 sky = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.45);
	vec3 col = mix(sky, vec3(1.0), 0.45) * (1.0 - sky_night_strength * 0.35) + sky_sun_color.rgb * 0.15;
	float d = length(v_quad);
	float a;
	if (glint) {
		float life = 1.0 - smoothstep(0.0, 0.28, v_life);
		vec2 q = abs(v_quad);
		float rays = max(exp(-q.x * 22.0) * exp(-q.y * 2.6), exp(-q.y * 22.0) * exp(-q.x * 2.6));
		float core = exp(-d * d * 30.0);
		a = (rays + core) * life * smoothstep(1.0, 0.7, d);
		col = mix(col, vec3(1.0), core * 0.6) * 1.6;
	} else {
		float fade = pow(1.0 - v_life, 1.6);
		float ring = exp(-pow((d - 0.82) * 9.0, 2.0)) + 0.35 * exp(-pow((d - 0.5) * 12.0, 2.0)) * (1.0 - v_life);
		a = ring * fade * step(d, 1.0);
	}
	ALBEDO = col * a * v_on * strength;
	ALPHA = 1.0;
}
