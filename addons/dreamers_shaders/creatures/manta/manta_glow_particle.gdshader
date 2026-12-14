// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Creatures/Manta/Shaders/manta_glow_particle.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_disabled;

group_uniforms Glow;
uniform vec4 glow_color : source_color = vec4(0.65, 0.85, 1.0, 1.0);
uniform float glow_intensity : hint_range(0.0, 8.0) = 2.2;
uniform float glow_falloff : hint_range(0.5, 6.0) = 2.5;
uniform float core_boost : hint_range(0.0, 4.0) = 1.6;

void vertex() {
	mat4 bb = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	bb[0] *= sx;
	bb[1] *= sy;
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float r = length(centered) * 2.0;
	float glow = 1.0 - smoothstep(0.0, 1.0, r);
	glow = pow(glow, glow_falloff);
	float core = (1.0 - smoothstep(0.0, 0.4, r)) * core_boost;
	vec3 col = glow_color.rgb * COLOR.rgb;
	ALBEDO = col * glow_intensity;
	ALPHA = clamp((glow + core) * COLOR.a, 0.0, 1.0);
}
