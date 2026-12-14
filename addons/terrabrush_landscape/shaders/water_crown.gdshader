// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/water_crown.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_opaque;

global uniform vec4 sky_horizon_color : source_color;
global uniform vec4 sky_top_color : source_color;
global uniform vec4 sky_phase_weights;
global uniform vec4 sky_sun_color : source_color;
global uniform float landscape_star_shower;

uniform vec4 light_tone : source_color = vec4(0.86, 0.97, 1.0, 1.0);
uniform vec4 mid_tone : source_color = vec4(0.62, 0.84, 0.95, 1.0);
uniform vec4 deep_tone : source_color = vec4(0.38, 0.6, 0.82, 1.0);
uniform float sky_tint : hint_range(0.0, 1.0) = 0.45;
uniform float spike_amount : hint_range(0.0, 2.0) = 0.9;
uniform float wobble : hint_range(0.0, 1.0) = 0.25;

varying vec4 v_custom;
varying float v_height;
varying vec3 v_local;

vec2 c_hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float c_voronoi(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			d = min(d, length(g + c_hash2(i + g) - f));
		}
	}
	return d;
}

float c_noise1(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(fract(sin(i * 12.9898) * 43758.5453), fract(sin((i + 1.0) * 12.9898) * 43758.5453), f);
}

void vertex() {
	v_custom = INSTANCE_CUSTOM;
	float life = v_custom.r;
	float h = clamp(VERTEX.y + 0.5, 0.0, 1.0);
	v_height = h;
	float ang = atan(VERTEX.z, VERTEX.x) / 6.2831 + 0.5;
	bool column = v_custom.a > 0.5;

	float rise = column ? smoothstep(0.0, 0.35, life) * (1.0 - smoothstep(0.45, 1.0, life) * 0.6) : smoothstep(0.0, 0.25, life) * (1.0 - smoothstep(0.5, 1.0, life) * 0.7);
	float spikes = pow(c_noise1(ang * 14.0 + v_custom.g * 20.0), 3.0) * spike_amount * h * h;
	float open = column ? 1.0 - h * 0.55 : 1.0 + h * (0.6 + life * 0.8);
	float wob = (c_noise1(ang * 6.0 + TIME * 2.0 + v_custom.g * 9.0) - 0.5) * wobble;
	VERTEX.xz *= open + wob * h;
	VERTEX.y = (h * (1.0 + spikes) * rise) - 0.02;
	v_local = VERTEX;
}

void fragment() {
	float life = v_custom.r;
	float ang = atan(v_local.z, v_local.x) / 6.2831 + 0.5;

	float cells = c_voronoi(vec2(ang * 9.0 + v_custom.g * 5.0, v_height * 3.0 - life * 2.0));
	float cut = mix(1.15, -0.1, smoothstep(0.15, 1.0, life)) - v_height * 0.6;
	if (cells > cut + 0.35) {
		discard;
	}
	float ndv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float tone = floor((1.0 - ndv) * 3.0 + 0.5) / 3.0;
	vec3 sky = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.4);
	vec3 base = mix(mix(deep_tone.rgb, mid_tone.rgb, step(0.3, tone)), light_tone.rgb, step(0.6, tone));
	base = mix(base, base * (sky * 0.8 + 0.3), sky_tint);

	float edge = step(cut + 0.2, cells);
	vec3 col = mix(base, light_tone.rgb + 0.1, edge);

	float twilight = clamp(sky_phase_weights.x + sky_phase_weights.z, 0.0, 1.0);
	float night = smoothstep(0.4, 1.0, sky_phase_weights.w);
	col = mix(col, col * 0.55 + sky_sun_color.rgb * 0.55, twilight * 0.5);
	col *= 1.0 - night * 0.35;
	vec3 night_light = mix(vec3(0.55, 0.95, 1.0), vec3(0.9, 0.7, 1.0), v_custom.g);
	col += night_light * night * (edge * 1.4 + tone * 0.35);
	float twinkle = step(0.93, fract(sin(dot(floor(vec2(ang * 40.0, v_height * 12.0)), vec2(12.9898, 78.233))) * 43758.5453));
	col += vec3(1.0, 0.94, 0.8) * twinkle * clamp(landscape_star_shower + night * 0.5, 0.0, 1.0) * 1.5;
	ALBEDO = col;
}
