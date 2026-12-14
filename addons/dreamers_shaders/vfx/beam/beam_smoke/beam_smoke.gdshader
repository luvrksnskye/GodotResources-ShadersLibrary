// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Ark/Shaders/vfx_ark_smoke.gdshader
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform vec3 hot : source_color = vec3(1.0, 0.62, 0.32);
uniform vec3 cool : source_color = vec3(0.35, 0.22, 0.2);
uniform float glow = 2.5;
uniform float density = 0.75;

varying float v_seed;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	float sx = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * sx, INV_VIEW_MATRIX[1] * sx, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	v_seed = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float age = 1.0 - COLOR.a;
	float n = vnoise(UV * 4.0 + v_seed * 17.0 + TIME * 0.3) * 0.6 + vnoise(UV * 9.0 - TIME * 0.5) * 0.4;
	float shape = smoothstep(1.0, 0.25, length(p) + (n - 0.5) * 0.7);
	float a = shape * smoothstep(age, age + 0.35, n) * density * COLOR.a;
	vec3 col = mix(hot * glow, SKY_LIT(cool, 0.5), smoothstep(0.0, 0.45, age));
	ALBEDO = col * clamp(a, 0.0, 1.0);
}
