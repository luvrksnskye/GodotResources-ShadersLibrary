// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/star_fragment.gdshader
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;

global uniform float sky_night_strength;

uniform vec4 core_color : source_color = vec4(1.0, 0.97, 0.86, 1.0);
uniform vec4 mid_color : source_color = vec4(1.0, 0.86, 0.62, 1.0);
uniform vec4 rim_a : source_color = vec4(0.72, 0.86, 1.0, 1.0);
uniform vec4 rim_b : source_color = vec4(0.93, 0.72, 1.0, 1.0);
uniform float brightness : hint_range(0.0, 8.0) = 2.4;
uniform float bands : hint_range(1.0, 6.0) = 3.0;
uniform float pulse_speed = 2.2;

varying vec4 v_custom;
varying vec3 v_local;

void vertex() {
	v_custom = INSTANCE_CUSTOM;
	v_local = VERTEX;
}

void fragment() {
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = 1.0 - ndv;

	float t = floor(rim * bands + 0.5) / bands;
	vec3 rim_col = mix(rim_a.rgb, rim_b.rgb, fract(v_custom.g + rim * 0.6 + TIME * 0.05));
	vec3 col = mix(core_color.rgb, mid_color.rgb, smoothstep(0.2, 0.55, t));
	col = mix(col, rim_col, smoothstep(0.55, 0.9, t));
	float pulse = 0.85 + 0.15 * sin(TIME * pulse_speed + v_custom.g * 30.0 + length(v_local) * 4.0);
	float glow = clamp(v_custom.r, 0.0, 1.0);
	ALBEDO = col * brightness * pulse * glow * mix(1.0, 1.25, sky_night_strength);
}
