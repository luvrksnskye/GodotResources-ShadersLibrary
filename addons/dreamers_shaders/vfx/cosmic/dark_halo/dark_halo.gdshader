// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_dark_halo.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float darkness = 0.92;
uniform float swirl = 2.5;
uniform float arms = 4.0;
instance uniform float strength = 1.0;

varying float v_near;

void vertex() {
	mat4 face = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	vec3 scale = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	float cam_d = length(CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz);
	v_near = clamp((cam_d - scale.x * 0.45) / max(scale.x * 0.35, 0.001), 0.0, 1.0);
	MODELVIEW_MATRIX = VIEW_MATRIX * face * mat4(vec4(scale.x, 0.0, 0.0, 0.0), vec4(0.0, scale.y, 0.0, 0.0), vec4(0.0, 0.0, scale.z, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 c = UV - 0.5;
	float r = length(c) * 2.0;
	float a = atan(c.y, c.x);
	vec2 polar = vec2(a / TAU + r * 0.6 - TIME * 0.08 * swirl, r * 1.5 - TIME * 0.4);
	float n = texture(noise_tex, polar).g;
	float arm = 0.5 + 0.5 * sin(a * arms + r * 9.0 - TIME * swirl);
	float body = 1.0 - smoothstep(0.25, 1.0, r + (n - 0.5) * 0.45 - arm * 0.12);
	ALBEDO = vec3(0.0);
	ALPHA = clamp(body * darkness * strength * v_near, 0.0, 1.0);
}
