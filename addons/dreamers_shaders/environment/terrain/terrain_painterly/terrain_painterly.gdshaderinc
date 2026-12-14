// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Terrain/Shaders/terrain_painterly.gdshaderinc
#ifndef TERRAIN_PAINTERLY_INC
#define TERRAIN_PAINTERLY_INC

#ifndef PASTEL_VALUE_LIFT
#define PASTEL_VALUE_LIFT 0.14
#endif

#include "res://addons/dreamers_shaders/core/includes/cloud_shadow.gdshaderinc"

uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

group_uniforms Surface;
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 albedo_color : source_color = vec4(0.56, 0.64, 0.4, 1.0);
uniform float texture_scale = 0.25;
uniform float triplanar_sharpness : hint_range(1.0, 16.0) = 4.0;
uniform float roughness : hint_range(0.0, 1.0) = 1.0;
uniform float specular : hint_range(0.0, 1.0) = 0.0;

group_uniforms Painterly_Variation;
uniform float variation_scale : hint_range(0.005, 0.5) = 0.06;
uniform float variation_detail : hint_range(0.0, 1.0) = 0.35;
uniform float value_variation : hint_range(0.0, 1.0) = 0.18;
uniform float tint_variation : hint_range(0.0, 1.0) = 0.12;
uniform vec4 paint_warm_tint : source_color = vec4(1.0, 0.86, 0.62, 1.0);
uniform vec4 paint_cool_tint : source_color = vec4(0.66, 0.74, 0.95, 1.0);

group_uniforms Painterly_Toon;
uniform int toon_steps : hint_range(1, 8) = 4;
uniform float toon_softness : hint_range(0.0, 1.0) = 0.35;
uniform float toon_amount : hint_range(0.0, 1.0) = 0.5;

group_uniforms Painterly_Ethereal;
uniform float desaturation : hint_range(0.0, 1.0) = 0.18;
uniform float pastel_lift : hint_range(0.0, 0.5) = 0.06;
uniform float sky_tint_amount : hint_range(0.0, 1.0) = 0.15;
uniform float night_darken : hint_range(0.0, 1.0) = 0.35;

group_uniforms Painterly_Pastel;
uniform bool pastel_enabled = true;
uniform float pastel_amount : hint_range(0.0, 1.0) = 1.0;
uniform float pastel_saturation : hint_range(0.0, 1.0) = 0.72;
uniform float pastel_value_lift : hint_range(0.0, 1.0) = PASTEL_VALUE_LIFT;
uniform float pastel_value_floor : hint_range(0.0, 1.0) = 0.42;
uniform float pastel_quantize : hint_range(0.0, 1.0) = 0.0;
group_uniforms;

varying vec3 v_world;
varying vec3 v_world_normal;

float pt_hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float pt_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = pt_hash21(i);
	float b = pt_hash21(i + vec2(1.0, 0.0));
	float c = pt_hash21(i + vec2(0.0, 1.0));
	float d = pt_hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float pt_fbm(vec2 p) {
	float total = 0.0;
	float amp = 0.6;
	float freq = 1.0;
	for (int i = 0; i < 3; i++) {
		total += pt_noise(p * freq) * amp;
		freq *= 2.0;
		amp *= 0.5;
	}
	return total;
}

float pt_luma(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

float pt_soft_quantize(float x, int steps, float softness) {
	float fsteps = float(steps);
	float scaled = x * fsteps;
	float base = floor(scaled);
	float edge = clamp(softness * 0.5, 0.0001, 0.5);
	return (base + smoothstep(0.5 - edge, 0.5 + edge, scaled - base)) / fsteps;
}

vec3 terrain_base(vec3 world, vec3 normal) {
	vec3 w = pow(abs(normalize(normal)), vec3(triplanar_sharpness));
	w /= max(w.x + w.y + w.z, 0.0001);
	vec3 c = texture(albedo_tex, world.zy * texture_scale).rgb * w.x;
	c += texture(albedo_tex, world.xz * texture_scale).rgb * w.y;
	c += texture(albedo_tex, world.xy * texture_scale).rgb * w.z;
	return c * albedo_color.rgb;
}

vec3 apply_painterly(vec3 base_albedo, vec3 world) {
	vec2 p = world.xz * variation_scale;
	float detail = pt_fbm(p * 3.7 + vec2(19.3, 7.1));
	float mixed = mix(pt_fbm(p), detail, variation_detail);
	vec3 col = base_albedo * (1.0 + (mixed - 0.5) * 2.0 * value_variation);
	col = mix(col, col * mix(paint_cool_tint.rgb, paint_warm_tint.rgb, detail), tint_variation);
	float lum = pt_luma(col);
	if (lum > 0.0001) {
		col *= mix(1.0, pt_soft_quantize(lum, toon_steps, toon_softness) / lum, toon_amount);
	}
	col = mix(col, vec3(pt_luma(col)), desaturation);
	col = mix(col, col + vec3(pastel_lift), pastel_lift);
	col = mix(col, col * sky_horizon_color.rgb, sky_tint_amount);
	float night = clamp(sky_night_strength, 0.0, 1.0);
	col = mix(col, col * 0.55, night * night_darken);
	return mix(col, vec3(pt_luma(col)), night * night_darken * 0.5);
}

vec3 apply_pastel(vec3 c) {
	float luma = pt_luma(c);
	float target = mix(max(luma, pastel_value_floor), 1.0, pastel_value_lift);
	vec3 scaled = clamp(mix(vec3(luma), c, pastel_saturation) * (target / max(luma, 0.0001)), vec3(0.0), vec3(1.0));
	if (pastel_quantize > 0.001) {
		float steps = mix(48.0, 5.0, pastel_quantize);
		scaled = floor(scaled * steps + 0.5) / steps;
	}
	return clamp(scaled, vec3(0.0), vec3(1.0));
}

vec3 terrain_finish(vec3 base_albedo) {
	vec3 painted = apply_painterly(base_albedo, v_world);
	if (pastel_enabled) {
		painted = mix(painted, apply_pastel(painted), pastel_amount);
	}
	return apply_cloud_shadow(painted, v_world);
}

#endif
