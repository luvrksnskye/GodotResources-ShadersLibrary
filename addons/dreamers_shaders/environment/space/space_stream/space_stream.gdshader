// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Space/Shaders/space_stream.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, world_vertex_coords;

uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

uniform vec3 glow_tint = vec3(0.0685, 0.0497, 0.4793);
uniform vec3 glow_high = vec3(0.1981, 0.1441, 0.7454);
uniform vec3 ribbon_tint = vec3(0.3968, 0.3325, 1.0);
uniform vec3 heart_tint = vec3(0.7758, 0.7305, 1.0);
uniform float glow_amount = 0.2;
uniform float ribbon_amount = 0.75;
uniform float heart_amount = 1.3;
uniform float curtain_scale = 70.0;
uniform float curtain_drift = -0.05;
uniform float flow_speed = 0.066;
uniform float night_boost = 0.0;
uniform float open_sky_distance = 60000.0;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

varying float v_s;
varying float v_x;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), u.x), mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float a = 0.5;
	float s = 0.0;
	for (int i = 0; i < 4; i++) {
		s += a * vnoise(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return s / 0.9375;
}

void vertex() {
	vec3 to_cam = normalize(CAMERA_POSITION_WORLD - VERTEX);
	vec3 side = normalize(cross(normalize(NORMAL), to_cam));
	VERTEX += side * UV.y * UV2.x;
	v_s = UV.x;
	v_x = UV.y;
}

void fragment() {
	float rel = abs(v_x);
	float flow = fbm(vec2(v_s * 34.0 - TIME * flow_speed, v_x * 2.4));
	float streak = fbm(vec2(v_s * curtain_scale + TIME * curtain_drift, v_x * 1.4));
	float ends = smoothstep(0.06, 0.2, v_s) * smoothstep(1.0, 0.8, v_s);
	float glow = exp(-pow(rel / 0.75, 2.0)) * (0.35 + 0.9 * flow) * ends;
	float wob = sin(v_s * 7.0 + 1.0) * 0.14;
	float ribbon = exp(-pow((v_x - wob) / 0.26, 2.0)) * ends * (0.35 + 0.9 * smoothstep(0.35, 0.8, streak));
	float heart = exp(-pow((v_x - wob) / 0.08, 2.0)) * ends * smoothstep(0.45, 0.85, streak);
	vec3 col = glow_tint * glow * glow_amount + glow_high * glow * smoothstep(0.5, 0.9, flow) * 0.1;
	col += ribbon_tint * ribbon * ribbon_amount + heart_tint * heart * heart_amount;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float open = step(open_sky_distance, -behind.z / behind.w);
	ALBEDO = col * (1.0 + night_boost * sky_night_strength) * open;
}
