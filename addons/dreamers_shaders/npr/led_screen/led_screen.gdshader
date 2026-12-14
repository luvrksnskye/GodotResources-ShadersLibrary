// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Weapons/UKKO04/Shaders/ukko04_screen.gdshader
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
uniform float scene_key_irr = 0.45;
uniform bool use_sky_sun = false;
uniform bool sun_dir_points_to_light = false;
uniform float sky_sun_irr = 1.0;
group_uniforms;

float bl_lum(vec3 c) {
	return dot(c, BL_LUMA);
}

float bl_sat(float x) {
	return clamp(x, 0.0, 1.0);
}

vec3 toon_to_world(vec3 v_view, mat4 inv_view) {
	return normalize((inv_view * vec4(v_view, 0.0)).xyz);
}

vec3 toon_to_model(vec3 v_world, mat4 model) {
	return normalize(transpose(mat3(model)) * v_world);
}

vec2 toon_bl_uv(vec2 uv) {
	return vec2(uv.x, 1.0 - uv.y);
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

group_uniforms Face;
uniform sampler2D face_atlas : source_color, hint_default_black, filter_linear_mipmap, repeat_disable;
instance uniform float face_index = 32.0;
instance uniform float face_prev = 32.0;
instance uniform float face_blend = 1.0;
uniform float cell_inset = 0.005859375;
uniform bool use_uv2 = true;

group_uniforms LED;
uniform float pixel_size = 0.007;
uniform float pixel_gap = 0.5;
uniform float strength = 9.2;
uniform vec3 dark_color = vec3(0.0252, 0.0168, 0.0497);
uniform float day_level = 0.85;
uniform float night_level = 1.35;
uniform float scan = 0.12;
uniform float excite_boost = 1.2;
instance uniform float excite = 0.0;

group_uniforms Glow;
uniform float halo_radius = 0.012;
uniform float halo_amount = 0.16;
uniform float spark_width = 0.08;
uniform float spark_amount = 1.6;
uniform float twinkle_chance : hint_range(0.0, 0.02) = 0.004;
uniform float twinkle_amount = 0.8;

group_uniforms Mono_Color;

instance uniform float color_val = 1.0;
uniform vec3 mono_0 = vec3(1.0, 0.0003, 0.0572);
uniform vec3 mono_1 = vec3(1.0, 0.0, 0.4254);
uniform vec3 mono_2 = vec3(0.4889, 0.0642, 1.0);
uniform vec3 mono_3 = vec3(0.0006, 0.5712, 1.0);
uniform vec3 mono_4 = vec3(1.0, 1.0, 1.0);
group_uniforms;

vec3 mono_ramp(float x) {
	if (x < 0.1255) {
		return mono_0;
	}
	if (x < 0.27) {
		return mono_1;
	}
	if (x < 0.4195) {
		return mono_2;
	}
	if (x < 0.5382) {
		return mono_3;
	}
	return mono_4;
}

float led_mask(vec2 uv) {
	vec2 p = abs(mod(abs((uv - 0.5) / pixel_size), 1.0) - 0.5);
	float h = 0.5 * clamp(1.0 - pixel_gap, 0.0001, 1.0);
	return max(p.x, p.y) < h ? 1.0 : 0.0;
}

float led_hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.37, 289.11))) * 43758.5453);
}

vec2 face_uv(float index, vec2 uv) {
	float v = clamp(round(index), 1.0, 48.0);
	vec2 scale = vec2((1.0 - 2.0 * cell_inset) / 8.0, (1.0 - 2.0 * cell_inset) / 6.0);
	vec2 offset = vec2((mod(v - 1.0, 8.0) + cell_inset) / 8.0, (5.0 - floor((v - 1.0) / 8.0) + cell_inset) / 6.0);
	return toon_bl_uv(toon_bl_uv(uv) * scale + offset);
}

float face_lit(float index, vec2 uv) {
	return bl_lum(texture(face_atlas, face_uv(index, uv)).rgb);
}

float face_halo(float index, vec2 uv) {
	float h = 0.0;
	for (int i = 0; i < 6; i++) {
		float a = float(i) * TAU / 6.0;
		h += face_lit(index, uv + vec2(cos(a), sin(a)) * halo_radius);
	}
	return h / 6.0;
}

void fragment() {
	vec2 luv = toon_bl_uv(use_uv2 ? UV2 : UV);
	vec2 cell = floor((luv - 0.5) / pixel_size);
	float pick = led_hash(cell);
	float blend = clamp(face_blend, 0.0, 1.0);
	bool fresh = pick < blend;
	float shown = fresh ? face_index : face_prev;
	float lit = face_lit(shown, UV);
	float mask = led_mask(luv);
	float on = bl_sat(min(mask, lit));
	float front = blend < 1.0 ? (1.0 - smoothstep(0.0, spark_width, abs(pick - blend))) : 0.0;
	float either = max(face_lit(face_index, UV), face_lit(face_prev, UV));
	float spark = front * mask * step(0.2, either) * spark_amount;
	float twinkle = step(1.0 - twinkle_chance, led_hash(cell + floor(TIME * 7.0))) * on * twinkle_amount;
	float halo = face_halo(blend < 0.5 ? face_prev : face_index, UV) * (1.0 - on) * halo_amount;
	vec3 n = toon_light_normal(toon_to_world(NORMAL, INV_VIEW_MATRIX), MODEL_MATRIX);
	vec3 off_col = dark_color * toon_irr(n, MODEL_MATRIX);
	float level = mix(day_level, night_level, SKY_NIGHT) * (1.0 + excite * excite_boost);
	float shimmer = 1.0 - scan + scan * (0.5 + 0.5 * sin((use_uv2 ? UV2.y : UV.y) * 90.0 - TIME * 5.0));
	vec3 tone = mono_ramp(color_val) * strength * level;
	vec3 col = mix(off_col, tone * shimmer * (1.0 + twinkle), on);
	col += tone * halo;
	col += vec3(1.0) * spark * strength * 0.25 * level;
	ALBEDO = col;
}
