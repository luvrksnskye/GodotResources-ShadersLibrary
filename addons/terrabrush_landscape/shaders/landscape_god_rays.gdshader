// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_god_rays.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

global uniform vec4 sky_sun_color : source_color;
global uniform vec4 sky_horizon_color : source_color;

uniform sampler2D depth_tex : hint_depth_texture, filter_linear, repeat_disable;
uniform float intensity = 0.0;
uniform vec4 tint : source_color = vec4(1.0, 0.85, 0.62, 1.0);
uniform float tint_mix : hint_range(0.0, 1.0) = 0.5;
uniform float core_power : hint_range(0.5, 8.0) = 3.5;
uniform float breakup : hint_range(0.0, 1.0) = 0.8;
uniform float softness : hint_range(0.05, 6.0) = 2.5;
uniform float near_fade : hint_range(0.0, 20.0) = 5.0;

varying vec4 v_custom;
varying vec3 v_world;

float g_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float g_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(g_hash(i), g_hash(i + vec2(1.0, 0.0)), f.x), mix(g_hash(i + vec2(0.0, 1.0)), g_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_custom = INSTANCE_CUSTOM;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {

	float along = UV.y;
	float ndv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float core = pow(ndv, core_power);
	float ends = smoothstep(0.0, 0.35, along) * (1.0 - smoothstep(0.7, 1.0, along));
	float streak = g_noise(vec2(UV.x * 7.0 + v_custom.g * 13.0, along * 2.0 - TIME * 0.05));
	float bands = mix(1.0, smoothstep(0.45, 0.7, streak), breakup);
	float breathe = 0.7 + 0.3 * sin(TIME * 0.35 + v_custom.g * 20.0);
	float depth_raw = texture(depth_tex, SCREEN_UV).r;
	vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
	float scene = -(up.z / up.w);
	float soft = clamp((scene + VERTEX.z) / softness, 0.0, 1.0);
	float near = smoothstep(0.0, max(near_fade, 0.01), -VERTEX.z);
	vec3 col = mix(sky_sun_color.rgb, mix(tint.rgb, sky_horizon_color.rgb, 0.3), tint_mix);
	ALBEDO = col * core * ends * bands * breathe * soft * near * intensity * v_custom.r;
}
