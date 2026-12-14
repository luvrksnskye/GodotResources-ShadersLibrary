// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_water.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, unshaded, shadows_disabled;

#include "res://addons/terrabrush_landscape/shaders/landscape_cloud_shadow.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_sky_light.gdshaderinc"

global uniform vec4 sky_top_color : source_color;
global uniform vec4 sky_horizon_color : source_color;
global uniform vec4 sky_sun_color : source_color;
global uniform float sky_night_strength;
global uniform sampler2D landscape_interaction : filter_linear, repeat_disable;
global uniform vec4 landscape_interaction_rect;
global uniform sampler2D landscape_ripples : filter_linear, repeat_disable;
global uniform vec4 landscape_ripples_rect;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;

group_uniforms Color;
uniform vec4 shallow_color : source_color = vec4(0.55, 0.86, 0.84, 1.0);
uniform vec4 deep_color : source_color = vec4(0.08, 0.28, 0.42, 1.0);
uniform float absorption : hint_range(0.0, 4.0) = 0.55;
uniform float clarity : hint_range(0.0, 1.0) = 0.7;
uniform float depth_bands : hint_range(0.0, 8.0) = 3.0;
uniform float band_softness : hint_range(0.01, 1.0) = 0.6;

group_uniforms Surface;
uniform float wave_scale = 0.18;
uniform float wave_speed = 0.35;
uniform float wave_strength : hint_range(0.0, 2.0) = 0.45;
uniform float wave_height : hint_range(0.0, 1.0) = 0.04;
uniform float refraction : hint_range(0.0, 0.2) = 0.035;
uniform vec2 lake_drift = vec2(0.6, 0.25);
uniform float flow_speed = 1.2;

group_uniforms Reflection;
uniform float fresnel_power : hint_range(0.5, 10.0) = 4.0;
uniform float reflection_strength : hint_range(0.0, 1.0) = 0.55;
uniform float glint_size : hint_range(8.0, 2048.0) = 420.0;
uniform float glint_strength : hint_range(0.0, 4.0) = 1.4;

group_uniforms Foam;
uniform vec4 foam_color : source_color = vec4(0.97, 0.99, 1.0, 1.0);
uniform float foam_distance : hint_range(0.0, 4.0) = 0.9;
uniform float foam_bands : hint_range(0.0, 8.0) = 2.0;
uniform float foam_noise_scale = 0.9;
uniform float foam_speed = 0.6;
uniform float edge_softness : hint_range(0.01, 2.0) = 0.12;

group_uniforms Interaction;
uniform float ripple_strength : hint_range(0.0, 20.0) = 7.0;
uniform float ripple_foam : hint_range(0.0, 1.0) = 0.6;
uniform float wake_foam : hint_range(0.0, 1.0) = 0.8;

varying vec3 v_world;
varying vec2 v_flow;

float w_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float w_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(w_hash(i), w_hash(i + vec2(1.0, 0.0)), u.x), mix(w_hash(i + vec2(0.0, 1.0)), w_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float w_height(vec2 p, vec2 drift) {
	float t = TIME * wave_speed;
	return w_noise(p * wave_scale + drift * t) * 0.6 + w_noise(p * wave_scale * 2.3 - drift.yx * t * 1.3 + 4.1) * 0.3 + w_noise(p * wave_scale * 5.7 + drift * t * 2.1 + 9.7) * 0.1;
}

vec2 w_grad(vec2 p, vec2 drift) {
	float e = 0.15;
	float c = w_height(p, drift);
	return vec2(w_height(p + vec2(e, 0.0), drift) - c, w_height(p + vec2(0.0, e), drift) - c) / e;
}

vec2 surface_slope(vec2 p) {
	if (length(v_flow) < 0.01) {
		return w_grad(p, lake_drift);
	}

	float speed = TIME * 0.35;
	float a = fract(speed);
	float b = fract(speed + 0.5);
	float wa = 1.0 - abs(1.0 - 2.0 * a);
	vec2 fa = w_grad(p - v_flow * a * flow_speed * 2.0, vec2(0.15));
	vec2 fb = w_grad(p - v_flow * b * flow_speed * 2.0 + 3.3, vec2(0.15));
	return mix(fb, fa, wa) * 1.25;
}

float ripple_at(vec2 p) {
	vec2 uv = (p - landscape_ripples_rect.xy) / landscape_ripples_rect.z;
	if (landscape_ripples_rect.w < 0.5 || uv.x <= 0.0 || uv.y <= 0.0 || uv.x >= 1.0 || uv.y >= 1.0) {
		return 0.0;
	}
	return texture(landscape_ripples, uv).r;
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_flow = COLOR.a > 0.5 ? COLOR.rg * 2.0 - 1.0 : vec2(0.0);
	VERTEX.y += (w_noise(v_world.xz * 0.12 + TIME * 0.3) - 0.5) * wave_height;
}

void fragment() {
	vec2 p = v_world.xz;
	vec2 slope = surface_slope(p) * wave_strength;
	float rp = ripple_at(p);
	float rpe = 0.25;
	vec2 rslope = vec2(ripple_at(p + vec2(rpe, 0.0)) - rp, ripple_at(p + vec2(0.0, rpe)) - rp) / rpe;
	slope += rslope * ripple_strength;
	vec3 n = normalize(vec3(-slope.x, 1.0, -slope.y));
	vec3 view = normalize(CAMERA_POSITION_WORLD - v_world);

	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	vec4 vpos = INV_PROJECTION_MATRIX * ndc;
	vpos.xyz /= vpos.w;
	vec3 scene_world = (INV_VIEW_MATRIX * vec4(vpos.xyz, 1.0)).xyz;
	float depth = max(v_world.y - scene_world.y, 0.0);

	vec2 ruv = SCREEN_UV + n.xz * refraction * clamp(depth, 0.0, 1.0);
	float raw_r = texture(depth_tex, ruv).r;
	vec4 vr = INV_PROJECTION_MATRIX * vec4(ruv * 2.0 - 1.0, raw_r, 1.0);
	vr.xyz /= vr.w;
	if ((INV_VIEW_MATRIX * vec4(vr.xyz, 1.0)).y > v_world.y) {
		ruv = SCREEN_UV;
	}
	vec3 under = texture(screen_tex, ruv).rgb;

	float absorb = exp(-depth * absorption);
	if (depth_bands > 0.0) {
		float stepped = floor(absorb * depth_bands) / depth_bands;
		absorb = mix(stepped, absorb, band_softness);
	}
	vec3 body = mix(deep_color.rgb, shallow_color.rgb, absorb);
	vec3 col = mix(body, under * mix(vec3(1.0), shallow_color.rgb, 0.5), absorb * clarity);

	float fres = pow(1.0 - clamp(dot(n, view), 0.0, 1.0), fresnel_power);
	vec3 r = reflect(-view, n);
	vec3 sky = mix(sky_horizon_color.rgb, sky_top_color.rgb, clamp(r.y * 1.6, 0.0, 1.0));
	col = mix(col, sky, fres * reflection_strength);

	vec3 sun = normalize(sky_sun_dir + vec3(0.0, 0.0001, 0.0));
	float g = pow(clamp(dot(n, normalize(sun + view)), 0.0, 1.0), glint_size);
	col += sky_sun_color.rgb * smoothstep(0.35, 0.4, g) * glint_strength * (1.0 - sky_night_strength) * step(0.0, sun.y);

	float shore = 1.0 - clamp(depth / max(foam_distance, 0.001), 0.0, 1.0);
	float fn = w_noise(p * foam_noise_scale + v_flow * TIME * foam_speed + TIME * foam_speed * 0.2);
	float band = sin(shore * foam_bands * 6.2831 - TIME * 1.6) * 0.5 + 0.5;
	float foam = smoothstep(0.55, 0.6, shore * 0.9 + band * 0.25 * shore - fn * 0.45);
	foam = max(foam, smoothstep(0.012, 0.03, rp) * ripple_foam * fn);
	if (landscape_interaction_rect.w > 0.5) {
		vec2 iuv = (p - landscape_interaction_rect.xy) / landscape_interaction_rect.z;
		if (iuv.x > 0.0 && iuv.y > 0.0 && iuv.x < 1.0 && iuv.y < 1.0) {
			float wake = texture(landscape_interaction, iuv).a;
			foam = max(foam, smoothstep(0.25, 0.55, wake * (fn + 0.6)) * wake_foam);
		}
	}
	col = mix(col, foam_color.rgb, foam);
	col = mix(col, col * 0.45, sky_night_strength * 0.6);
	col = apply_cloud_shadow(col, v_world);
	ALBEDO = sky_lit(col, 0.6);
	ALPHA = clamp(depth / edge_softness, 0.0, 1.0);
}
