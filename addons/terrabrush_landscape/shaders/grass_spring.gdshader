// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/grass_spring.gdshader
shader_type canvas_item;
render_mode blend_disabled, unshaded;

const int MAX_INTERACTORS = 32;
const int MAX_BURSTS = 8;

uniform sampler2D previous : filter_linear, repeat_disable;
uniform sampler2D bend_field : filter_linear, repeat_disable;
uniform bool reset = false;
uniform vec2 shift_uv = vec2(0.0);
uniform float dt = 0.016;
uniform float recover = 0.98;
uniform float stiffness = 38.0;
uniform float damping = 4.5;
uniform vec4 rect = vec4(0.0, 0.0, 128.0, 0.0);
uniform int count = 0;
uniform vec4 interactors[MAX_INTERACTORS];
uniform vec4 velocities[MAX_INTERACTORS];
uniform int burst_count = 0;
uniform vec4 bursts_a[MAX_BURSTS];
uniform vec4 bursts_b[MAX_BURSTS];
uniform float burst_kick = 70.0;
uniform float bow_wave : hint_range(0.0, 1.0) = 0.5;

bool inside(vec2 uv) {
	return uv.x >= 0.0 && uv.y >= 0.0 && uv.x <= 1.0 && uv.y <= 1.0;
}

void fragment() {
	vec2 puv = UV + shift_uv;
	vec4 prev = inside(puv) ? texture(previous, puv) : vec4(0.0);
	vec2 bend = inside(puv) ? texture(bend_field, puv).rg : vec2(0.0);
	vec2 target = prev.ba * recover;
	vec2 world = rect.xy + UV * rect.z;
	float held = 0.0;
	for (int i = 0; i < MAX_INTERACTORS; i++) {
		if (i >= count) {
			break;
		}
		vec4 it = interactors[i];
		float r = max(it.z, 0.01);
		vec2 d = world - it.xy;
		vec2 v0 = velocities[i].xy;
		float sp0 = length(v0);

		if (sp0 > 0.5) {
			vec2 dir = v0 / sp0;
			float ahead = max(dot(d, dir), 0.0);
			d -= dir * ahead * clamp(sp0 * 0.06, 0.0, 0.6) * bow_wave;
		}
		float dist = length(d);
		float ground = 1.0 - smoothstep(r * 0.3, r * 1.2, velocities[i].w);
		float infl = (1.0 - smoothstep(r * 0.25, r, dist)) * abs(it.w) * ground;
		if (infl <= 0.0) {
			continue;
		}
		vec2 v = velocities[i].xy;
		float speed = length(v);
		vec2 away = dist > 0.0001 ? d / dist : vec2(0.0);

		vec2 push = away * 0.8 + (speed > 0.01 ? v / speed : vec2(0.0)) * clamp(speed * 0.2, 0.0, 0.7);
		target = mix(target, push * (1.0 + clamp(speed * 0.06, 0.0, 0.5)), clamp(infl, 0.0, 1.0));
		held = max(held, infl);
	}

	float k = stiffness * mix(1.0, 2.2, held);
	vec2 accel = (target - bend) * k - prev.rg * damping;
	for (int i = 0; i < MAX_BURSTS; i++) {
		if (i >= burst_count) {
			break;
		}
		vec4 a = bursts_a[i];
		vec4 b = bursts_b[i];
		vec2 d = world - a.xy;
		float dist = length(d);
		float ring = b.x * b.y;
		float band = 0.5 + ring * 0.18;
		float life = 1.0 - clamp(ring / max(a.z, 0.01), 0.0, 1.0);
		float front = exp(-pow((dist - ring) / band, 2.0)) * life * life;
		vec2 away = dist > 0.0001 ? d / dist : vec2(0.0);
		accel += away * front * a.w * burst_kick;
	}
	vec2 vel = prev.rg + accel * dt;
	float vl = length(vel);
	if (vl > 30.0) {
		vel *= 30.0 / vl;
	}
	COLOR = reset ? vec4(0.0) : vec4(vel, target);
}
