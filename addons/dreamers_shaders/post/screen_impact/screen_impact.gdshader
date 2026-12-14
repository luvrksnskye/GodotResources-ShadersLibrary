// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_screen_impact.gdshader
// Based on "Threshold - Silhouette effect (Impact frame)" by TTien63 (CC0), https://godotshaders.com/shader/threshold-silohoutte-effect/
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

uniform vec2 center = vec2(0.5, 0.5);
uniform float radial_blur : hint_range(0.0, 0.2) = 0.0;
uniform int blur_samples : hint_range(4, 24) = 12;
uniform float chroma : hint_range(0.0, 0.05) = 0.0;

uniform float silhouette : hint_range(0.0, 1.0) = 0.0;
uniform float threshold : hint_range(0.0, 1.0) = 0.45;
uniform float smoothness : hint_range(0.0, 0.5) = 0.04;
uniform vec4 dark_color : source_color = vec4(0.03, 0.02, 0.08, 1.0);
uniform vec4 light_color : source_color = vec4(1.0, 0.92, 0.98, 1.0);
uniform bool invert = false;

uniform float invert_amount : hint_range(0.0, 1.0) = 0.0;

uniform float ethereal : hint_range(0.0, 1.0) = 0.0;
uniform float bloom_radius = 0.012;
uniform float bloom_threshold = 0.72;
uniform vec4 shadow_tint : source_color = vec4(0.62, 0.52, 0.86, 1.0);
uniform vec4 light_tint : source_color = vec4(1.0, 0.86, 0.96, 1.0);
uniform vec4 leak_a : source_color = vec4(1.0, 0.55, 0.85, 1.0);
uniform vec4 leak_b : source_color = vec4(0.6, 1.0, 0.9, 1.0);
uniform float prism : hint_range(0.0, 0.05) = 0.0;
uniform sampler2D emblem_tex : source_color, hint_default_transparent, filter_linear_mipmap, repeat_disable;
uniform float emblem : hint_range(0.0, 1.0) = 0.0;
uniform float emblem_size = 0.5;
uniform float emblem_spin = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.8, 0.95, 1.0);
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 vignette_color : source_color = vec4(0.12, 0.02, 0.2, 1.0);
uniform float vignette : hint_range(0.0, 1.0) = 0.0;

uniform float speed_lines : hint_range(0.0, 1.0) = 0.0;
uniform vec2 speed_center = vec2(0.5, 0.45);
uniform vec4 speed_color : source_color = vec4(0.85, 0.9, 1.0, 1.0);
uniform vec4 speed_accent : source_color = vec4(1.0, 0.55, 0.85, 1.0);
uniform float speed_density = 140.0;
uniform float speed_blur : hint_range(0.0, 0.1) = 0.03;
uniform float motion_blur : hint_range(0.0, 0.2) = 0.0;
uniform vec2 motion_center = vec2(0.5, 0.5);
uniform float motion_clear = 0.16;
uniform int motion_samples : hint_range(4, 16) = 10;

uniform vec2 cross_center = vec2(0.5, 0.5);
uniform vec4 cross_color : source_color = vec4(1.0, 0.82, 0.38, 1.0);
uniform float cross_lines : hint_range(0.0, 1.0) = 0.0;
uniform float cross_streak : hint_range(0.0, 1.0) = 0.0;
uniform float cross_x : hint_range(0.0, 1.0) = 0.0;
uniform float cross_spin = 0.0;

float hash11(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float line_field(vec2 uv, float t) {
	vec2 d = uv - speed_center;
	d.x *= 1.6;
	float r = length(d);
	float a = atan(d.y, d.x) / TAU + 0.5;
	float slot = floor(a * speed_density);
	float h = hash11(slot + floor(t * 18.0) * 0.37);
	float on = step(0.72, h);
	float width = fract(a * speed_density);
	float thin = smoothstep(0.5, 0.0, abs(width - 0.5) * (1.6 + h * 3.0));
	float reach = mix(0.32, 0.18, hash11(slot * 3.1 + floor(t * 18.0)));
	float radial = smoothstep(reach, reach + 0.25, r);
	return on * thin * radial;
}

float bar(float d, float w) {
	return exp(-abs(d) / max(w, 0.00001));
}

float cross_light(vec2 uv, float aspect) {
	vec2 p = (uv - cross_center) * vec2(aspect, 1.0);
	float l = cross_lines * (bar(p.y, 0.0014) + bar(p.x, 0.0014)) * (0.55 + 0.45 * exp(-length(p) * 2.0));
	l += cross_streak * (bar(p.y, 0.0045) * (0.35 + 0.65 * exp(-abs(p.x) * 1.4)) + bar(p.y, 0.03) * 0.25 * exp(-abs(p.x) * 2.5));
	float c = cos(PI * 0.25 + cross_spin);
	float s = sin(PI * 0.25 + cross_spin);
	vec2 a = mat2(vec2(c, -s), vec2(s, c)) * p;
	vec2 b = mat2(vec2(c, s), vec2(-s, c)) * p;
	l += cross_x * (bar(a.y, 0.005) * exp(-abs(a.x) * 3.2) + bar(b.y, 0.005) * exp(-abs(b.x) * 3.2));
	l += (cross_streak + cross_x) * 0.6 * exp(-length(p) * 18.0);
	return l;
}

vec3 sample_split(vec2 uv, vec2 dir) {
	return vec3(texture(screen_tex, uv + dir * chroma).r, texture(screen_tex, uv).g, texture(screen_tex, uv - dir * chroma).b);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 to_center = uv - center;
	vec2 dir = length(to_center) > 0.0001 ? normalize(to_center) : vec2(0.0);
	vec3 col = vec3(0.0);
	if (radial_blur > 0.0001) {
		for (int i = 0; i < blur_samples; i++) {
			float k = float(i) / float(blur_samples - 1);
			col += sample_split(uv - to_center * radial_blur * k, dir);
		}
		col /= float(blur_samples);
	} else {
		col = sample_split(uv, dir);
	}

	if (motion_blur > 0.0001) {
		vec2 md = uv - motion_center;
		float mask = smoothstep(motion_clear, motion_clear + 0.38, length(md * vec2(1.6, 1.0)));
		vec3 acc = vec3(0.0);
		for (int i = 0; i < motion_samples; i++) {
			float k = float(i) / float(motion_samples - 1);
			acc += texture(screen_tex, uv - md * motion_blur * mask * k).rgb;
		}
		col = mix(col, acc / float(motion_samples), mask);
	}

	if (silhouette > 0.0) {
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		float v = smoothstep(threshold - smoothness, threshold + smoothness, lum);
		vec3 sil = invert ? mix(light_color.rgb, dark_color.rgb, v) : mix(dark_color.rgb, light_color.rgb, v);
		col = mix(col, sil, silhouette);
	}

	if (speed_lines > 0.001) {
		vec2 sd = uv - speed_center;
		vec3 pulled = vec3(0.0);
		for (int i = 0; i < 6; i++) {
			pulled += texture(screen_tex, uv - sd * speed_blur * speed_lines * float(i) / 5.0).rgb;
		}
		col = mix(col, pulled / 6.0, speed_lines);
		float lines = line_field(uv, TIME);
		float accent = step(0.85, hash11(floor(atan(sd.y, sd.x) * 40.0) + floor(TIME * 18.0)));
		col = mix(col, mix(speed_color.rgb, speed_accent.rgb, accent), clamp(lines * speed_lines * 1.4, 0.0, 0.9));
	}

	if (ethereal > 0.001) {
		vec3 glow = vec3(0.0);
		for (int i = 0; i < 12; i++) {
			float a = float(i) * TAU / 12.0;
			for (int j = 1; j <= 2; j++) {
				vec2 o = vec2(cos(a), sin(a) * 1.7) * bloom_radius * float(j) * (1.0 + ethereal);
				vec3 s = texture(screen_tex, uv + o).rgb;
				glow += max(s - vec3(bloom_threshold), vec3(0.0));
			}
		}
		glow /= 24.0;
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		vec3 pastel = mix(shadow_tint.rgb, light_tint.rgb, smoothstep(0.05, 0.85, lum));
		vec3 graded = mix(col, pastel * (0.6 + lum * 0.75), 0.42);
		float d = length(to_center * vec2(1.6, 1.0));
		float ang = atan(to_center.y, to_center.x);
		vec3 leak = mix(leak_a.rgb, leak_b.rgb, 0.5 + 0.5 * sin(ang * 2.0 + TIME * 3.0)) * (1.0 - smoothstep(0.0, 0.85, d));
		vec3 ethereal_col = graded + glow * light_tint.rgb * 1.8 + leak * 0.32;
		ethereal_col = mix(ethereal_col, vec3(1.0, 0.95, 0.99), smoothstep(0.7, 1.0, ethereal) * 0.12);
		col = mix(col, ethereal_col, ethereal);
		if (prism > 0.0) {
			float fr = smoothstep(0.2, 0.9, d) * prism;
			vec3 p = vec3(texture(screen_tex, uv + dir * fr).r, texture(screen_tex, uv).g, texture(screen_tex, uv - dir * fr * 1.4).b);
			col = mix(col, max(col, p * vec3(1.1, 0.95, 1.15)), ethereal * 0.6);
		}
	}
	if (emblem > 0.001) {
		vec2 e = (uv - center) * vec2(1.6, 1.0) / max(emblem_size, 0.001);
		float c = cos(emblem_spin);
		float s = sin(emblem_spin);
		e = mat2(vec2(c, -s), vec2(s, c)) * e + 0.5;
		vec4 star = texture(emblem_tex, e);
		vec2 e2 = (uv - center) * vec2(1.6, 1.0) / max(emblem_size * 1.35, 0.001);
		e2 = mat2(vec2(c, s), vec2(-s, c)) * e2 + 0.5;
		float halo = texture(emblem_tex, e2).a;
		col = mix(col, star.rgb * 1.25 + vec3(0.15), star.a * emblem);
		col += leak_a.rgb * halo * (1.0 - star.a) * emblem * 0.5;
	}
	col = mix(col, vec3(1.0) - col, invert_amount);

	if (cross_lines + cross_streak + cross_x > 0.001) {
		float l = cross_light(uv, SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x);
		col += cross_color.rgb * l * 1.6 + vec3(1.0) * pow(clamp(l, 0.0, 1.0), 3.0) * 0.9;
	}

	float edge = smoothstep(0.35, 0.95, length(to_center * vec2(1.6, 1.0)));
	col = mix(col, vignette_color.rgb, edge * vignette);
	col = mix(col, flash_color.rgb, flash);
	COLOR = vec4(col, 1.0);
}
