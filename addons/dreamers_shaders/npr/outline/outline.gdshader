// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Characters/Shared/Shaders/npr_outline.gdshader
shader_type spatial;
render_mode cull_front, unshaded, depth_prepass_alpha;

uniform vec4 outline_color : source_color = vec4(0.12, 0.09, 0.11, 1.0);
uniform float outline_width : hint_range(0.0, 0.05) = 0.0035;
uniform bool screen_constant = true;
uniform sampler2D opacity_tex : hint_default_white;
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.5;

void vertex() {
	float w = outline_width;
	if (screen_constant) {
		w *= length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	}
	VERTEX += normalize(NORMAL) * w;
}

void fragment() {
	ALBEDO = outline_color.rgb;
	ALPHA = texture(opacity_tex, UV).r;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;
}
