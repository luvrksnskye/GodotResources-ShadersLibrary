// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Characters/Shared/Shaders/npr_general_face.gdshader
shader_type spatial;
render_mode cull_back, unshaded, depth_prepass_alpha;

uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);

uniform sampler2D albedo_tex : source_color, hint_default_white;
uniform vec4 base_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform sampler2D face_sdf : hint_default_white;
uniform vec4 face_shadow_color : source_color = vec4(0.546, 0.597, 0.768, 1.0);
uniform float sdf_softness : hint_range(0.0, 0.2) = 0.02;
uniform bool flip_forward = false;
uniform bool flip_right = false;
uniform bool sun_dir_points_to_light = false;
uniform sampler2D opacity_tex : hint_default_white;
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.5;

varying vec3 v_fwd;
varying vec3 v_right;

void vertex() {
	v_right = normalize(MODEL_MATRIX[0].xyz) * (flip_right ? -1.0 : 1.0);
	v_fwd = normalize(-MODEL_MATRIX[2].xyz) * (flip_forward ? -1.0 : 1.0);
}

void fragment() {
	vec3 L = normalize(sky_sun_dir);
	if (!sun_dir_points_to_light) {
		L = -L;
	}
	float right_dot = dot(normalize(v_right), L);
	float fwd_dot = dot(normalize(v_fwd), L);
	float sdf = texture(face_sdf, UV).r;
	float sdf_m = texture(face_sdf, vec2(1.0 - UV.x, UV.y)).r;
	float s = (right_dot > 0.0) ? sdf : sdf_m;
	float thr = 1.0 - (fwd_dot * 0.5 + 0.5);
	float lit = smoothstep(thr - sdf_softness, thr + sdf_softness, s);
	vec3 alb = (texture(albedo_tex, UV) * base_color).rgb;
	ALBEDO = mix(alb * face_shadow_color.rgb, alb, lit);
	ALPHA = texture(opacity_tex, UV).r;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;
}
