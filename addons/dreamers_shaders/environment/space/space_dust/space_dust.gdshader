// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Space/Shaders/space_dust.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

#include "res://addons/dreamers_shaders/core/includes/space_light.gdshaderinc"

uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);

uniform vec3 tint : source_color = vec3(0.8, 0.82, 1.0);
uniform float energy = 1.4;
uniform float twinkle = 0.4;

varying float v_life;
varying float v_seed;

void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
	v_life = INSTANCE_CUSTOM.y;
	v_seed = fract(MODEL_MATRIX[3].x * 0.137 + MODEL_MATRIX[3].z * 0.291);
}

void fragment() {
	vec2 d = UV - 0.5;
	float r2 = dot(d, d) * 4.0;
	float core = exp(-r2 * 18.0);
	float arms = exp(-abs(d.x) * 60.0) * exp(-abs(d.y) * 6.0) + exp(-abs(d.y) * 60.0) * exp(-abs(d.x) * 6.0);
	float fade = sin(clamp(v_life, 0.0, 1.0) * PI);
	float tw = 1.0 - twinkle + twinkle * (0.5 + 0.5 * sin(TIME * 7.0 + v_seed * 40.0));
	vec3 light = mix(vec3(1.0), space_linear(sky_sun_color.rgb), 0.5);
	ALBEDO = tint * light * (core + arms * 0.35) * energy * fade * tw;
}
