// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Shaders/vfx_particle_flare.gdshader
shader_type spatial;
render_mode blend_add, cull_disabled, unshaded, depth_draw_never, shadows_disabled;

uniform sampler2D flare_texture : source_color, filter_linear_mipmap;
uniform vec4 flare_tint : source_color = vec4(0.75, 0.88, 1.00, 1.0);
uniform vec4 flare_core : source_color = vec4(1.00, 1.00, 1.00, 1.0);
uniform float intensity : hint_range(0.0, 6.0) = 1.8;
uniform float pulse_speed = 1.4;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.30;

varying float v_seed;

void vertex() {
	vec3 wp = MODEL_MATRIX[3].xyz;
	v_seed = fract(sin(dot(wp.xz, vec2(12.9898, 78.233))) * 43758.5453);

	float s = length(MODEL_MATRIX[0].xyz);
	mat4 bb = mat4(
		INV_VIEW_MATRIX[0] * s,
		INV_VIEW_MATRIX[1] * s,
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
}

void fragment() {
	vec4 tex = texture(flare_texture, UV);
	float mask = tex.a;

	float pulse = (1.0 - pulse_amount) + pulse_amount * (0.5 + 0.5 * sin(TIME * pulse_speed + v_seed * 12.0));

	vec3 col = mix(flare_tint.rgb, flare_core.rgb, mask);
	col *= COLOR.rgb;

	ALBEDO = col * intensity * pulse;
	ALPHA = clamp(mask * COLOR.a, 0.0, 1.0);
}
