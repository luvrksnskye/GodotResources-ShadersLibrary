// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_puddles.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_lambert, specular_schlick_ggx, shadows_disabled;

#include "res://addons/terrabrush/Resources/Shaders/clipmap_shader_include.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_cloud_shadow.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_sky_light.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_anime_water.gdshaderinc"

global uniform sampler2D landscape_ripples : filter_linear, repeat_disable;
global uniform vec4 sky_top_color : source_color;
global uniform vec4 sky_horizon_color : source_color;
global uniform float sky_night_strength;
global uniform vec4 landscape_ripples_rect;
global uniform sampler2D landscape_interaction : filter_linear, repeat_disable;
global uniform vec4 landscape_interaction_rect;
global uniform vec3 sky_moon_dir;
global uniform vec4 sky_sun_color : source_color;
global uniform float landscape_rain;
global uniform float landscape_wetness;
global uniform vec4 sky_phase_weights;
global uniform float landscape_wet_feet;

uniform sampler2DArray LandscapeMasks : hint_default_black, repeat_disable;
uniform int LandscapeMaskCount = 0;
uniform sampler2DArray WaterTextures : hint_default_transparent, repeat_disable;
uniform float WaterFactor = 0.0;
uniform int mask_index = 0;

group_uniforms Shape;
uniform float threshold : hint_range(0.0, 1.0) = 0.45;
uniform float softness : hint_range(0.001, 0.5) = 0.06;
uniform float wet_edge : hint_range(0.0, 0.6) = 0.22;
uniform float breakup : hint_range(0.0, 1.0) = 0.35;
uniform float breakup_scale = 0.35;
uniform float max_slope : hint_range(0.0, 1.0) = 0.18;
uniform float slope_wet : hint_range(0.0, 1.0) = 0.5;

group_uniforms Look;
uniform vec4 puddle_color : source_color = vec4(0.16, 0.22, 0.27, 1.0);
uniform float puddle_alpha : hint_range(0.0, 1.0) = 0.82;
uniform vec4 wet_color : source_color = vec4(0.06, 0.07, 0.06, 1.0);
uniform float wet_darkness : hint_range(0.0, 1.0) = 0.38;
uniform float lift = 0.025;
uniform float sky_reflection : hint_range(0.0, 2.0) = 0.45;
uniform vec4 reflection_tint : source_color = vec4(0.62, 0.7, 0.82, 1.0);
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;

group_uniforms Rain;
uniform float rain : hint_range(0.0, 1.0) = 0.0;

uniform float drop_density = 0.38;
uniform float drop_speed = 0.32;
uniform float drop_chance : hint_range(0.0, 1.0) = 0.3;
uniform float drop_ring_width : hint_range(0.01, 0.3) = 0.035;
uniform float drop_reach : hint_range(0.05, 0.25) = 0.23;
uniform float drop_strength : hint_range(0.0, 4.0) = 0.0;
uniform float drop_glow : hint_range(0.0, 1.5) = 0.7;
uniform vec4 drop_line_color : source_color = vec4(0.93, 0.96, 1.0, 1.0);
uniform float reflection_bands : hint_range(0.0, 6.0) = 3.0;
uniform float drop_view_distance = 28.0;
uniform float ripple_strength : hint_range(0.0, 20.0) = 2.5;

uniform float rain_growth : hint_range(0.0, 0.5) = 0.14;

group_uniforms Player;
uniform float step_ripples : hint_range(0.0, 3.0) = 1.0;
uniform float splash_wetness : hint_range(0.0, 1.0) = 0.6;
uniform float splash_reach : hint_range(0.0, 0.6) = 0.25;
uniform float ripple_shine : hint_range(0.0, 2.0) = 0.6;

group_uniforms Night;
uniform vec4 moon_color : source_color = vec4(0.75, 0.88, 1.0, 1.0);
uniform float moon_glint : hint_range(0.0, 4.0) = 1.4;
uniform float moon_sharpness : hint_range(16.0, 2048.0) = 600.0;
uniform float sky_light_response : hint_range(0.0, 1.0) = 0.7;

varying vec3 v_world;

float p_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float p_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(p_hash(i), p_hash(i + vec2(1.0, 0.0)), u.x), mix(p_hash(i + vec2(0.0, 1.0)), p_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float drops(vec2 p) {
	vec2 q = p * drop_density;
	vec2 cell = floor(q);
	vec2 o = vec2(p_hash(cell), p_hash(cell + 3.1)) * 0.5 + 0.25;
	float phase = TIME * drop_speed + p_hash(cell + 9.7);
	float t = fract(phase);
	float on = step(p_hash(cell + floor(phase) * 1.37), max(rain, landscape_rain) * drop_chance);
	float d = distance(fract(q), o) / max(drop_density, 0.01);
	d += (p_noise(p * 7.0 + cell * 3.1) - 0.5) * 0.035;

	float r = t * min(drop_reach, 0.24) / max(drop_density, 0.01);
	float ring = 1.0 - smoothstep(drop_ring_width * 0.45, drop_ring_width, abs(d - r));
	ring = max(ring, (1.0 - smoothstep(drop_ring_width * 0.3, drop_ring_width * 0.7, abs(d - r * 0.55))) * 0.45 * smoothstep(0.45, 0.6, t));
	float fade = (1.0 - t) * (1.0 - t) * smoothstep(0.0, 0.08, t);
	return ring * fade * on;
}

float ripples(vec2 p) {
	vec2 uv = (p - landscape_ripples_rect.xy) / landscape_ripples_rect.z;
	if (landscape_ripples_rect.w < 0.5 || uv.x <= 0.0 || uv.y <= 0.0 || uv.x >= 1.0 || uv.y >= 1.0) {
		return 0.0;
	}
	return texture(landscape_ripples, uv).r;
}

float trampled(vec2 p) {
	vec2 uv = (p - landscape_interaction_rect.xy) / landscape_interaction_rect.z;
	if (landscape_interaction_rect.w < 0.5 || uv.x <= 0.0 || uv.y <= 0.0 || uv.x >= 1.0 || uv.y >= 1.0) {
		return 0.0;
	}
	return texture(landscape_interaction, uv).b;
}

void vertex() {
	vec3 w;
	calculateVertex(MODEL_MATRIX, COLOR, VERTEX, w);
	v_world = w;
	if (WaterFactor > 0.0) {
		vec3 zuv = calculateZoneUV(w);
		if (zuv.z >= 0.0) {
			VERTEX.y -= texture(WaterTextures, zuv).r * WaterFactor;
		}
	}
	VERTEX.y += lift;
}

void fragment() {
	vec3 zuv = calculateZoneUV(v_world);
	if (zuv.z < 0.0 || texture(HeightmapTextures, zuv).g > 0.0 || LandscapeMaskCount <= 0) {
		discard;
	}
	vec3 fuv = Resolution > 1.0 ? calculateZoneUVResolution(v_world, false) : zuv;
	float m = texture(LandscapeMasks, vec3(fuv.xy, fuv.z * float(LandscapeMaskCount) + float(mask_index))).r;
	float n = p_noise(v_world.xz * breakup_scale) * 0.65 + p_noise(v_world.xz * breakup_scale * 3.3) * 0.35;
	m += (n - 0.5) * breakup;
	float th = threshold - landscape_wetness * rain_growth;
	float water = smoothstep(th, th + softness, m);
	float wet = smoothstep(th - wet_edge - landscape_wetness * rain_growth, th, m);

	float ground_slope = 1.0 - normalize(cross(dFdy(v_world), dFdx(v_world))).y;
	float flat_ground = 1.0 - smoothstep(max_slope * 0.6, max_slope, abs(ground_slope));
	water *= flat_ground;
	wet *= mix(slope_wet, 1.0, flat_ground);

	float near = smoothstep(th - wet_edge - splash_reach, th - wet_edge, m);
	wet = max(wet, trampled(v_world.xz) * near * splash_wetness);

	wet = max(wet, smoothstep(0.25, 0.7, trampled(v_world.xz)) * landscape_wet_feet * 0.75);
	if (wet <= 0.002) {
		discard;
	}

	vec2 p0 = v_world.xz;
	float ed = 0.04;
	float er = 0.2;
	float near_cam = 1.0 - smoothstep(drop_view_distance * 0.6, drop_view_distance, distance(v_world, CAMERA_POSITION_WORLD));
	vec2 gd = vec2(drops(p0 + vec2(ed, 0.0)) - drops(p0 - vec2(ed, 0.0)), drops(p0 + vec2(0.0, ed)) - drops(p0 - vec2(0.0, ed))) / (2.0 * ed) * 0.012 * drop_strength * near_cam;
	float drop_crest = drops(p0) * near_cam;
	vec2 gr = vec2(ripples(p0 + vec2(er, 0.0)) - ripples(p0 - vec2(er, 0.0)), ripples(p0 + vec2(0.0, er)) - ripples(p0 - vec2(0.0, er))) / (2.0 * er) * step_ripples;
	vec2 slope = (gd + gr) * ripple_strength * water;
	vec3 nw = normalize(vec3(-slope.x, 1.0, -slope.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	vec3 col = mix(wet_color.rgb, puddle_color.rgb, water);
	ALBEDO = apply_cloud_shadow(sky_lit(col, sky_light_response), v_world);
	vec3 view = normalize(CAMERA_POSITION_WORLD - v_world);
	vec3 r = reflect(-view, nw);
	float fres = mix(0.03, 1.0, pow(1.0 - clamp(dot(nw, view), 0.0, 1.0), fresnel_power));

	float sky_t = clamp(r.y * 1.5, 0.0, 1.0);
	if (reflection_bands > 0.5) {
		float bt = sky_t * reflection_bands;
		sky_t = (floor(bt) + smoothstep(0.42, 0.58, fract(bt))) / reflection_bands;
		float bf = fres * reflection_bands;
		fres = (floor(bf) + smoothstep(0.4, 0.6, fract(bf))) / reflection_bands;
	}
	vec3 sky = mix(sky_horizon_color.rgb, sky_top_color.rgb, sky_t) * (1.0 - sky_night_strength * 0.7);

	EMISSION = sky * reflection_tint.rgb * fres * water * sky_reflection;
	float moon = pow(max(dot(r, normalize(sky_moon_dir + vec3(0.0, 0.0001, 0.0))), 0.0), moon_sharpness);
	EMISSION += moon_color.rgb * moon * moon_glint * SKY_NIGHT * water;
	float shine = clamp(length(slope) * 0.15, 0.0, 1.0);
	EMISSION += mix(sky_sun_color.rgb, moon_color.rgb, SKY_NIGHT) * shine * ripple_shine * water * fres * 0.4;

	vec3 line_col = mix(drop_line_color.rgb, moon_color.rgb, SKY_NIGHT * 0.6) * (1.0 - SKY_NIGHT * 0.5);
	EMISSION += line_col * drop_crest * drop_glow * water;

	float foam = aw_splashes(v_world.xz) * smoothstep(0.0, 0.3, water + wet * 0.5);
	vec4 ht = aw_hour_tint(sky_phase_weights, sky_sun_color.rgb, v_world.xz);
	vec3 foam_col = ht.rgb * (1.0 - SKY_NIGHT * 0.4);
	ALBEDO = mix(ALBEDO, foam_col, foam);
	EMISSION = mix(EMISSION, foam_col * (0.35 + ht.a), foam);
	ROUGHNESS = mix(0.55, 0.03, water);
	METALLIC = 0.0;
	SPECULAR = mix(0.25, 0.9, water);
	ALPHA = max(max(water * puddle_alpha, wet * wet_darkness), foam);
}
