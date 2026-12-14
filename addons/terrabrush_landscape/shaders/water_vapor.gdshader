// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/water_vapor.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

global uniform vec4 sky_horizon_color : source_color;
global uniform vec4 sky_sun_color : source_color;
global uniform float sky_night_strength;

uniform sampler2D depth_tex : hint_depth_texture, filter_linear, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0, 0.98, 1.0, 1.0);
uniform vec4 night_tint : source_color = vec4(0.62, 0.72, 1.0, 1.0);
uniform float opacity : hint_range(0.0, 1.0) = 0.6;
uniform float softness : hint_range(0.05, 4.0) = 1.2;

varying vec4 v_custom;
varying vec3 v_local;

float v_hash(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float v_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(v_hash(i), v_hash(i + vec3(1, 0, 0)), f.x), mix(v_hash(i + vec3(0, 1, 0)), v_hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(v_hash(i + vec3(0, 0, 1)), v_hash(i + vec3(1, 0, 1)), f.x), mix(v_hash(i + vec3(0, 1, 1)), v_hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	v_custom = INSTANCE_CUSTOM;
	v_local = VERTEX;
}

void fragment() {
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float body = pow(ndv, 1.8);
	float wisp = v_noise(v_local * 3.0 + vec3(0.0, -TIME * 0.4, v_custom.g * 9.0));
	float cut = smoothstep(0.3, 0.75, wisp * body + body * 0.35);
	float depth_raw = texture(depth_tex, SCREEN_UV).r;
	vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
	float scene = -(up.z / up.w);
	float soft = clamp((scene + VERTEX.z) / softness, 0.0, 1.0);
	vec3 col = mix(sky_horizon_color.rgb * tint.rgb * 1.1 + sky_sun_color.rgb * 0.12, night_tint.rgb * 0.95 + vec3(0.12), clamp(sky_night_strength, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = cut * soft * opacity * clamp(v_custom.r, 0.0, 1.0);
}
