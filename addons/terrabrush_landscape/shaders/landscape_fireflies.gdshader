// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_fireflies.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#define LANDSCAPE_LAYER_WEIGHT

#include "res://addons/terrabrush_landscape/shaders/landscape_sampling.gdshaderinc"

global uniform vec4 sky_phase_weights;
global uniform vec3 player_position;
global uniform vec4 sky_fog_params;
global uniform float landscape_star_shower;
global uniform vec3 sky_sun_dir;
global uniform vec4 sky_sun_color : source_color;

group_uniforms Placement;
uniform float radius = 30.0;
uniform float height_min = 0.15;
uniform float height_max = 1.6;
uniform int layer_index = -1;
uniform float layer_threshold : hint_range(0.0, 1.0) = 0.3;

group_uniforms Look;
uniform vec4 color : source_color = vec4(1.0, 0.93, 0.55, 1.0);
uniform vec4 color_b : source_color = vec4(0.7, 1.0, 0.65, 1.0);
uniform vec4 mote_color : source_color = vec4(0.62, 0.9, 1.0, 1.0);
uniform vec4 mote_color_b : source_color = vec4(0.85, 0.7, 1.0, 1.0);
uniform float brightness : hint_range(0.0, 12.0) = 2.6;
uniform float size = 0.018;
uniform float glow_size : hint_range(1.0, 12.0) = 6.0;
uniform float firefly_share : hint_range(0.0, 1.0) = 0.3;
uniform float night_start : hint_range(0.0, 1.0) = 0.55;
uniform float star_shower_keep : hint_range(0.0, 1.0) = 0.15;
uniform vec4 pollen_color : source_color = vec4(1.0, 0.9, 0.62, 1.0);
uniform float pollen_amount : hint_range(0.0, 1.0) = 0.45;
uniform float pollen_brightness : hint_range(0.0, 4.0) = 1.7;

group_uniforms Motion;
uniform float wander : hint_range(0.0, 3.0) = 0.8;
uniform float speed : hint_range(0.0, 2.0) = 0.3;
uniform float blink_speed : hint_range(0.0, 4.0) = 0.7;
uniform float mote_rise : hint_range(0.0, 2.0) = 0.35;
uniform float mote_life : hint_range(1.0, 20.0) = 7.0;
uniform float flee_radius : hint_range(0.0, 10.0) = 2.6;
uniform float flee_strength : hint_range(0.0, 6.0) = 1.8;

varying float v_light;
varying vec2 v_quad;
varying vec3 v_color;
varying float v_day;

float f_hash(float n) {
	return fract(sin(n) * 43758.5453);
}

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 seed = vec3(f_hash(id * 1.37), f_hash(id * 7.91 + 3.0), f_hash(id * 3.17 + 11.0));
	bool firefly = f_hash(id * 5.11 + 2.0) < firefly_share;
	vec3 cam = CAMERA_POSITION_WORLD;
	float span = radius * 2.0;

	vec2 home = seed.xy * span;
	vec2 xz = cam.xz + mod(home - cam.xz + radius, span) - radius;
	float t = TIME * speed + seed.z * 40.0;
	float life = 1.0;
	float rise = 0.0;
	if (firefly) {
		xz += vec2(sin(t * 1.3 + seed.x * 6.0), cos(t * 0.9 + seed.y * 6.0)) * wander;
	} else {

		float cycle = fract(TIME / mote_life + seed.z);
		rise = cycle * mote_rise * mote_life * 0.35;
		life = smoothstep(0.0, 0.2, cycle) * (1.0 - smoothstep(0.55, 1.0, cycle));
		xz += vec2(sin(cycle * 6.2831 + seed.x * 9.0), cos(cycle * 6.2831 + seed.y * 9.0)) * 0.35 * wander;
	}
	vec2 away = xz - player_position.xz;
	float pd = length(away);
	if (flee_radius > 0.0 && pd < flee_radius && pd > 0.001) {
		xz += away / pd * (1.0 - pd / flee_radius) * flee_strength;
	}
	vec3 center = vec3(xz.x, 0.0, xz.y);
	float ground = landscape_height(center);
	float h = firefly ? mix(height_min + 0.2, height_max, seed.z) + sin(t * 1.7 + seed.x * 9.0) * 0.2 : height_min + rise;
	center.y = ground + h;
	float habitat = landscape_inside(center) ? 1.0 : 0.0;
	if (layer_index >= 0) {
		habitat *= smoothstep(layer_threshold * 0.5, layer_threshold, landscape_layer_weight(center, layer_index));
	}

	float night = smoothstep(night_start, 1.0, sky_phase_weights.w);
	float day = clamp(sky_phase_weights.y + (sky_phase_weights.x + sky_phase_weights.z) * 0.5, 0.0, 1.0) * (1.0 - night);
	v_day = day;
	float amount = max(night, day * pollen_amount);
	amount *= 1.0 - clamp(sky_fog_params.z, 0.0, 1.0) * step(0.5, sky_fog_params.w);
	amount *= mix(1.0, star_shower_keep, clamp(landscape_star_shower, 0.0, 1.0));
	float blink = firefly ? smoothstep(0.3, 1.0, sin(TIME * blink_speed * (0.7 + seed.y) + seed.x * 30.0) * 0.5 + 0.5) : mix(0.55, 1.0, sin(TIME * 2.3 + seed.x * 20.0) * 0.5 + 0.5);
	float edge = 1.0 - smoothstep(radius * 0.7, radius, distance(xz, cam.xz));
	v_light = amount * habitat * edge * blink * life * step(seed.y, amount + 0.001);
	v_color = firefly ? mix(color.rgb, color_b.rgb, seed.y) : mix(mote_color.rgb, mote_color_b.rgb, seed.x);
	if (day > night) {

		vec3 vd = normalize(center - cam);
		float back = pow(clamp(dot(vd, normalize(sky_sun_dir + vec3(0.0, 0.0001, 0.0))), 0.0, 1.0), 4.0);
		v_color = mix(pollen_color.rgb, sky_sun_color.rgb, 0.4) * (0.25 + back * 1.8) * pollen_brightness;
		v_light = amount * habitat * edge * life * step(seed.y, amount + 0.001) * (firefly ? 0.0 : 1.0);
	}
	v_quad = UV * 2.0 - 1.0;
	float s = v_light > 0.001 ? size * glow_size * (firefly ? 1.0 : 0.7) * mix(0.7, 1.3, seed.z) : 0.0;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 world = center + (right * v_quad.x + up * v_quad.y) * s;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	float r = length(v_quad);

	float core = 1.0 - smoothstep(0.0, 1.4 / glow_size, r);
	float glow = exp(-r * r * 9.0) * 0.55;
	float halo = pow(max(1.0 - r, 0.0), 2.5) * 0.22;
	vec3 col = mix(v_color, vec3(1.0), core * 0.7) * core * 1.6 + v_color * (glow + halo);
	ALBEDO = col * brightness * v_light;
}
