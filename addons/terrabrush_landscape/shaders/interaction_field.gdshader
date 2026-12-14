// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/interaction_field.gdshader
shader_type canvas_item;
render_mode blend_disabled, unshaded;

const int MAX_INTERACTORS = 32;
const int MAX_BURSTS = 8;

uniform sampler2D previous : filter_linear, repeat_disable;
uniform sampler2D spring : filter_linear, repeat_disable;
uniform bool reset = false;
uniform vec2 shift_uv = vec2(0.0);
uniform float dt = 0.016;
uniform float press_recover = 0.99;
uniform float wake_recover = 0.95;
uniform vec4 rect = vec4(0.0, 0.0, 128.0, 0.0);
uniform int count = 0;
uniform vec4 interactors[MAX_INTERACTORS];
uniform vec4 velocities[MAX_INTERACTORS];
uniform int burst_count = 0;
uniform vec4 bursts_a[MAX_BURSTS];
uniform vec4 bursts_b[MAX_BURSTS];

bool inside(vec2 uv) {
	return uv.x >= 0.0 && uv.y >= 0.0 && uv.x <= 1.0 && uv.y <= 1.0;
}

void fragment() {
	vec2 puv = UV + shift_uv;
	vec4 prev = inside(puv) ? texture(previous, puv) : vec4(0.0);
	vec4 vel = inside(puv) ? texture(spring, puv) : vec4(0.0);
	vec2 bend = prev.rg + vel.rg * dt;
	float bl = length(bend);
	if (bl > 1.6) {
		bend *= 1.6 / bl;
	}
	vec4 f = vec4(bend, prev.b * press_recover, prev.a * wake_recover);
	vec2 world = rect.xy + UV * rect.z;
	for (int i = 0; i < MAX_INTERACTORS; i++) {
		if (i >= count) {
			break;
		}
		vec4 it = interactors[i];
		float r = max(it.z, 0.01);
		float dist = distance(world, it.xy);

		float ground = 1.0 - smoothstep(r * 0.3, r * 1.2, velocities[i].w);
		float infl = (1.0 - smoothstep(r * 0.25, r, dist)) * abs(it.w) * ground;
		if (infl <= 0.0) {
			continue;
		}
		float speed = length(velocities[i].xy);
		f.b = max(f.b, infl * clamp(0.35 + speed * 0.1, 0.0, 1.0));
		if (it.w < 0.0) {
			f.a = max(f.a, infl * clamp(speed * 0.35, 0.15, 1.0));
		}
	}

	for (int i = 0; i < MAX_BURSTS; i++) {
		if (i >= burst_count) {
			break;
		}
		vec4 a = bursts_a[i];
		if (bursts_b[i].x < 0.08 && a.w > 0.5) {
			float dist = distance(world, a.xy);
			f.b = max(f.b, (1.0 - smoothstep(a.z * 0.15, a.z * 0.45, dist)) * clamp(a.w - 0.4, 0.0, 1.0));
		}
	}
	COLOR = reset ? vec4(0.0) : f;
}
