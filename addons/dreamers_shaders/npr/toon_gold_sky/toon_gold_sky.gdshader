// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Characters/Bandit/Shaders/bandit_bell.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

const vec3 BL_LUMA = vec3(0.2126, 0.7152, 0.0722);

uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);
uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);

group_uniforms Light_Rig;
uniform float irr_scale = 1.0;
uniform vec3 sh_a0 = vec3(0.29424, 0.35721, 0.51568);
uniform vec3 sh_a1x = vec3(-0.01552, -0.02004, -0.02992);
uniform vec3 sh_a1y = vec3(0.43453, 0.52802, 0.76311);
uniform vec3 sh_a1z = vec3(-0.04453, -0.05429, -0.07744);
uniform vec3 key_dir = vec3(-0.286, 0.648, -0.706);
uniform vec3 key_color = vec3(1.0, 0.8546, 0.7);
uniform float key_irr = 0.335;
uniform vec3 fill_dir = vec3(0.900, 0.410, -0.148);
uniform vec3 fill_color = vec3(0.0, 0.0972, 1.0);
uniform float fill_irr = 0.382;
uniform bool light_follows_model = true;
uniform vec3 toon_key_dir = vec3(-0.4, 0.75, 0.55);
uniform vec4 toon_key_color : source_color = vec4(1.0, 0.96, 0.92, 1.0);
uniform bool use_scene_key = false;
uniform bool use_scene_level = true;
uniform float scene_key_irr = 0.45;
uniform bool use_sky_sun = false;
uniform bool sun_dir_points_to_light = false;
uniform float sky_sun_irr = 1.0;

group_uniforms Face_Shadow;
uniform float sky_shadow_k : hint_range(0.0, 1.0) = 0.85;

group_uniforms Key_Shadow;
uniform float key_shadow_bias = 0.0;
uniform float key_shadow_softness = 0.04;
group_uniforms;

float bl_lum(vec3 c) {
	return dot(c, BL_LUMA);
}

float bl_sat(float x) {
	return clamp(x, 0.0, 1.0);
}

vec3 bl_multiply(vec3 a, vec3 b, float f) {
	f = bl_sat(f);
	return a * (1.0 - f + f * b);
}

vec3 bl_screen(vec3 a, vec3 b, float f) {
	f = bl_sat(f);
	return 1.0 - (1.0 - f + f * (1.0 - b)) * (1.0 - a);
}

float bl_ramp(float x, float p0, float p1) {
	return bl_sat((x - p0) / (p1 - p0));
}

float bl_layer_facing(vec3 n, vec3 v, float blend) {
	float x = abs(dot(n, v));
	if (abs(blend - 0.5) > 0.00001) {
		float e = blend < 0.5 ? 2.0 * blend : 0.5 / (1.0 - blend);
		x = pow(x, e);
	}
	return 1.0 - x;
}

vec3 toon_to_world(vec3 v_view, mat4 inv_view) {
	return normalize((inv_view * vec4(v_view, 0.0)).xyz);
}

vec3 toon_to_model(vec3 v_world, mat4 model) {
	return normalize(transpose(mat3(model)) * v_world);
}

float toon_scene_level() {
	return use_scene_level ? clamp(toon_key_color.a, 0.05, 1.0) : 1.0;
}

vec3 toon_light_normal(vec3 n_world, mat4 model) {
	return light_follows_model ? toon_to_model(n_world, model) : n_world;
}

vec3 toon_irr(vec3 n, mat4 model) {
	vec3 kd = normalize(key_dir);
	vec3 kc = key_color * key_irr;
	if (use_sky_sun) {
		vec3 d = normalize(sky_sun_dir);
		if (!sun_dir_points_to_light) {
			d = -d;
		}
		kd = light_follows_model ? toon_to_model(d, model) : d;
		kc = sky_sun_color.rgb * sky_sun_irr;
	}
	if (use_scene_key) {
		vec3 d = normalize(toon_key_dir);
		kd = light_follows_model ? toon_to_model(d, model) : d;
		kc = toon_key_color.rgb * scene_key_irr;
	}
	vec3 e = max(sh_a0 + sh_a1x * n.x + sh_a1y * n.y + sh_a1z * n.z, vec3(0.0));
	e += kc * max(dot(n, kd), 0.0);
	e += fill_color * fill_irr * max(dot(n, normalize(fill_dir)), 0.0);
	return e * irr_scale;
}

vec3 anime_key_world() {
	return normalize(toon_key_dir);
}

float anime_key_shadow(vec3 n_world) {
	float nl = dot(n_world, anime_key_world());
	return 1.0 - smoothstep(key_shadow_bias - key_shadow_softness, key_shadow_bias + key_shadow_softness, nl);
}

uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform vec3 sky_moon_dir = vec3(-0.4, -0.7, 0.6);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

uniform float sky_light_k : hint_range(0.0, 1.0) = 0.7;
uniform float night_hue_k : hint_range(0.0, 1.0) = 0.3;
uniform vec3 base_color = vec3(0.86, 0.58, 0.19);
uniform vec3 shadow_color = vec3(0.357, 0.096, 0.085);
uniform vec3 highlight_color = vec3(0.59, 0.408, 0.181);
uniform vec3 rim_color = vec3(0.811, 0.305, 0.232);

group_uniforms Gold;
uniform vec3 gold_light : source_color = vec3(1.0, 0.84, 0.42);
uniform vec3 shine_color : source_color = vec3(1.0, 0.97, 0.86);
uniform float lit_edge : hint_range(-1.0, 1.0) = 0.3;
uniform float lit_soft : hint_range(0.0, 0.5) = 0.04;

group_uniforms Reflection;
uniform float reflect_k : hint_range(0.0, 1.0) = 0.6;
uniform float sky_hue_k : hint_range(0.0, 1.0) = 0.3;
uniform float env_gain : hint_range(0.5, 3.0) = 1.5;
uniform float horizon_y : hint_range(-0.5, 0.5) = -0.08;
uniform float band_width : hint_range(0.0, 0.5) = 0.08;
uniform float band_soft : hint_range(0.001, 0.2) = 0.02;
uniform float ground_k : hint_range(0.0, 1.0) = 0.6;
uniform float fresnel_k : hint_range(0.0, 1.0) = 0.5;

group_uniforms Highlight;
uniform float spot_size : hint_range(0.5, 1.0) = 0.9;
uniform float spot_soft : hint_range(0.001, 0.1) = 0.015;
uniform float glint_size : hint_range(0.9, 1.0) = 0.992;
uniform float glint_k : hint_range(0.0, 2.0) = 1.0;
uniform vec2 rim_ramp = vec2(0.62, 0.95);
uniform float rim_k : hint_range(0.0, 1.0) = 0.55;
group_uniforms;

vec3 bell_sky(vec3 r) {
	vec3 hor = sky_horizon_color.rgb;
	vec3 sky = mix(hor, sky_top_color.rgb, smoothstep(horizon_y + band_width, 0.75, r.y));
	float up = smoothstep(horizon_y - band_soft, horizon_y + band_soft, r.y);
	float line = up * (1.0 - smoothstep(horizon_y + band_width - band_soft, horizon_y + band_width + band_soft, r.y));
	sky = mix(sky, hor * 1.2 + 0.08, line);
	vec3 ground = (shadow_color * 0.9 + base_color * 0.25) * ground_k;
	return mix(ground, sky, up);
}

void fragment() {
	vec3 nw = toon_to_world(NORMAL, INV_VIEW_MATRIX);
	vec3 vw = toon_to_world(VIEW, INV_VIEW_MATRIX);
	vec3 n = toon_light_normal(nw, MODEL_MATRIX);
	vec3 irr = toon_irr(n, MODEL_MATRIX);
	vec3 key = anime_key_world();
	float s = use_scene_key ? anime_key_shadow(nw) : bl_ramp(0.6172 * bl_lum(irr), 0.1203, 0.1079);
	vec3 body = base_color * (0.5 + irr);
	body = mix(body, mix(body, gold_light, 0.7), smoothstep(lit_edge - lit_soft, lit_edge + lit_soft, dot(nw, key)));
	body = bl_multiply(body, SKY_SHADOW(shadow_color, sky_shadow_k), s);
	vec3 r = reflect(-vw, nw);
	float fres = pow(1.0 - clamp(abs(dot(nw, vw)), 0.0, 1.0), 3.0);
	vec3 sky = bell_sky(r);
	vec3 env = mix(gold_light * bl_lum(sky) * env_gain, sky * gold_light * 1.15, sky_hue_k);
	env = mix(env, sky, fres * fresnel_k * 0.5);
	vec3 col = mix(body, body * 0.45 + env * mix(1.0, 0.55, s), reflect_k);
	col = bl_screen(col, highlight_color, 0.25 * (1.0 - s));
	float spot = smoothstep(spot_size - spot_soft, spot_size + spot_soft, dot(r, key)) * (1.0 - s);
	col = mix(col, shine_color, spot);
	float day = 1.0 - sky_night_strength;
	float sun = smoothstep(glint_size, glint_size + 0.004, dot(r, normalize(sky_sun_dir))) * day;
	float moon = smoothstep(glint_size, glint_size + 0.004, dot(r, normalize(sky_moon_dir))) * sky_night_strength;
	col += (sky_sun_color.rgb * sun + vec3(0.75, 0.85, 1.0) * moon) * glint_k;
	float facing = bl_layer_facing(NORMAL, VIEW, 0.5);
	col = bl_screen(col, mix(rim_color, gold_light, 0.6), smoothstep(rim_ramp.x, rim_ramp.y, facing) * rim_k);
	col *= toon_scene_level();
	vec3 dim = col * mix(1.0, bl_lum(sky_light_tint.rgb) * 1.25, sky_light_k);
	ALBEDO = mix(dim, SKY_LIT(col, sky_light_k), night_hue_k);
}
