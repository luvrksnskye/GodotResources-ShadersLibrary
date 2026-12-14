// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/ripple_field.gdshader
shader_type canvas_item;
render_mode blend_disabled, unshaded;

const int MAX_INTERACTORS = 32;
const int MAX_BURSTS = 8;

uniform sampler2D previous : filter_linear, repeat_disable;
uniform bool reset = false;
uniform vec2 shift_uv = vec2(0.0);
uniform vec2 texel = vec2(0.00390625);
uniform float damping = 0.985;
uniform float wave_speed : hint_range(0.05, 0.5) = 0.4;
uniform float smoothing : hint_range(0.0, 0.5) = 0.08;
uniform float step_strength = 1.0;
uniform vec4 rect = vec4(0.0, 0.0, 64.0, 0.0);
uniform int count = 0;
uniform vec4 interactors[MAX_INTERACTORS];
uniform vec4 velocities[MAX_INTERACTORS];
uniform int burst_count = 0;
uniform vec4 bursts_a[MAX_BURSTS];
uniform vec4 bursts_b[MAX_BURSTS];
uniform float time_seconds = 0.0;
uniform float rain = 0.0;
uniform float rain_on_water = 0.0;
global uniform float landscape_rain;

float sample_h(vec2 uv) {
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		return 0.0;
	}
	return texture(previous, uv).r;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}

float gauss(float d, float r) {
	return exp(-(d * d) / max(r * r, 0.0001));
}

void fragment() {
	vec2 uv = UV + shift_uv;
	vec4 prev = texture(previous, clamp(uv, vec2(0.0), vec2(1.0)));
	float c = prev.r;
	vec2 tx = vec2(texel.x, 0.0);
	vec2 ty = vec2(0.0, texel.y);
	float n4 = sample_h(uv + tx) + sample_h(uv - tx) + sample_h(uv + ty) + sample_h(uv - ty);
	float nd = sample_h(uv + tx + ty) + sample_h(uv + tx - ty) + sample_h(uv - tx + ty) + sample_h(uv - tx - ty);
	float lap = (4.0 * n4 + nd - 20.0 * c) / 6.0;
	float h = (2.0 * c - prev.g + wave_speed * lap) * damping;
	float avg = (n4 * 2.0 + nd + c * 4.0) / 16.0;
	h = mix(h, avg + (h - c), smoothing);
	vec2 world = rect.xy + UV * rect.z;
	float add = 0.0;
	for (int i = 0; i < MAX_INTERACTORS; i++) {
		if (i >= count) {
			break;
		}
		vec4 it = interactors[i];

		if (velocities[i].z < 0.5) {
			continue;
		}
		float speed = length(velocities[i].xy);

		float amount = clamp(speed * 0.004, 0.0, 0.025) * abs(it.w) * step_strength;
		add += gauss(distance(world, it.xy), max(it.z * 0.45, 0.25)) * amount;
	}
	for (int i = 0; i < MAX_BURSTS; i++) {
		if (i >= burst_count) {
			break;
		}
		vec4 a = bursts_a[i];
		vec4 b = bursts_b[i];

		if (b.x < 0.05) {
			add += gauss(distance(world, a.xy), max(a.z * 0.18, 0.4)) * a.w * 0.025;
		}
	}
	float rain_now = max(rain, landscape_rain) * rain_on_water;

	if (rain_now > 0.0) {
		vec2 cell = floor(world * 0.45);
		float tick = floor(time_seconds * 1.5 + hash(cell) * 6.0);
		if (hash(cell + tick) < rain_now * 0.012) {
			add += gauss(distance(fract(world * 0.45), vec2(0.5)), 0.08) * 0.012;
		}
	}
	h += add;
	COLOR = reset ? vec4(0.0) : vec4(h, c, 0.0, 1.0);
}
