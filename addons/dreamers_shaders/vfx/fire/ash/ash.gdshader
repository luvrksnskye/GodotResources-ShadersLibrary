// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_ash.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, fog_disabled, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 ash : source_color = vec4(0.42, 0.35, 0.42, 1.0);
uniform vec4 ash_dark : source_color = vec4(0.17, 0.1, 0.17, 1.0);
uniform vec4 rim : source_color = vec4(1.0, 0.31, 0.545, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.56, 0.32, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.88, 0.64, 1.0);
uniform float glow = 3.2;
uniform float tumble = 4.0;
uniform float cool_time = 0.6;
uniform float sky_react : hint_range(0.0, 1.0) = 0.6;

instance uniform float strength = 1.0;
instance uniform float progress : hint_range(-1.0, 1.0) = -1.0;

varying float v_life;
varying float v_seed;

mat3 turn(vec3 axis, float a) {
	float s = sin(a);
	float c = cos(a);
	float o = 1.0 - c;
	return mat3(
		vec3(c + axis.x * axis.x * o, axis.y * axis.x * o + axis.z * s, axis.z * axis.x * o - axis.y * s),
		vec3(axis.x * axis.y * o - axis.z * s, c + axis.y * axis.y * o, axis.z * axis.y * o + axis.x * s),
		vec3(axis.x * axis.z * o + axis.y * s, axis.y * axis.z * o - axis.x * s, c + axis.z * axis.z * o));
}

void vertex() {
	v_life = progress >= 0.0 ? progress : INSTANCE_CUSTOM.y;
	v_seed = fract(float(INSTANCE_ID) * 0.7548 + INSTANCE_CUSTOM.x * 0.0173) * 10.0;
	vec3 axis = normalize(vec3(sin(v_seed * 12.9), cos(v_seed * 7.3), sin(v_seed * 3.1 + 1.0)) + vec3(0.001));
	mat3 r = turn(axis, TIME * tumble * (0.5 + fract(v_seed * 5.3)) + v_seed * TAU);
	VERTEX = r * VERTEX;
	NORMAL = r * NORMAL;
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 1.0 + 0.7 * fract(v_seed * 3.7));
	float n = texture(noise_tex, UV * 0.6 + vec2(v_seed * 0.31, v_seed * 0.17)).r;
	float cracks = smoothstep(0.62, 0.8, texture(noise_tex, UV * 1.8 + vec2(v_seed * 0.53, 0.2)).g);
	float edge = length(p) * 2.0 + (n - 0.5) * 0.8;
	float shape = 1.0 - smoothstep(0.6, 0.78, edge);
	if (shape < 0.02) {
		discard;
	}
	float age = clamp(v_life, 0.0, 1.0);
	float whole = 1.0 - smoothstep(0.0, cool_time, age);
	float linger = 1.0 - smoothstep(cool_time * 0.6, 0.92, age);
	float heat = clamp(whole + (smoothstep(0.3, 0.72, edge) * 0.8 + cracks * 0.6) * linger, 0.0, 1.0);
	vec3 cold = SKY_LIT(mix(ash_dark.rgb, ash.rgb, n), sky_react);
	vec3 fire = mix(rim.rgb, hot.rgb, smoothstep(0.35, 0.75, heat));
	fire = mix(fire, core.rgb, smoothstep(0.82, 1.0, heat) * (1.0 - smoothstep(0.35, 0.6, edge)));
	ALBEDO = mix(cold, fire * glow * (0.4 + 0.6 * heat), smoothstep(0.06, 0.4, heat));
	ALPHA = shape * strength * (1.0 - smoothstep(0.78, 1.0, age));
}
