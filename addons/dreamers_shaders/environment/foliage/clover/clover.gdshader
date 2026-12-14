// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Core/clover.gdshader
shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha, diffuse_burley, specular_schlick_ggx;

uniform sampler2D _albedo : source_color, filter_linear_mipmap;

uniform sampler2D _detail : source_color, hint_default_white, filter_linear_mipmap;
uniform bool use_detail = false;
uniform float detail_strength : hint_range(0.0, 2.0) = 1.0;

uniform bool use_texture_alpha = false;
uniform float alpha_cutoff : hint_range(0.0, 1.0) = 0.15;
uniform float alpha_smooth : hint_range(0.0, 0.3) = 0.05;

uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform float uv_rotation_deg : hint_range(-180.0, 180.0) = 0.0;
uniform bool triplanar_fallback = false;
uniform float triplanar_scale = 1.0;

uniform vec3 tint_a : source_color = vec3(0.62, 0.82, 0.42);
uniform vec3 tint_b : source_color = vec3(0.22, 0.50, 0.20);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.75;
uniform float white_preserve : hint_range(0.0, 1.0) = 0.85;

uniform float instance_color_variation : hint_range(0.0, 1.0) = 0.4;

uniform float saturation : hint_range(0.0, 2.0) = 1.05;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.85;
uniform float specular_val : hint_range(0.0, 1.0) = 0.15;

uniform vec3 sss_color : source_color = vec3(0.85, 1.0, 0.55);
uniform float sss_strength : hint_range(0.0, 2.0) = 0.6;

uniform float wind_amount : hint_range(0.0, 0.5) = 0.04;
uniform float wind_speed : hint_range(0.0, 4.0) = 1.2;
uniform float wind_angle_deg : hint_range(0.0, 360.0) = 45.0;
uniform float wind_height_curve : hint_range(0.0, 4.0) = 1.5;

uniform vec3 interactor_pos = vec3(0.0, -9999.0, 0.0);
uniform float interactor_radius : hint_range(0.0, 5.0) = 0.0;
uniform float interactor_squash : hint_range(0.0, 1.0) = 0.5;

varying float v_noise;
varying vec3 v_world_pos;
varying vec3 v_world_normal;

float rand(vec2 n) {
	return fract(sin(dot(n, vec2(12.9898, 4.1414))) * 43758.5453);
}

vec2 rotate_uv(vec2 uv, float deg) {
	float r = radians(deg);
	float s = sin(r);
	float c = cos(r);
	vec2 centered = uv - 0.5;
	return vec2(centered.x * c - centered.y * s, centered.x * s + centered.y * c) + 0.5;
}

void vertex() {
	v_noise = INSTANCE_CUSTOM.x;
	if (v_noise <= 0.0001) {
		v_noise = rand(NODE_POSITION_WORLD.xz + vec2(VERTEX.x, VERTEX.z));
	}

	float weight = pow(clamp(VERTEX.y, 0.0, 1.0), wind_height_curve);
	vec2 wind_dir = vec2(cos(radians(wind_angle_deg)), sin(radians(wind_angle_deg)));
	float t = TIME * wind_speed + v_noise * TAU;
	float sway = (sin(t) * 0.7 + sin(t * 2.3) * 0.3) * wind_amount * weight;
	VERTEX.x += wind_dir.x * sway;
	VERTEX.z += wind_dir.y * sway;

	if (interactor_radius > 0.0001) {
		vec3 world_v = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec3 to_int = world_v - interactor_pos;
		to_int.y = 0.0;
		float dist = length(to_int);
		if (dist < interactor_radius) {
			float falloff = smoothstep(0.0, 1.0, 1.0 - dist / interactor_radius);
			VERTEX.y *= mix(1.0, 1.0 - interactor_squash, falloff);
			vec3 push = normalize(to_int + vec3(0.001, 0.0, 0.0)) * falloff * 0.15;
			VERTEX.x += push.x;
			VERTEX.z += push.z;
		}
	}

	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

vec4 sample_triplanar(sampler2D tex, vec3 wpos, vec3 wnorm, float scale) {
	vec3 blend = abs(normalize(wnorm));
	blend = max(blend - 0.2, vec3(0.0));
	blend /= (blend.x + blend.y + blend.z + 0.0001);
	vec4 xz = texture(tex, wpos.xz * scale);
	vec4 xy = texture(tex, wpos.xy * scale);
	vec4 yz = texture(tex, wpos.yz * scale);
	return xz * blend.y + xy * blend.z + yz * blend.x;
}

float white_amount(vec3 c) {
	float min_c = min(c.r, min(c.g, c.b));
	float max_c = max(c.r, max(c.g, c.b));
	float white = min_c;
	float sat_inv = 1.0 - (max_c - min_c);
	return clamp(white * sat_inv * 1.5, 0.0, 1.0);
}

void fragment() {
	vec4 tex;
	if (triplanar_fallback) {
		tex = sample_triplanar(_albedo, v_world_pos, v_world_normal, triplanar_scale);
	} else {
		vec2 uv = rotate_uv(UV * uv_scale + uv_offset, uv_rotation_deg);
		tex = texture(_albedo, uv);
	}

	float alpha;
	if (use_texture_alpha) {
		alpha = tex.a;
	} else {
		float luma_a = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
		alpha = smoothstep(alpha_cutoff - alpha_smooth, alpha_cutoff + alpha_smooth, luma_a);
	}
	if (alpha < 0.01) {
		discard;
	}

	float wa = white_amount(tex.rgb);

	float curve = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float v_shift = (v_noise - 0.5) * instance_color_variation;
	curve = clamp(curve + v_shift, 0.0, 1.0);

	vec3 tinted = mix(tint_b, tint_a, curve);
	vec3 col = mix(tex.rgb, tinted, tint_strength);
	col = mix(col, tex.rgb, wa * white_preserve);

	if (use_detail) {
		vec4 d = texture(_detail, UV2);
		col = mix(col, col * d.rgb * 2.0, d.a * detail_strength);
	}

	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(luma), col, saturation) * brightness;

	vec3 view_dir = normalize(VIEW);
	float back_light = max(dot(-NORMAL, view_dir), 0.0);
	back_light = pow(back_light, 2.0);
	vec3 sss = sss_color * back_light * sss_strength;

	NORMAL *= FRONT_FACING ? 1.0 : -1.0;

	ALBEDO = col;
	ALPHA = alpha;
	EMISSION = sss * 0.5;
	ROUGHNESS = roughness_val;
	SPECULAR = specular_val;
}
