// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_splash.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

const int MAX_SPLASHES = 12;
const int DROPS = 24;

global uniform vec4 sky_horizon_color : source_color;
global uniform vec4 sky_top_color : source_color;
global uniform float sky_night_strength;

uniform int splash_count = 0;
uniform vec4 splash_a[MAX_SPLASHES];
uniform vec4 splash_b[MAX_SPLASHES];
uniform float gravity = 9.0;
uniform float life = 0.7;
uniform float drop_size = 0.05;
uniform vec4 tint : source_color = vec4(0.92, 0.97, 1.0, 1.0);
uniform float opacity : hint_range(0.0, 1.0) = 0.8;

varying float v_alpha;
varying vec2 v_quad;

float s_hash(float n) {
	return fract(sin(n) * 43758.5453);
}

void vertex() {
	int e = INSTANCE_ID / DROPS;
	float d = float(INSTANCE_ID % DROPS);
	v_alpha = 0.0;
	v_quad = UV * 2.0 - 1.0;
	vec3 world = vec3(0.0, -10000.0, 0.0);
	if (e < splash_count) {
		vec4 a = splash_a[e];
		vec4 b = splash_b[e];
		float age = b.x;
		float strength = a.w;
		float seed = d * 7.13 + b.y * 13.7;
		float ang = s_hash(seed) * 6.2831;
		float out_speed = mix(0.6, 2.4, s_hash(seed + 1.0)) * (0.5 + strength);
		float up_speed = mix(1.2, 3.6, s_hash(seed + 2.0)) * (0.5 + strength);
		vec3 v0 = vec3(cos(ang) * out_speed + b.z * 0.4, up_speed, sin(ang) * out_speed + b.w * 0.4);
		float t = age - s_hash(seed + 3.0) * 0.08;
		float lt = life * (0.6 + strength * 0.5);
		if (t > 0.0 && t < lt && d < float(DROPS) * clamp(0.35 + strength, 0.0, 1.0)) {
			vec3 p = a.xyz + v0 * t + vec3(0.0, -0.5 * gravity * t * t, 0.0);
			if (p.y > a.y - 0.05) {
				vec3 vel = v0 + vec3(0.0, -gravity * t, 0.0);

				vec3 view_dir = normalize(p - CAMERA_POSITION_WORLD);
				vec3 along = vel - dot(vel, view_dir) * view_dir;
				along = length(along) > 0.001 ? normalize(along) : INV_VIEW_MATRIX[1].xyz;
				vec3 side = normalize(cross(along, view_dir));
				float sz = drop_size * mix(0.6, 1.4, s_hash(seed + 4.0)) * (0.7 + strength * 0.5);
				world = p + side * v_quad.x * sz + along * v_quad.y * sz * (1.0 + length(vel) * 0.25);
				v_alpha = 1.0 - smoothstep(lt * 0.6, lt, t);
			}
		}
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {

	float r = length(v_quad);
	float w = max(fwidth(r), 0.001);
	float drop = (1.0 - smoothstep(0.85 - w, 0.85 + w, r)) * (smoothstep(0.42 - w, 0.42 + w, r) * 0.85 + 0.15);
	vec3 sky = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.4) * (1.0 - sky_night_strength * 0.6);
	ALBEDO = mix(sky, tint.rgb, 0.55) + vec3(0.15) * (1.0 - r);
	ALPHA = drop * v_alpha * opacity;
}
