// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Ark/Shaders/vfx_ark_strip.gdshader
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform vec3 core : source_color = vec3(0.85, 0.95, 1.0);
uniform float energy = 5.0;
uniform float flicker = 0.0;
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

float hash(float x) {
	return fract(sin(x * 91.7) * 43758.5453);
}

void fragment() {
	float across = abs(UV.y * 2.0 - 1.0);
	float body = exp(-across * across * 6.0);
	float hot = exp(-across * across * 60.0);
	float head = smoothstep(0.0, 0.25, UV.x);
	float tail = smoothstep(1.0, 0.75, UV.x) * 0.6 + 0.4;
	float fl = mix(1.0, step(0.35, hash(floor(TIME * 24.0) + COLOR.a * 13.0)) * 1.4, flicker);
	vec3 col = mix(COLOR.rgb, core, hot);
	float k = (body * 0.7 + hot) * head * tail * COLOR.a * fl * energy * (1.0 + SKY_NIGHT * night_glow_boost);
	ALBEDO = col * k;
}
