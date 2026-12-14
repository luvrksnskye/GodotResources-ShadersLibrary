// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_mist.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://addons/terrabrush_landscape/shaders/landscape_sampling.gdshaderinc"

global uniform vec4 sky_phase_weights;
global uniform vec4 sky_horizon_color : source_color;
global uniform vec4 sky_top_color : source_color;
global uniform vec4 sky_sun_color : source_color;
global uniform vec3 sky_sun_dir;
global uniform float sky_night_strength;
global uniform vec3 player_position;
global uniform vec4 sky_fog_color : source_color;
global uniform vec4 sky_fog_params;
global uniform vec4 sky_fog_glow : source_color;

uniform sampler2D depth_tex : hint_depth_texture, filter_linear, repeat_disable;

group_uniforms Shape;
uniform float thickness : hint_range(0.1, 10.0) = 2.2;
uniform int layer_count = 5;
uniform float radius = 70.0;
uniform float softness : hint_range(0.05, 6.0) = 3.0;
uniform float near_fade : hint_range(0.0, 10.0) = 4.0;

group_uniforms Amount;
uniform float density : hint_range(0.0, 2.0) = 0.46;
uniform float dawn_amount : hint_range(0.0, 1.0) = 1.0;
uniform float day_amount : hint_range(0.0, 1.0) = 0.14;
uniform float dusk_amount : hint_range(0.0, 1.0) = 0.45;
uniform float night_amount : hint_range(0.0, 2.0) = 1.15;
uniform float valley_boost : hint_range(0.0, 2.0) = 0.8;

group_uniforms Look;
uniform vec4 day_tint : source_color = vec4(1.0, 0.97, 1.0, 1.0);
uniform vec4 night_tint : source_color = vec4(0.5, 0.6, 0.9, 1.0);
uniform float sun_glow : hint_range(0.0, 2.0) = 0.6;
uniform float noise_scale = 0.05;
uniform vec2 drift = vec2(0.35, 0.12);
uniform float breakup : hint_range(0.0, 1.0) = 0.75;
uniform float player_clear : hint_range(0.0, 4.0) = 1.4;
uniform float follow_sky_fog : hint_range(0.0, 1.0) = 1.0;
uniform float moon_floor : hint_range(0.0, 1.0) = 0.6;
uniform float night_glow : hint_range(0.0, 4.0) = 1.5;

varying float v_layer;
varying vec3 v_world;
varying float v_mist;
varying vec3 v_col;

float m_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float m_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(m_hash(i), m_hash(i + vec2(1.0, 0.0)), f.x), mix(m_hash(i + vec2(0.0, 1.0)), m_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

bool sky_fog_live() {
	return sky_fog_params.w > 0.5 && follow_sky_fog > 0.0;
}

float mist_amount() {
	vec4 w = sky_phase_weights;
	float a = w.x * dawn_amount + w.y * day_amount + w.z * dusk_amount + w.w * night_amount;
	if (sky_fog_live()) {

		float k = clamp(sky_fog_params.x / 1.2, 0.3, 1.8) * (1.0 + sky_fog_params.z * 0.6);
		a *= mix(1.0, k, follow_sky_fog);
	}
	return a;
}

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_layer = INSTANCE_CUSTOM.x;
	float ground = landscape_height(world);

	float around = (landscape_height(world + vec3(6.0, 0.0, 0.0)) + landscape_height(world - vec3(6.0, 0.0, 0.0)) + landscape_height(world + vec3(0.0, 0.0, 6.0)) + landscape_height(world - vec3(0.0, 0.0, 6.0))) * 0.25;
	float valley = clamp((around - ground) * 0.6, 0.0, 1.0);

	float ripple = (m_noise(world.xz * 0.07 + v_layer * 5.0 + TIME * 0.02) - 0.5) * thickness * 0.35;
	world.y = ground + 0.04 + v_layer * thickness * (1.0 + valley * 0.5) + ripple * v_layer;
	v_world = world;
	VERTEX = world - MODEL_MATRIX[3].xyz;
	float amount = mist_amount() * density;
	vec2 p = world.xz * noise_scale;
	vec2 move = drift * TIME * noise_scale;
	float n = m_noise(p + move) * 0.6 + m_noise(p * 2.7 - move * 1.6 + v_layer * 3.1) * 0.3 + m_noise(p * 6.3 + move * 2.2) * 0.1;
	float wisps = mix(1.0, smoothstep(0.25, 0.85, n), breakup);
	float layer = pow(1.0 - v_layer, 1.6);

	float edge = 1.0 - smoothstep(radius * 0.3, radius, distance(world.xz, CAMERA_POSITION_WORLD.xz));
	edge *= edge;
	float inside = landscape_inside(world) ? 1.0 : 0.0;
	v_mist = amount * wisps * layer * edge * inside * (1.0 + valley * valley_boost) / float(max(layer_count, 1)) * 2.2;
	float night = clamp(sky_night_strength, 0.0, 1.0);

	vec3 base = mix(sky_horizon_color.rgb * day_tint.rgb, night_tint.rgb * 0.95 + sky_top_color.rgb * 0.2, night);
	if (sky_fog_live()) {
		vec3 live = sky_fog_color.rgb * max(sky_fog_color.a, moon_floor) + sky_fog_glow.rgb * sky_fog_params.y * night_glow * 4.0;
		base = mix(base, live, follow_sky_fog);
	}
	vec3 view = normalize(world - CAMERA_POSITION_WORLD);
	float toward_sun = pow(clamp(dot(view, normalize(sky_sun_dir + vec3(0.0, 0.0001, 0.0))), 0.0, 1.0), 6.0);
	v_col = base + sky_sun_color.rgb * toward_sun * sun_glow * (1.0 - night);
}

void fragment() {
	if (v_mist <= 0.002) {
		discard;
	}
	float d_cam = distance(v_world, CAMERA_POSITION_WORLD);
	float near = smoothstep(0.0, max(near_fade, 0.01), d_cam - 0.5);
	float depth_raw = texture(depth_tex, SCREEN_UV).r;
	vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
	float scene = -(up.z / up.w);
	float soft = clamp((scene - (-VERTEX.z)) / softness, 0.0, 1.0);

	float clear = 1.0 - (1.0 - smoothstep(0.3, max(player_clear, 0.31), distance(v_world.xz, player_position.xz))) * step(0.001, player_clear);
	ALBEDO = v_col;
	ALPHA = clamp(v_mist * near * soft * clear, 0.0, 0.6);
}
