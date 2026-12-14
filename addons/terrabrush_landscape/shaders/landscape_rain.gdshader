// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_rain.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://addons/terrabrush_landscape/shaders/landscape_sampling.gdshaderinc"

global uniform float landscape_rain;
global uniform vec4 sky_horizon_color : source_color;
global uniform vec4 sky_top_color : source_color;
global uniform vec4 sky_sun_color : source_color;
global uniform vec3 sky_sun_dir;
global uniform vec3 sky_moon_dir;
global uniform float sky_night_strength;

uniform float radius = 16.0;
uniform float height = 14.0;
uniform float fall_speed = 10.0;
uniform vec2 wind = vec2(1.2, 0.4);
uniform float gusts : hint_range(0.0, 1.0) = 0.3;
uniform float length_scale = 0.55;
uniform float width = 0.009;
uniform float opacity : hint_range(0.0, 1.0) = 0.3;
uniform float head_glow : hint_range(0.0, 4.0) = 1.4;
uniform float backlight : hint_range(0.0, 6.0) = 2.2;
uniform float star_drops : hint_range(0.0, 0.2) = 0.035;
uniform float star_glow : hint_range(0.0, 8.0) = 3.5;
uniform float near_fade = 3.5;
uniform float intensity_override : hint_range(0.0, 1.0) = 0.0;

varying float v_alpha;
varying vec2 v_quad;
varying float v_star;
varying float v_back;

float r_hash(float n) {
	return fract(sin(n) * 43758.5453);
}

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 seed = vec3(r_hash(id * 1.31), r_hash(id * 4.77 + 1.0), r_hash(id * 8.21 + 5.0));
	float seed_w = r_hash(id * 2.93 + 3.0);
	float rain = max(landscape_rain, intensity_override);
	vec3 cam = CAMERA_POSITION_WORLD;
	float span = radius * 2.0;
	vec2 xz = cam.xz + mod(seed.xy * span - cam.xz + radius, span) - radius;
	float fall = mod(seed.z * height - TIME * fall_speed * (0.85 + seed.x * 0.3), height);
	float top = cam.y + height * 0.6;
	vec3 p = vec3(xz.x, top - (height - fall), xz.y);
	float gust = 1.0 + gusts * sin(TIME * 0.6 + dot(xz, vec2(0.04, 0.03))) * sin(TIME * 0.23 + 1.7);
	vec2 w = wind * gust;
	p.xz += w * (height - fall) / fall_speed;
	float ground = landscape_inside(p) ? landscape_height(p) : -1e6;
	v_alpha = (p.y > ground && seed.y < rain) ? 1.0 : 0.0;
	v_alpha *= 1.0 - smoothstep(radius * 0.6, radius, distance(p.xz, cam.xz));
	v_alpha *= smoothstep(near_fade * 0.4, near_fade, distance(p, cam));
	v_quad = UV * 2.0 - 1.0;
	float twilight = clamp(sky_night_strength * 1.4, 0.0, 1.0);
	v_star = step(seed_w, star_drops * twilight);
	vec3 dir = normalize(vec3(w.x, -fall_speed, w.y));
	vec3 view_dir = normalize(p - cam);
	float sun_up = smoothstep(-0.05, 0.1, sky_sun_dir.y);
	vec3 light_dir = normalize(mix(sky_moon_dir, sky_sun_dir, sun_up) + vec3(0.0, 1e-4, 0.0));
	v_back = pow(clamp(dot(view_dir, light_dir), 0.0, 1.0), 6.0);
	float len = length_scale * mix(0.7, 1.3, seed_w) * mix(1.0, 1.6, v_star);
	float wid = width * mix(0.8, 1.25, seed.x) * mix(1.0, 2.2, v_star);
	vec3 side = normalize(cross(dir, view_dir));
	vec3 world = p + side * v_quad.x * wid + dir * v_quad.y * len * (v_alpha > 0.0 ? 1.0 : 0.0);
	if (v_alpha <= 0.0) {
		world = vec3(0.0, -10000.0, 0.0);
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	float edge = 1.0 - smoothstep(0.3, 1.0, abs(v_quad.x));
	float tip = 1.0 - smoothstep(0.4, 1.0, abs(v_quad.y));
	float head = smoothstep(0.2, 0.9, v_quad.y) * (1.0 - smoothstep(0.9, 1.0, v_quad.y));
	vec3 sky = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.3);
	vec3 col = sky * (1.0 - sky_night_strength * 0.5) + vec3(0.12);
	col += mix(sky_top_color.rgb, vec3(1.0), 0.6) * head * head_glow * 0.35;
	col += sky_sun_color.rgb * v_back * backlight * (0.4 + 0.6 * head);
	vec3 star = mix(sky_top_color.rgb, vec3(0.85, 0.8, 1.0), 0.55) * star_glow;
	col = mix(col, star * (0.35 + 0.65 * head), v_star);
	ALBEDO = col;
	float a = edge * tip * v_alpha * opacity * (1.0 + v_back * 0.8 + head * 0.5);
	ALPHA = clamp(mix(a, edge * mix(tip, 1.0, head) * v_alpha * 0.85, v_star), 0.0, 1.0);
}
