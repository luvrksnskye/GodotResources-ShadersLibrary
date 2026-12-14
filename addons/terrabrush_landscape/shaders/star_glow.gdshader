// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/star_glow.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_linear, repeat_disable;
uniform vec4 warm : source_color = vec4(1.0, 0.86, 0.6, 1.0);
uniform vec4 cool : source_color = vec4(0.7, 0.78, 1.0, 1.0);
uniform float brightness : hint_range(0.0, 4.0) = 0.9;
uniform float falloff : hint_range(0.5, 6.0) = 2.2;
uniform float softness : hint_range(0.01, 4.0) = 0.6;

varying vec4 v_custom;

void vertex() {
	v_custom = INSTANCE_CUSTOM;
}

void fragment() {
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float body = pow(ndv, falloff);
	float depth_raw = texture(depth_tex, SCREEN_UV).r;
	vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
	float scene = -(up.z / up.w);
	float soft = clamp((scene + VERTEX.z) / softness, 0.0, 1.0);
	vec3 col = mix(warm.rgb, cool.rgb, clamp(v_custom.g, 0.0, 1.0));
	ALBEDO = col * body * soft * brightness * clamp(v_custom.r, 0.0, 4.0);
}
