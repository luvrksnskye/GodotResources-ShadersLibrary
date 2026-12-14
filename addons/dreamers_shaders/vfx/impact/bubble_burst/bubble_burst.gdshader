// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_bubble_burst.gdshader
// Based on "Fresnel Bubble smoke (explosion)" by TTien63 (CC0), https://godotshaders.com/shader/bubble-smoke-explosion/
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.45;

#include "res://addons/dreamers_shaders/core/includes/sdf_noise/sdf_noise.gdshaderinc"

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform vec4 inner_color : source_color = vec4(0.55, 0.45, 1.0, 0.12);
uniform vec4 contact_color : source_color = vec4(1.0, 0.75, 0.95, 1.0);
uniform vec3 rim_color : source_color = vec3(1.0, 0.45, 0.8);
uniform float rim_intensity : hint_range(0.0, 4.0) = 1.6;
uniform float rim_width : hint_range(1.0, 10.0) = 3.0;
uniform float fresnel_sharpness = 1.0;
uniform float contact_threshold = 0.2;

uniform float distortion_strength : hint_range(0.0, 2.0) = 0.6;
uniform float edge_distortion_power : hint_range(1.0, 5.0) = 2.5;
uniform float chromatic_aberration : hint_range(0.0, 0.1) = 0.03;
uniform float core_radius : hint_range(0.0, 1.0) = 0.3;
uniform float core_darkness : hint_range(0.0, 1.0) = 0.5;
uniform float blur_amount : hint_range(0.0, 10.0) = 3.0;
uniform int blur_samples : hint_range(4, 16) = 8;

uniform int noise_detail : hint_range(1, 8) = 4;
uniform float noise_inflate : hint_range(0.0, 1.0) = 0.1;
uniform float noise_speed : hint_range(0.0, 1.0) = 0.15;
uniform float noise_scale_min = 2.0;
uniform float noise_scale_max = 4.0;
uniform float noise_rough_min = 0.5;
uniform float noise_rough_max = 0.3;

instance uniform float progress : hint_range(0.0, 1.0) = 0.0;

varying vec3 object_position;

void vertex() {
	object_position = VERTEX;
}

void fragment() {
	float intensity = 1.0 - smoothstep(0.45, 1.0, progress);
	float smoke = smoothstep(0.1, 0.9, progress);
	float view_dot = abs(dot(normalize(VIEW), NORMAL));
	float edge = 1.0 - view_dot;
	float edge_pow = pow(edge, edge_distortion_power);

	float distortion = distortion_strength * edge_pow * intensity;
	float angle = edge * 0.5;
	vec2 dv = mat2(vec2(cos(angle), -sin(angle)), vec2(sin(angle), cos(angle))) * (NORMAL.xy * distortion);
	vec2 base_uv = SCREEN_UV + dv;
	vec3 seen = vec3(0.0);
	float blur = blur_amount * 0.001 * intensity;
	float chroma = chromatic_aberration * edge_pow * intensity;
	for (int i = 0; i < blur_samples; i++) {
		float a = float(i) * TAU / float(blur_samples);
		vec2 o = vec2(cos(a), sin(a)) * blur;
		seen.r += texture(screen_tex, base_uv + o + vec2(chroma, 0.0)).r;
		seen.g += texture(screen_tex, base_uv + o).g;
		seen.b += texture(screen_tex, base_uv + o - vec2(chroma, 0.0)).b;
	}
	seen /= float(blur_samples);
	seen *= mix(1.0 - core_darkness * intensity, 1.0, smoothstep(core_radius, 1.0, edge));
	seen += rim_color * pow(edge, rim_width) * rim_intensity * intensity;

	float depth = texture(depth_tex, SCREEN_UV).r;
	vec4 scene = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	scene.xyz /= scene.w;
	bool contact = (VERTEX.z - scene.z) <= contact_threshold;
	vec4 base = contact ? contact_color : inner_color;
	base.a *= intensity;

	float fres = pow(1.0 - view_dot, fresnel_sharpness) * intensity;

	float smoothness = mix(0.6, 0.01, smoke);
	float sharp = mix(50.0, 1.0, smoke);
	vec3 np = sdn_y_rot(object_position.y * 10.0) * object_position;
	np = np * mix(noise_scale_min, noise_scale_max, smoke) + vec3(0.0, -TIME * noise_speed, 0.0);
	float nd = sdn_fbm(np, noise_detail, mix(noise_rough_min, noise_rough_max, smoke), noise_inflate, smoothness, length(object_position) - 0.5);
	float dissolve = pow(1.0 - clamp(-nd * sharp, 0.0, 1.0), 2.0);

	float blend = edge * (contact ? 0.21 : 0.7);
	ALBEDO = SKY_LIT(mix(base.rgb, seen, blend), sky_react);
	ALPHA = clamp((base.a + fres) * dissolve * intensity, 0.0, 1.0);
}
