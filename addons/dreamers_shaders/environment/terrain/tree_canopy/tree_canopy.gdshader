// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Terrain/Shaders/tree_canopy.gdshader
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_disabled, diffuse_burley;

uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;
uniform float sky_deep_night_weight : hint_range(0.0, 1.0) = 0.0;

group_uniforms Texture_and_Color;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform sampler2D alpha_mask_texture : filter_linear_mipmap;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float alpha_scissor_threshold : hint_range(0.0, 1.0) = 0.33;
uniform float hue_shift_amount : hint_range(-1.0, 1.0) = 0.0;

group_uniforms Color_Variation;
uniform vec4 variation_color : source_color = vec4(0.8, 0.9, 0.2, 1.0);
uniform float variation_amount : hint_range(0.0, 1.0) = 0.3;
uniform float per_tree_hue : hint_range(0.0, 1.0) = 0.08;
uniform float per_tree_value : hint_range(0.0, 1.0) = 0.12;

group_uniforms Painterly;
uniform float painterly_bands : hint_range(1.0, 12.0) = 4.0;
uniform float painterly_softness : hint_range(0.0, 1.0) = 0.5;

group_uniforms Volume_and_Fluff;
uniform vec3 canopy_center = vec3(0.0, 1.2, 0.0);
uniform float spherical_amount : hint_range(0.0, 1.0) = 0.7;
uniform float upward_bias : hint_range(0.0, 1.0) = 0.25;
uniform float volume_inflate : hint_range(0.0, 0.5) = 0.08;
uniform float micro_fluff : hint_range(0.0, 0.6) = 0.18;
uniform float micro_scale = 5.5;
uniform float ao_strength : hint_range(0.0, 1.0) = 0.45;
uniform float ao_scale : hint_range(0.1, 4.0) = 0.9;

group_uniforms Sky_Ambient;
uniform float sky_ambient : hint_range(0.0, 2.0) = 0.55;
uniform float sky_tint_amount : hint_range(0.0, 1.0) = 0.18;
uniform float night_darken : hint_range(0.0, 1.0) = 0.55;
uniform vec3 sky_ambient_color : source_color = vec3(0.4, 0.6, 0.9);

group_uniforms NPR_Light;
uniform float terminator_position : hint_range(0.0, 1.0) = 0.48;
uniform float terminator_hardness : hint_range(0.0, 1.0) = 0.5;
uniform float terminator_width : hint_range(0.0, 0.5) = 0.14;
uniform vec3 sss_color : source_color = vec3(0.36, 0.5, 0.2);
uniform vec3 shadow_color : source_color = vec3(0.28, 0.36, 0.5);
uniform float shadow_transition : hint_range(0.0, 1.0) = 0.35;
uniform vec3 band_warm : source_color = vec3(0.95, 0.92, 0.55);
uniform float band_strength : hint_range(0.0, 1.0) = 0.5;
uniform float fluffy_floor : hint_range(0.0, 0.6) = 0.22;
uniform float light_tint_strength : hint_range(0.0, 1.0) = 0.5;

group_uniforms Backlight;
uniform vec4 backlight_color : source_color = vec4(0.45, 0.65, 0.15, 1.0);
uniform float backlight_strength : hint_range(0.0, 2.0) = 1.0;
uniform float transmit_strength : hint_range(0.0, 3.0) = 1.2;
uniform float transmit_power : hint_range(0.5, 8.0) = 2.5;

group_uniforms Rim;
uniform bool rim_enabled = true;
uniform vec4 rim_color : source_color = vec4(1.0, 1.0, 0.9, 1.0);
uniform float rim_strength : hint_range(0.0, 4.0) = 0.5;
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;

group_uniforms Wind;
uniform float wind_speed = 1.0;
uniform float wind_intensity = 0.1;
uniform float wind_weight = 1.0;
uniform float wind_falloff : hint_range(0.2, 4.0) = 1.4;

varying vec3 v_obj;
varying vec3 v_origin;
varying vec3 v_world;
varying vec3 v_sph;

float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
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
	for (int i = 0; i < 4; i++) {
		s += a * vnoise(p);
		p = p * 2.03 + vec3(19.1, 33.7, 7.3);
		a *= 0.5;
	}
	return s;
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

vec3 canopy_tint(float lit, float night) {
	float p = terminator_position;
	float w = max(terminator_width, 0.0001);
	float soft = mix(0.08, 0.002, terminator_hardness);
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
	vec3 local = VERTEX;
	v_obj = local;
	v_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	v_world = (MODEL_MATRIX * vec4(local, 1.0)).xyz;
	v_sph = normalize((MODELVIEW_MATRIX * vec4(local - canopy_center, 0.0)).xyz);

	VERTEX += normalize(NORMAL) * volume_inflate;

	float ph = hash13(v_origin * 0.7) * TAU;
	float t = TIME * wind_speed + ph;
	float w = pow(clamp(1.0 - UV.y, 0.0, 1.0), wind_falloff) * wind_weight;
	float sway = sin(t) + sin(t * 0.53) * 0.5;
	float gust = sin(t * 1.7 + v_world.x * 0.25 + v_world.z * 0.25);
	float flutter = sin(t * 6.0 + v_world.x * 1.7) * 0.4;
	vec3 wind_off = vec3(sway + flutter, gust * 0.3, sway * 0.7 + flutter * 0.6);
	VERTEX += wind_off * wind_intensity * w;
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV) * tint_color;
	float mask = texture(alpha_mask_texture, UV).r;

	float rnd = hash13(v_origin * 1.37);
	float rnd2 = fract(rnd * 7.13);
	vec3 varied = mix(tex.rgb, variation_color.rgb, rnd * variation_amount);
	vec3 col = apply_hue_shift(varied, hue_shift_amount + (rnd * 2.0 - 1.0) * per_tree_hue);
	col *= 1.0 + (rnd2 * 2.0 - 1.0) * per_tree_value;

	float hy = clamp((v_obj.y - canopy_center.y) * ao_scale + 0.5, 0.0, 1.0);
	float ao = mix(1.0 - ao_strength, 1.0, hy);
	col *= ao;

	col = painterly_posterize(col, painterly_bands, painterly_softness);

	float night = clamp(sky_night_strength + sky_deep_night_weight * 0.5, 0.0, 1.0);
	vec3 amb = mix(col, sky_ambient_color * sky_ambient, sky_tint_amount);
	col = mix(amb, amb * (1.0 - night_darken), night);

	ALBEDO = col;
	ALPHA = mask;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;

	vec3 n = normalize(NORMAL);
	vec3 up_view = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 puff = normalize(mix(n, v_sph, spherical_amount));
	puff = normalize(mix(puff, up_view, upward_bias));
	vec3 jitter = vec3(fbm(v_world * micro_scale + 3.1),
					fbm(v_world * micro_scale + 7.7),
					fbm(v_world * micro_scale + 11.3)) * 2.0 - 1.0;
	puff = normalize(puff + jitter * micro_fluff);
	NORMAL = puff;

	BACKLIGHT = backlight_color.rgb * backlight_strength * mask;

	if (rim_enabled) {
		float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
		EMISSION += rim_color.rgb * pow(1.0 - ndv, rim_power) * rim_strength * (1.0 - night * 0.7);
	}
}

void light() {
	vec3 N = normalize(NORMAL);
	vec3 L = normalize(LIGHT);
	float ndl = dot(N, L);
	float wrap = ndl * 0.5 + 0.5;
	float lit = max(wrap * ATTENUATION, fluffy_floor);
	float night = clamp(sky_night_strength + sky_deep_night_weight * 0.5, 0.0, 1.0);
	vec3 tint = canopy_tint(lit, night);
	float lum = dot(LIGHT_COLOR.rgb, vec3(0.299, 0.587, 0.114));
	vec3 li = mix(vec3(lum), LIGHT_COLOR.rgb, light_tint_strength);
	DIFFUSE_LIGHT += tint * li;

	float back = pow(clamp(dot(normalize(VIEW), -L), 0.0, 1.0), transmit_power);
	DIFFUSE_LIGHT += back * transmit_strength * backlight_color.rgb * LIGHT_COLOR.rgb * ATTENUATION;
}
