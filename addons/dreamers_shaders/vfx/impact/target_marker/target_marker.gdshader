// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_target_marker.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform vec4 soft_color : source_color = vec4(0.45, 0.65, 1.0, 1.0);
uniform vec4 lock_color : source_color = vec4(1.0, 0.45, 0.8, 1.0);
uniform float screen_size = 0.07;
uniform float glow = 2.2;

instance uniform float locked = 0.0;
instance uniform float appear = 1.0;

void vertex() {
	float dist = length((MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
	float s = dist * screen_size * mix(1.0, 1.25, locked) * appear;
	mat4 face = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * face * mat4(vec4(s, 0.0, 0.0, 0.0), vec4(0.0, s, 0.0, 0.0), vec4(0.0, 0.0, s, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

float band(float x, float center, float width) {
	return smoothstep(width, 0.0, abs(x - center));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);

	float a = atan(p.y, p.x) + TIME * 0.8;
	float seg = step(0.32, fract(a / (TAU / 4.0)));
	float soft_ring = band(r, 0.72, 0.05) * seg + band(r, 0.08, 0.06) * 0.6;

	float pulse = 1.0 + 0.08 * sin(TIME * 7.0);
	float c = cos(TIME * 1.2);
	float s = sin(TIME * 1.2);
	vec2 q = mat2(vec2(c, -s), vec2(s, c)) * p / pulse;
	float diamond = band(abs(q.x) + abs(q.y), 0.78, 0.055);
	float ticks = 0.0;
	ticks += band(abs(q.x), 0.0, 0.035) * step(0.82, abs(q.y)) * step(abs(q.y), 1.0);
	ticks += band(abs(q.y), 0.0, 0.035) * step(0.82, abs(q.x)) * step(abs(q.x), 1.0);
	float core = band(r, 0.0, 0.12);
	float lock_shape = diamond + ticks * 0.9 + core;

	vec3 col = mix(soft_color.rgb * soft_ring * 0.75, lock_color.rgb * lock_shape, locked);
	ALBEDO = col * glow * appear;
	ALPHA = 1.0;
}
