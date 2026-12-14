// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_orbit_ribbon.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

uniform vec4 head_color : source_color = vec4(1.0, 0.95, 1.0, 1.0);
uniform vec4 mid_color : source_color = vec4(1.0, 0.45, 0.8, 1.0);
uniform vec4 tail_color : source_color = vec4(0.45, 0.35, 1.0, 1.0);
uniform float speed = 0.55;
uniform float length_frac = 0.55;
uniform float wave = 0.22;
uniform float wave_count = 2.0;
uniform float emission = 4.0;
instance uniform float phase = 0.0;
instance uniform float fade = 1.0;

varying float v_along;

void vertex() {
	float a = UV.x * TAU;
	float w = sin(a * wave_count + TIME * 1.7 + phase * TAU) * wave;
	VERTEX.y += w;
	VERTEX.xz *= 1.0 + cos(a * wave_count * 0.5 + TIME * 1.1 + phase * 3.0) * wave * 0.6;
	v_along = fract(UV.x - TIME * speed - phase);
}

void fragment() {
	float head = 1.0 - v_along;
	float body = smoothstep(1.0 - length_frac, 1.0, head);
	if (body <= 0.001) {
		discard;
	}
	float across = abs(UV.y - 0.5) * 2.0;
	float width = mix(0.15, 1.0, pow(body, 1.5));
	float core = 1.0 - smoothstep(0.0, width, across);
	float glow = exp(-across * 4.0 / max(width, 0.05));
	float t = 1.0 - body;
	vec3 col = mix(head_color.rgb, mid_color.rgb, smoothstep(0.0, 0.35, t));
	col = mix(col, tail_color.rgb, smoothstep(0.35, 1.0, t));
	ALBEDO = col * emission * (core * 1.3 + glow * 0.6) * body * fade;
	ALBEDO *= 1.0 + SKY_NIGHT * night_glow_boost;
}
