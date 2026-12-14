// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_petals.gdshader
shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled, diffuse_lambert_wrap;

#define LANDSCAPE_LAYER_WEIGHT

#include "res://addons/terrabrush_landscape/shaders/landscape_sampling.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_sky_light.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_cloud_shadow.gdshaderinc"

const int MAX_BURSTS = 8;

global uniform vec4 sky_phase_weights;
global uniform vec3 player_position;
global uniform float landscape_wetness;
global uniform vec4 sky_sun_color : source_color;

group_uniforms Placement;
uniform float radius = 20.0;
uniform float height_min = 0.1;
uniform float height_max = 2.6;
uniform int layer_index = -1;
uniform float layer_threshold : hint_range(0.0, 1.0) = 0.3;

group_uniforms Look;
uniform vec4 color_a : source_color = vec4(1.0, 0.76, 0.72, 1.0);
uniform vec4 color_b : source_color = vec4(0.78, 0.43, 0.54, 1.0);
uniform float size = 0.15;
uniform float day_amount : hint_range(0.0, 1.0) = 0.6;
uniform float dusk_amount : hint_range(0.0, 1.0) = 1.0;
uniform float night_amount : hint_range(0.0, 1.0) = 0.15;
uniform float sky_response : hint_range(0.0, 1.0) = 0.7;
uniform float backlit_glow : hint_range(0.0, 4.0) = 1.6;

group_uniforms Wind;
uniform vec2 wind_direction = vec2(1.0, 0.35);
uniform float wind_speed = 0.6;
uniform float wind_scale = 0.05;
uniform float drift = 1.6;
uniform float gust_lift = 1.2;
uniform float spin = 3.0;

group_uniforms Reactions;
uniform float swirl_radius : hint_range(0.0, 8.0) = 2.5;
uniform float swirl_strength : hint_range(0.0, 4.0) = 1.4;
uniform int burst_count = 0;
uniform vec4 bursts_a[MAX_BURSTS];
uniform vec4 bursts_b[MAX_BURSTS];

varying float v_tint;
varying vec3 v_world;

float p_hash(float n) {
	return fract(sin(n) * 43758.5453);
}

float p_hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float p_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(p_hash2(i), p_hash2(i + vec2(1.0, 0.0)), f.x), mix(p_hash2(i + vec2(0.0, 1.0)), p_hash2(i + vec2(1.0, 1.0)), f.x), f.y);
}

mat3 p_rot(vec3 axis, float a) {
	axis = normalize(axis);
	float s = sin(a);
	float c = cos(a);
	float oc = 1.0 - c;
	return mat3(vec3(oc * axis.x * axis.x + c, oc * axis.x * axis.y + axis.z * s, oc * axis.z * axis.x - axis.y * s),
		vec3(oc * axis.x * axis.y - axis.z * s, oc * axis.y * axis.y + c, oc * axis.y * axis.z + axis.x * s),
		vec3(oc * axis.z * axis.x + axis.y * s, oc * axis.y * axis.z - axis.x * s, oc * axis.z * axis.z + c));
}

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 seed = vec3(p_hash(id * 1.71), p_hash(id * 5.37 + 2.0), p_hash(id * 9.13 + 7.0));
	vec2 wd = normalize(wind_direction + vec2(0.0001));
	vec3 cam = CAMERA_POSITION_WORLD;
	float span = radius * 2.0;

	vec2 home = seed.xy * span + wd * TIME * drift * (0.6 + seed.z * 0.8);
	vec2 xz = cam.xz + mod(home - cam.xz + radius, span) - radius;
	float gust = p_noise(xz * wind_scale - wd * TIME * wind_speed);
	float t = TIME + seed.z * 50.0;
	xz += vec2(sin(t * 1.1 + seed.x * 6.0), cos(t * 0.8 + seed.y * 6.0)) * 0.35;
	vec3 center = vec3(xz.x, 0.0, xz.y);
	float ground = landscape_height(center);
	float h = mix(height_min, height_max, seed.z * seed.z) + gust * gust_lift + sin(t * 0.9) * 0.15;

	vec2 to_p = xz - player_position.xz;
	float pd = length(to_p);
	if (swirl_radius > 0.0 && pd < swirl_radius && pd > 0.001) {
		float k = 1.0 - pd / swirl_radius;
		vec2 tang = vec2(-to_p.y, to_p.x) / pd;
		center.xz += (tang * 0.8 + to_p / pd * 0.5) * k * swirl_strength;
		h += k * swirl_strength * 0.6;
	}
	for (int i = 0; i < MAX_BURSTS; i++) {
		if (i >= burst_count) {
			break;
		}
		vec4 a = bursts_a[i];
		vec4 b = bursts_b[i];
		vec2 d = center.xz - a.xy;
		float dist = length(d);
		float ring = b.x * b.y;
		float hit = exp(-pow((dist - ring) / (1.0 + ring * 0.25), 2.0)) * (1.0 - clamp(ring / max(a.z, 0.01), 0.0, 1.0));
		if (dist > 0.001) {
			center.xz += d / dist * hit * a.w * 1.5;
		}
		h += hit * a.w * 1.6;
	}
	center.y = ground + h;
	float habitat = landscape_inside(center) ? 1.0 : 0.0;
	if (layer_index >= 0) {
		habitat *= smoothstep(layer_threshold * 0.5, layer_threshold, landscape_layer_weight(center, layer_index));
	}
	vec4 w = sky_phase_weights;
	float amount = (w.x + w.y) * day_amount + w.z * dusk_amount + w.w * night_amount;
	amount *= mix(0.4, 1.0, smoothstep(0.25, 0.75, gust)) * (1.0 - landscape_wetness * 0.85);
	float edge = 1.0 - smoothstep(radius * 0.7, radius, distance(center.xz, cam.xz));
	float show = step(seed.y, amount * habitat * edge);
	vec3 axis = vec3(seed.x - 0.5, 0.6, seed.y - 0.5);
	mat3 r = p_rot(axis, t * spin * (0.5 + seed.x) + gust * 3.0);
	vec3 local = r * vec3(VERTEX.x * 0.7, VERTEX.y, 0.0) * size * (0.7 + seed.z * 0.6) * show;
	NORMAL = r * vec3(0.0, 0.0, 1.0);
	v_world = center + local;
	v_tint = seed.x;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(v_world, 1.0)).xyz;
	NORMAL = (inverse(MODEL_MATRIX) * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;

	float petal = 1.0 - smoothstep(0.85, 1.0, length(vec2(q.x * (1.2 + q.y * 0.4), q.y)));
	vec3 col = mix(color_a.rgb, color_b.rgb, v_tint * 0.7);
	col = apply_cloud_shadow(sky_lit(col, sky_response), v_world);
	ALBEDO = col;
	ALPHA = petal;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	BACKLIGHT = col * 0.5;

	vec3 vw = normalize(v_world - CAMERA_POSITION_WORLD);
	float back = pow(clamp(dot(vw, normalize(sky_sun_dir + vec3(0.0, 0.0001, 0.0))), 0.0, 1.0), 3.0);
	float twilight = clamp(sky_phase_weights.x + sky_phase_weights.z + sky_phase_weights.y * 0.25, 0.0, 1.0);
	EMISSION = mix(col, sky_sun_color.rgb, 0.5) * back * twilight * backlit_glow;
	ROUGHNESS = 0.9;
}
