// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Space/Shaders/space_glitter.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform vec3 tint = vec3(0.5972, 0.552, 1.0);
uniform float quad_px = 4.0;
uniform float sigma_px = 0.8;
uniform float energy = 0.38;
uniform float px_per_rad = 1832.64;
uniform float twinkle = 0.25;
uniform float open_sky_distance = 60000.0;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

varying float v_bright;
varying float v_seed;

void vertex() {
	vec3 center = MODEL_MATRIX[3].xyz;
	float s = length(CAMERA_POSITION_WORLD - center) * quad_px / px_per_rad;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, vec4(center, 1.0));
	v_bright = INSTANCE_CUSTOM.x;
	v_seed = INSTANCE_CUSTOM.y;
}

void fragment() {
	vec2 d = (UV - 0.5) * quad_px;
	float g = exp(-dot(d, d) / (2.0 * sigma_px * sigma_px));
	float tw = 1.0 - twinkle + twinkle * (0.5 + 0.5 * sin(TIME * 3.0 + v_seed * 60.0));
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float open = step(open_sky_distance, -behind.z / behind.w);
	ALBEDO = tint * v_bright * g * energy * tw * open;
}
