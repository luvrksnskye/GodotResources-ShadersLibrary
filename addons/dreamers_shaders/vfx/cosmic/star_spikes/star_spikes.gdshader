// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_star_spikes.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

uniform sampler2D ramp_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform float spike_length = 2.4;
uniform float thickness = 1.0;
uniform float emission = 4.0;
uniform float twist = 1.2;
instance uniform float progress = 0.0;

varying float v_along;
varying float v_seed;
varying float v_life;

float elastic(float t) {
	t = clamp(t, 0.0, 1.0);
	return 1.0 - pow(2.0, -9.0 * t) * cos(t * 13.0);
}

void vertex() {
	vec3 dir = normalize(CUSTOM0.xyz);
	float seed = CUSTOM0.w;
	float p = clamp(progress, 0.0, 1.0);
	v_seed = seed;
	v_life = p;
	float along = dot(VERTEX, dir);
	vec3 perp = VERTEX - dir * along;
	float grow = elastic(p * 2.2 - seed * 0.15);
	float len = spike_length * (0.45 + seed * 0.9) * grow * (1.0 - smoothstep(0.75, 1.0, p) * 0.7);
	float thin = thickness * (1.0 - smoothstep(0.15, 0.85, p) * 0.85);
	v_along = along;
	vec3 pos = dir * along * len + perp * thin;
	float a = p * twist;
	float s = sin(a);
	float c = cos(a);
	VERTEX = vec3(pos.x * c - pos.z * s, pos.y, pos.x * s + pos.z * c);
}

void fragment() {
	float core = pow(1.0 - clamp(v_along, 0.0, 1.0), 0.8);
	vec3 ramp = texture(ramp_tex, vec2(clamp(0.95 - v_along * 0.7 + v_seed * 0.1, 0.0, 1.0), 0.5)).rgb;
	float fade = 1.0 - smoothstep(0.6, 1.0, v_life);
	ALBEDO = ramp * emission * core * fade * (1.0 + 2.0 * (1.0 - smoothstep(0.0, 0.12, v_life)));
	ALBEDO *= 1.0 + SKY_NIGHT * night_glow_boost;
}
