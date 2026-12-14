// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_screen_grade.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, fog_disabled, shadows_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float grey : hint_range(0.0, 1.0) = 0.0;
uniform float wash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 grey_tint : source_color = vec4(0.74, 0.78, 0.92, 1.0);
uniform vec4 wash_color : source_color = vec4(1.0, 0.56, 0.72, 1.0);
uniform float keep_depth = 6.0;
uniform float keep_soft = 2.5;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	float depth = texture(depth_tex, SCREEN_UV).r;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	float dist = -view.z / view.w;
	float far = smoothstep(keep_depth, keep_depth + keep_soft, dist);
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	vec3 g = mix(vec3(lum), vec3(lum) * grey_tint.rgb * 1.12, 0.6) * 0.9;
	vec3 graded = mix(col, g, grey * far);
	graded = mix(graded, graded * wash_color.rgb * 1.25 + wash_color.rgb * 0.06, wash * far);
	ALBEDO = graded;
	ALPHA = 1.0;
}
