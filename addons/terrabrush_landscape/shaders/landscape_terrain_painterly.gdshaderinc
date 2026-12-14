// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Terrain/Shaders/terrain_painterly.gdshaderinc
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

float _pt_hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float _pt_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = _pt_hash21(i);
	float b = _pt_hash21(i + vec2(1.0, 0.0));
	float c = _pt_hash21(i + vec2(0.0, 1.0));
	float d = _pt_hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float _pt_fbm(vec2 p) {
	float total = 0.0;
	float amp = 0.6;
	float freq = 1.0;
	for (int i = 0; i < 3; i++) {
		total += _pt_noise(p * freq) * amp;
		freq *= 2.0;
		amp *= 0.5;
	}
	return total;
}

float _pt_luminance(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

float _pt_soft_quantize(float x, int steps, float softness) {
	float fsteps = float(steps);
	float scaled = x * fsteps;
	float base = floor(scaled);
	float frac = scaled - base;
	float edge = clamp(softness * 0.5, 0.0001, 0.5);
	float smoothed = smoothstep(0.5 - edge, 0.5 + edge, frac);
	return (base + smoothed) / fsteps;
}

vec3 apply_painterly(vec3 base_albedo, vec3 world_pos, vec4 sky_horizon, float night_strength) {
	vec2 p = world_pos.xz * variation_scale;
	float patch = _pt_fbm(p);
	float detail = _pt_fbm(p * 3.7 + vec2(19.3, 7.1));
	float mixed = mix(patch, detail, variation_detail);

	vec3 col = base_albedo;

	float value_shift = (mixed - 0.5) * 2.0 * value_variation;
	col *= (1.0 + value_shift);

	vec3 paint_tint = mix(paint_cool_tint.rgb, paint_warm_tint.rgb, detail);
	col = mix(col, col * paint_tint, tint_variation);

	float lum = _pt_luminance(col);
	if (lum > 0.0001) {
		float quant = _pt_soft_quantize(lum, toon_steps, toon_softness);
		float scale = mix(1.0, quant / lum, toon_amount);
		col *= scale;
	}

	float gray = _pt_luminance(col);
	col = mix(col, vec3(gray), desaturation);
	col = mix(col, col + vec3(pastel_lift), pastel_lift);
	col = mix(col, col * sky_horizon.rgb, sky_tint_amount);

	float night = clamp(night_strength, 0.0, 1.0);
	col = mix(col, col * 0.55, night * night_darken);
	col = mix(col, vec3(_pt_luminance(col)), night * night_darken * 0.5);

	return col;
}
