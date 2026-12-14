// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Tests/Scripts/voxel_cubes.gdshader
shader_type spatial;
render_mode cull_back;

group_uniforms Build;
uniform float progress : hint_range(0.0, 1.0) = 0.1;
uniform float window : hint_range(0.01, 1.0) = 0.22;
uniform float softness : hint_range(0.0, 0.2) = 0.04;
uniform float rise = 0.01;
uniform float half_size = 0.005;

group_uniforms Glow;
uniform vec4 cold_color : source_color = vec4(0.3, 0.78, 1.0, 1.0);
uniform vec4 white_color : source_color = vec4(0.93, 0.97, 1.0, 1.0);
uniform float emission_strength = 9.0;
uniform float glitch : hint_range(0.0, 1.0) = 0.6;
group_uniforms;

varying float v_life;
varying float v_appear;
varying float v_seed;
varying vec3 v_local;

float hash11(float x) {
	return fract(sin(x * 127.1) * 43758.5453);
}

void vertex() {
	float threshold = INSTANCE_CUSTOM.x;
	v_seed = INSTANCE_CUSTOM.y;
	v_appear = smoothstep(threshold - softness, threshold + softness, progress);
	v_life = clamp((progress - threshold) / max(window, 0.0001), 0.0, 1.0);
	v_local = VERTEX;
	VERTEX *= v_appear;
	VERTEX.y += rise * (1.0 - v_life) * v_appear;
}

void fragment() {
	float fade = 1.0 - smoothstep(0.8, 1.0, v_life);
	if (fade < 0.02 || v_appear < 0.02) {
		discard;
	}

	vec3 d = 1.0 - clamp(abs(v_local) / max(half_size, 0.0001), 0.0, 1.0);
	float edge = clamp(1.0 - min(min(d.x + d.y, d.y + d.z), d.x + d.z), 0.0, 1.0);
	float birth = 1.0 - smoothstep(0.0, 0.3, v_life);
	float pulse = 0.7 + 0.3 * sin(TIME * 9.0 + v_seed * TAU);
	float flick = mix(1.0, 0.3 + 0.7 * hash11(floor(TIME * 30.0) + v_seed * 57.0), glitch * birth);
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.0);
	float e = ((0.35 + 1.6 * birth) * pulse * flick + edge * 1.2 + rim * 0.8) * fade;

	ALBEDO = vec3(0.02, 0.03, 0.05);
	ROUGHNESS = 0.4;
	EMISSION = mix(cold_color.rgb, white_color.rgb, birth) * e * emission_strength;
}
