// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_ground.gdshaderinc
#ifndef LANDSCAPE_GROUND
#define LANDSCAPE_GROUND

global uniform vec4 sky_horizon_color : source_color;
global uniform float sky_night_strength;

group_uniforms Ground_Match;
uniform sampler2DArray ground_textures : source_color, filter_linear_mipmap, hint_default_white;
uniform int ground_texture_detail[16];
uniform float ground_lod : hint_range(0.0, 8.0) = 2.5;
uniform bool ground_painterly = true;

uniform bool ground_grass_blend_enabled = false;
uniform vec3 ground_grass_tint_color : source_color = vec3(0.36, 0.40, 0.18);
uniform float ground_grass_tint_strength = 0.7;
uniform float ground_grass_preserve_detail = 0.6;
uniform float ground_grass_slope_min = 0.55;
uniform float ground_grass_slope_max = 0.85;
uniform float ground_grass_height_min = -1000.0;
uniform float ground_grass_height_max = 1000.0;
uniform float ground_grass_height_fade = 2.0;
uniform float ground_grass_noise_scale = 0.6;
uniform float ground_grass_noise_amount = 0.35;

uniform float ground_variation_scale = 0.06;
uniform float ground_variation_detail = 0.35;
uniform float ground_value_variation = 0.18;
uniform float ground_tint_variation = 0.12;
uniform vec4 ground_paint_warm_tint : source_color = vec4(1.0, 0.86, 0.62, 1.0);
uniform vec4 ground_paint_cool_tint : source_color = vec4(0.66, 0.74, 0.95, 1.0);
uniform int ground_toon_steps = 4;
uniform float ground_toon_softness = 0.35;
uniform float ground_toon_amount = 0.5;
uniform float ground_desaturation = 0.18;
uniform float ground_pastel_lift = 0.06;
uniform float ground_sky_tint_amount = 0.15;
uniform float ground_night_darken = 0.35;

uniform bool ground_pastel_enabled = false;
uniform float ground_pastel_amount = 1.0;
uniform float ground_pastel_saturation = 0.72;
uniform float ground_pastel_value_floor = 0.42;
uniform float ground_pastel_quantize = 0.0;

float gr_luma(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

float gr_hash_blend(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float gr_noise_blend(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(gr_hash_blend(i), gr_hash_blend(i + vec2(1.0, 0.0)), f.x), mix(gr_hash_blend(i + vec2(0.0, 1.0)), gr_hash_blend(i + vec2(1.0, 1.0)), f.x), f.y);
}

float gr_hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float gr_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(gr_hash21(i), gr_hash21(i + vec2(1.0, 0.0)), u.x), mix(gr_hash21(i + vec2(0.0, 1.0)), gr_hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}

float gr_fbm(vec2 p) {
	float total = 0.0;
	float amp = 0.6;
	float freq = 1.0;
	for (int i = 0; i < 3; i++) {
		total += gr_noise(p * freq) * amp;
		freq *= 2.0;
		amp *= 0.5;
	}
	return total;
}

float gr_soft_quantize(float x, int steps, float softness) {
	float fsteps = float(steps);
	float scaled = x * fsteps;
	float base = floor(scaled);
	float edge = clamp(softness * 0.5, 0.0001, 0.5);
	return (base + smoothstep(0.5 - edge, 0.5 + edge, scaled - base)) / fsteps;
}

vec3 ground_texture_color(vec3 world) {
	vec3 uv = landscape_full_uv(world);
	if (uv.z < 0.0 || LandscapeTextureCount <= 0) {
		return vec3(0.5);
	}
	int per_zone = (LandscapeTextureCount + 3) / 4;
	vec3 col = vec3(0.0);
	float total = 0.0;
	vec2 local = landscape_local(world).xz;
	for (int g = 0; g < 4; g++) {
		if (g * 4 >= LandscapeTextureCount) {
			break;
		}
		vec4 s = texture(Splatmaps, vec3(uv.xy, float(g) + uv.z * float(per_zone)));
		for (int c = 0; c < 4; c++) {
			int i = g * 4 + c;
			if (i >= LandscapeTextureCount) {
				break;
			}
			float w = s[c];
			if (w <= 0.001) {
				continue;
			}
			float detail = float(ground_texture_detail[i]) / max(ZonesSize, 1.0);
			col += textureLod(ground_textures, vec3(local * detail, float(i)), ground_lod).rgb * w;
			total += w;
		}
	}
	return total > 0.0001 ? col / total : vec3(0.5);
}

vec3 ground_grass_tint(vec3 base, vec3 world, vec3 n) {
	float slope_mask = smoothstep(ground_grass_slope_min, ground_grass_slope_max, clamp(n.y, 0.0, 1.0));
	float low = smoothstep(ground_grass_height_min - ground_grass_height_fade, ground_grass_height_min + ground_grass_height_fade, world.y);
	float high = 1.0 - smoothstep(ground_grass_height_max - ground_grass_height_fade, ground_grass_height_max + ground_grass_height_fade, world.y);
	float noise_term = mix(1.0, gr_noise_blend(world.xz * ground_grass_noise_scale), ground_grass_noise_amount);
	float mask = clamp(slope_mask * low * high * noise_term * ground_grass_tint_strength, 0.0, 1.0);
	vec3 recolor = ground_grass_tint_color * (gr_luma(base) / max(gr_luma(ground_grass_tint_color), 1e-4));
	return mix(base, mix(ground_grass_tint_color, recolor, ground_grass_preserve_detail), mask);
}

vec3 ground_painterly_color(vec3 base, vec3 world) {
	vec2 p = world.xz * ground_variation_scale;
	float patch = gr_fbm(p);
	float detail = gr_fbm(p * 3.7 + vec2(19.3, 7.1));
	float mixed = mix(patch, detail, ground_variation_detail);
	vec3 col = base * (1.0 + (mixed - 0.5) * 2.0 * ground_value_variation);
	col = mix(col, col * mix(ground_paint_cool_tint.rgb, ground_paint_warm_tint.rgb, detail), ground_tint_variation);
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	if (lum > 0.0001) {
		col *= mix(1.0, gr_soft_quantize(lum, ground_toon_steps, ground_toon_softness) / lum, ground_toon_amount);
	}
	col = mix(col, vec3(dot(col, vec3(0.299, 0.587, 0.114))), ground_desaturation);
	col = mix(col, col + vec3(ground_pastel_lift), ground_pastel_lift);
	col = mix(col, col * sky_horizon_color.rgb, ground_sky_tint_amount);
	float night = clamp(sky_night_strength, 0.0, 1.0);
	col = mix(col, col * 0.55, night * ground_night_darken);
	col = mix(col, vec3(dot(col, vec3(0.299, 0.587, 0.114))), night * ground_night_darken * 0.5);
	return col;
}

vec3 ground_pastel(vec3 c) {
	float luma = gr_luma(c);
	vec3 desat = mix(vec3(luma), c, ground_pastel_saturation);
	float target = mix(max(luma, ground_pastel_value_floor), 1.0, ground_pastel_lift);
	vec3 scaled = clamp(desat * (target / max(luma, 1e-4)), vec3(0.0), vec3(1.0));
	if (ground_pastel_quantize > 0.001) {
		float steps = mix(48.0, 5.0, ground_pastel_quantize);
		scaled = floor(scaled * steps + 0.5) / steps;
	}
	return scaled;
}

vec3 ground_albedo(vec3 world, vec3 n) {
	vec3 col = ground_texture_color(world);
	if (ground_grass_blend_enabled) {
		col = ground_grass_tint(col, world, n);
	}
	if (ground_painterly) {
		col = ground_painterly_color(col, world);
	}
	if (ground_pastel_enabled) {
		col = mix(col, ground_pastel(col), ground_pastel_amount);
	}
	return col;
}
#endif
