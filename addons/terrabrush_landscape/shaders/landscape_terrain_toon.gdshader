// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Terrain/Shaders/terrain_painterly_toon.gdshader
shader_type spatial;
render_mode cull_back, blend_mix, depth_draw_opaque, diffuse_toon, specular_schlick_ggx;

#include "res://addons/terrabrush_landscape/shaders/landscape_cloud_shadow.gdshaderinc"

#include "res://addons/terrabrush/Resources/Shaders/heightmap_clipmap_shader_include.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_terrain_painterly.gdshaderinc"

global uniform vec4 sky_horizon_color;
global uniform float sky_night_strength;

group_uniforms Painterly_Surface;
uniform float roughness_override : hint_range(0.0, 1.0) = 1.0;
uniform bool force_matte = true;

group_uniforms Painterly_Pastel;
uniform bool pastel_enabled = true;
uniform float pastel_amount : hint_range(0.0, 1.0) = 1.0;
uniform float pastel_saturation : hint_range(0.0, 1.0) = 0.72;
uniform float pastel_value_floor : hint_range(0.0, 1.0) = 0.42;
uniform float pastel_quantize : hint_range(0.0, 1.0) = 0.0;

group_uniforms Grass_Blend;
uniform bool grass_blend_enabled = true;
uniform vec3 grass_tint_color : source_color = vec3(0.36, 0.40, 0.18);
uniform float grass_tint_strength : hint_range(0.0, 1.0) = 0.7;
uniform float grass_preserve_detail : hint_range(0.0, 1.0) = 0.6;
uniform float grass_slope_min : hint_range(0.0, 1.0) = 0.55;
uniform float grass_slope_max : hint_range(0.0, 1.0) = 0.85;
uniform float grass_height_min = -1000.0;
uniform float grass_height_max = 1000.0;
uniform float grass_height_fade : hint_range(0.01, 30.0) = 2.0;
uniform float grass_noise_scale : hint_range(0.0, 5.0) = 0.6;
uniform float grass_noise_amount : hint_range(0.0, 1.0) = 0.35;

varying vec3 _worldVertex;
varying vec3 _worldNormal;
varying vec3 _triplanarPos;
varying vec3 _triplanarPowerNormal;

float blend_luma(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

float blend_hash(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float blend_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = blend_hash(i);
	float b = blend_hash(i + vec2(1.0, 0.0));
	float c = blend_hash(i + vec2(0.0, 1.0));
	float d = blend_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

vec3 apply_pastel(vec3 c) {
	float luma = dot(c, vec3(0.2126, 0.7152, 0.0722));
	vec3 desat = mix(vec3(luma), c, pastel_saturation);
	float target = max(luma, pastel_value_floor);
	target = mix(target, 1.0, pastel_lift);
	vec3 scaled = desat * (target / max(luma, 1e-4));
	scaled = clamp(scaled, vec3(0.0), vec3(1.0));
	if (pastel_quantize > 0.001) {
		float steps = mix(48.0, 5.0, pastel_quantize);
		scaled = floor(scaled * steps + 0.5) / steps;
	}
	return clamp(scaled, vec3(0.0), vec3(1.0));
}

vec3 apply_grass_blend(vec3 base, vec3 world_pos, vec3 world_normal) {
	float up = clamp(normalize(world_normal).y, 0.0, 1.0);
	float slope_mask = smoothstep(grass_slope_min, grass_slope_max, up);

	float low_fade = smoothstep(grass_height_min - grass_height_fade, grass_height_min + grass_height_fade, world_pos.y);
	float high_fade = 1.0 - smoothstep(grass_height_max - grass_height_fade, grass_height_max + grass_height_fade, world_pos.y);
	float height_mask = low_fade * high_fade;

	float n = blend_noise(world_pos.xz * grass_noise_scale);
	float noise_term = mix(1.0, n, grass_noise_amount);

	float mask = clamp(slope_mask * height_mask * noise_term * grass_tint_strength, 0.0, 1.0);

	float base_lum = blend_luma(base);
	float tint_lum = max(blend_luma(grass_tint_color), 1e-4);
	vec3 recolor = grass_tint_color * (base_lum / tint_lum);
	vec3 grass_surface = mix(grass_tint_color, recolor, grass_preserve_detail);

	return mix(base, grass_surface, mask);
}

void vertex() {
	_worldVertex = vec3(0.0);
	_worldNormal = vec3(0.0);
	_triplanarPos = vec3(0.0);
	_triplanarPowerNormal = vec3(0.0);
	calculateHeightmapVertex(
		MODEL_MATRIX,
		COLOR,
		VERTEX,
		NORMAL,
		_worldVertex,
		_worldNormal,
		_triplanarPos,
		_triplanarPowerNormal
	);
}

void fragment() {
	vec3 base_albedo = vec3(0.0);
	calculateHeightmapFragment(
		_worldVertex,
		_worldNormal,
		_triplanarPos,
		_triplanarPowerNormal,
		base_albedo,
		NORMAL_MAP,
		METALLIC,
		SPECULAR,
		ROUGHNESS
	);

	if (grass_blend_enabled) {
		base_albedo = apply_grass_blend(base_albedo, _worldVertex, _worldNormal);
	}

	vec3 painted = apply_painterly(base_albedo, _worldVertex, sky_horizon_color, sky_night_strength);
	if (pastel_enabled) {
		vec3 soft = apply_pastel(painted);
		ALBEDO = mix(painted, soft, pastel_amount);
		ALBEDO = apply_cloud_shadow(ALBEDO, (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	} else {
		ALBEDO = apply_cloud_shadow(painted, (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	}

	if (force_matte) {
		ROUGHNESS = roughness_override;
		SPECULAR = 0.0;
	}
}
