// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/tree_bark_painterly.gdshader
shader_type spatial;
render_mode cull_back, specular_disabled, diffuse_burley;

uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;
uniform float sky_deep_night_weight : hint_range(0.0, 1.0) = 0.0;

group_uniforms Coordinates;
uniform float bark_scale = 2.6;
uniform float trunk_stretch : hint_range(0.2, 6.0) = 2.4;
uniform float warp_amount : hint_range(0.0, 1.0) = 0.35;
uniform float voronoi_scale = 1.15;
uniform float groove_width : hint_range(0.0, 0.5) = 0.13;

group_uniforms Bark_Palette;
uniform vec3 bark_dark : source_color = vec3(0.15, 0.105, 0.085);
uniform vec3 bark_mid : source_color = vec3(0.34, 0.25, 0.18);
uniform vec3 bark_light : source_color = vec3(0.56, 0.45, 0.33);
uniform vec3 groove_color : source_color = vec3(0.075, 0.05, 0.05);
uniform float groove_depth : hint_range(0.0, 1.0) = 0.72;

group_uniforms Moss;
uniform vec3 moss_color : source_color = vec3(0.27, 0.41, 0.19);
uniform float moss_amount : hint_range(0.0, 1.0) = 0.32;
uniform float moss_scale = 3.4;
uniform float moss_up_bias : hint_range(0.0, 1.0) = 0.7;

group_uniforms Painterly;
uniform float painterly_bands : hint_range(1.0, 12.0) = 5.0;
uniform float painterly_softness : hint_range(0.0, 1.0) = 0.45;
uniform float brush_scale = 8.5;
uniform float brush_amount : hint_range(0.0, 1.0) = 0.24;
uniform sampler2D painterly_tex : source_color, hint_default_white;
uniform float painterly_tex_amount : hint_range(0.0, 1.0) = 0.0;
uniform float painterly_tex_scale = 3.0;

group_uniforms Per_Tree_Variation;
uniform float hue_variation : hint_range(0.0, 1.0) = 0.1;
uniform float value_variation : hint_range(0.0, 1.0) = 0.14;

group_uniforms Bump;
uniform float bump_strength : hint_range(0.0, 4.0) = 1.2;

group_uniforms NPR_Light;
uniform float terminator_position : hint_range(0.0, 1.0) = 0.5;
uniform float terminator_hardness : hint_range(0.0, 1.0) = 0.55;
uniform float terminator_width : hint_range(0.0, 0.5) = 0.12;
uniform vec3 sss_color : source_color = vec3(0.42, 0.24, 0.18);
uniform vec3 shadow_color : source_color = vec3(0.3, 0.32, 0.46);
uniform float shadow_transition : hint_range(0.0, 1.0) = 0.35;
uniform vec3 band_warm : source_color = vec3(1.0, 0.86, 0.62);
uniform float band_strength : hint_range(0.0, 1.0) = 0.55;
uniform float light_tint_strength : hint_range(0.0, 1.0) = 0.5;

group_uniforms Sky_Night;
uniform vec3 sky_ambient_color : source_color = vec3(0.45, 0.6, 0.85);
uniform float sky_tint_amount : hint_range(0.0, 1.0) = 0.14;
uniform float night_darken : hint_range(0.0, 1.0) = 0.5;

varying vec3 v_obj;
varying vec3 v_origin;
varying vec3 v_world;
varying vec3 v_wnormal;

float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 hash33(vec3 p) {
	p = vec3(dot(p, vec3(127.1, 311.7, 74.7)),
			dot(p, vec3(269.5, 183.3, 246.1)),
			dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453123);
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash13(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash13(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash13(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash13(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash13(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash13(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash13(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash13(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);
	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);
	return mix(nxy0, nxy1, f.z);
}

float fbm(vec3 p) {
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		s += a * vnoise(p);
		p = p * 2.02 + vec3(37.1, 17.7, 29.3);
		a *= 0.5;
	}
	return s;
}

vec2 voronoi(vec3 x) {
	vec3 p = floor(x);
	vec3 f = fract(x);
	vec3 mb = vec3(0.0);
	vec3 mr = vec3(0.0);
	float res = 8.0;
	for (int k = -1; k <= 1; k++) {
		for (int j = -1; j <= 1; j++) {
			for (int i = -1; i <= 1; i++) {
				vec3 b = vec3(float(i), float(j), float(k));
				vec3 o = hash33(p + b);
				vec3 r = b + o - f;
				float d = dot(r, r);
				if (d < res) {
					res = d;
					mr = r;
					mb = b;
				}
			}
		}
	}
	float edge = 8.0;
	for (int k = -1; k <= 1; k++) {
		for (int j = -1; j <= 1; j++) {
			for (int i = -1; i <= 1; i++) {
				vec3 b = mb + vec3(float(i), float(j), float(k));
				vec3 o = hash33(p + b);
				vec3 r = b + o - f;
				vec3 d = mr - r;
				if (dot(d, d) > 0.00001) {
					edge = min(edge, dot(0.5 * (mr + r), normalize(r - mr)));
				}
			}
		}
	}
	return vec2(edge, sqrt(res));
}

vec3 blend_overlay(vec3 b, vec3 s) {
	vec3 lo = 2.0 * b * s;
	vec3 hi = 1.0 - 2.0 * (1.0 - b) * (1.0 - s);
	return mix(lo, hi, step(vec3(0.5), b));
}

vec3 apply_hue_shift(vec3 color, float shift_amount) {
	const vec3 k = vec3(0.57735, 0.57735, 0.57735);
	float angle = shift_amount * PI;
	float ca = cos(angle);
	float sa = sin(angle);
	return color * ca + cross(k, color) * sa + k * dot(k, color) * (1.0 - ca);
}

vec3 painterly_posterize(vec3 c, float bands, float soft) {
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	float scaled = l * bands;
	float base = floor(scaled) / bands;
	float f = fract(scaled);
	float edge = smoothstep(0.5 - soft * 0.5, 0.5 + soft * 0.5, f) / bands;
	float ql = base + edge;
	return c * (ql / max(l, 0.0001));
}

vec3 npr_bark_tint(float lit, float night) {
	float p = terminator_position;
	float w = max(terminator_width, 0.0001);
	float soft = mix(0.06, 0.001, terminator_hardness);
	float la = smoothstep(p - soft, p + soft, lit);
	float depth = clamp((p - lit) / max(shadow_transition, 0.0001), 0.0, 1.0);
	vec3 sh = mix(sss_color, shadow_color, depth);
	sh = mix(sh, sky_ambient_color * 0.5, night * 0.5);
	vec3 tint = mix(sh, vec3(1.0), la);
	float band = smoothstep(w, 0.0, abs(lit - p));
	tint = mix(tint, band_warm, band * (1.0 - la) * band_strength);
	tint *= mix(1.0, 1.0 - night_darken, night);
	return tint;
}

void vertex() {
	v_obj = VERTEX;
	v_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnormal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 sp = v_obj * bark_scale;
	sp.y /= max(trunk_stretch, 0.001);
	vec3 warp = vec3(fbm(sp + 11.0), fbm(sp + 27.0), fbm(sp + 43.0)) * 2.0 - 1.0;
	vec3 wp = sp + warp * warp_amount;

	float grain = fbm(wp);
	vec2 vor = voronoi(wp * voronoi_scale);
	float crack = 1.0 - smoothstep(0.0, groove_width, vor.x);

	float moss_n = fbm(v_obj * moss_scale + 5.0);
	float up = clamp(v_wnormal.y * 0.5 + 0.5, 0.0, 1.0);
	float moss = smoothstep(0.5, 0.82, moss_n) * mix(1.0 - moss_up_bias, 1.0, up) * moss_amount;

	float height = grain * 0.75 - crack * groove_depth * 0.5 + moss * 0.15;
	if (bump_strength > 0.0) {
		vec3 nb = normalize(NORMAL - (TANGENT * dFdx(height) + BINORMAL * dFdy(height)) * bump_strength * 42.0);
		NORMAL = normalize(nb);
	}

	vec3 col = mix(bark_dark, bark_mid, smoothstep(0.28, 0.55, grain));
	col = mix(col, bark_light, smoothstep(0.55, 0.85, grain));
	col = mix(col, groove_color, crack * groove_depth);
	col = mix(col, moss_color, moss);

	float brush = fbm(wp * brush_scale);
	col = mix(col, blend_overlay(col, vec3(brush)), brush_amount);

	if (painterly_tex_amount > 0.0) {
		vec3 pt = texture(painterly_tex, UV * painterly_tex_scale).rgb;
		col = mix(col, blend_overlay(col, pt), painterly_tex_amount);
	}

	col = painterly_posterize(col, painterly_bands, painterly_softness);

	float rnd = hash13(v_origin * 1.37);
	float rnd2 = hash13(v_origin * 2.71 + 4.0);
	col = apply_hue_shift(col, (rnd * 2.0 - 1.0) * hue_variation);
	col *= 1.0 + (rnd2 * 2.0 - 1.0) * value_variation;

	float night = clamp(sky_night_strength + sky_deep_night_weight * 0.5, 0.0, 1.0);
	vec3 amb = mix(col, sky_ambient_color, sky_tint_amount);
	col = mix(amb, amb * (1.0 - night_darken), night);

	ALBEDO = col;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	vec3 N = normalize(NORMAL);
	vec3 L = normalize(LIGHT);
	float ndl = dot(N, L);
	float lit = (ndl * 0.5 + 0.5) * ATTENUATION;
	float night = clamp(sky_night_strength + sky_deep_night_weight * 0.5, 0.0, 1.0);
	vec3 tint = npr_bark_tint(lit, night);
	float lum = dot(LIGHT_COLOR.rgb, vec3(0.299, 0.587, 0.114));
	vec3 li = mix(vec3(lum), LIGHT_COLOR.rgb, light_tint_strength);
	DIFFUSE_LIGHT += tint * li;
}
