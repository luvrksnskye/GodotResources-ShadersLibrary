// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Ark/Shaders/ark_outline.gdshader
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;

uniform vec3 color : source_color = vec3(0.04, 0.05, 0.12);
uniform float width_px = 1.6;
uniform float fade_start = 350.0;
uniform float fade_end = 1100.0;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float dist = length(view.xyz);
	float k = 1.0 - smoothstep(fade_start, fade_end, dist);
	vec4 clip = PROJECTION_MATRIX * view;
	vec3 n = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	vec2 dir = normalize((PROJECTION_MATRIX * vec4(n, 0.0)).xy + vec2(1e-5));
	clip.xy += dir * width_px * k * 2.0 / VIEWPORT_SIZE * clip.w;
	POSITION = k > 0.001 ? clip : vec4(0.0, 0.0, 2.0, 1.0);
}

void fragment() {
	ALBEDO = color;
}
