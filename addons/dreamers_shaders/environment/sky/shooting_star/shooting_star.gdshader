// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Sky/Shaders/shooting_star.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

uniform sampler2D star_texture : source_color, filter_linear, repeat_disable;
uniform vec4 star_color : source_color = vec4(1.0, 0.95, 1.0, 1.0);
uniform float trail_stretch : hint_range(1.0, 16.0) = 6.0;
uniform float brightness : hint_range(0.0, 8.0) = 3.0;

void vertex() {
	VERTEX.y *= trail_stretch;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0],
		MODEL_MATRIX[1],
		vec4(normalize(cross(MODEL_MATRIX[1].xyz, INV_VIEW_MATRIX[0].xyz)), 0.0),
		MODEL_MATRIX[3]);
}

void fragment() {
	vec4 tex = texture(star_texture, UV);

	float life_alpha = COLOR.a;
	float fade = smoothstep(0.0, 0.15, life_alpha) *
		smoothstep(1.0, 0.85, life_alpha);

	float intensity = tex.a * fade * brightness * sky_night_strength;

	ALBEDO = star_color.rgb * tex.rgb;
	ALPHA = intensity;
	EMISSION = star_color.rgb * intensity * 0.8;
}
