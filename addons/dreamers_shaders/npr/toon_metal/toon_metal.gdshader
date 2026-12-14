// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Characters/Bandit/Shaders/bandit_metal.gdshader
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

uniform float sky_light_k : hint_range(0.0, 1.0) = 0.7;
uniform vec3 base_color = vec3(0.86, 0.58, 0.19);
uniform vec3 shadow_color = vec3(0.357, 0.096, 0.085);
uniform vec3 highlight_color = vec3(0.59, 0.408, 0.181);
uniform vec3 rim_color = vec3(0.811, 0.305, 0.232);
uniform float shadow_ramp_end = 0.1203;
uniform float shadow_ramp_start = 0.1079;
uniform vec2 highlight_ramp = vec2(0.3237, 0.3983);
uniform vec2 sheen_ramp = vec2(0.2656, 1.0);
uniform float sheen_max = 0.6335;
uniform vec2 rim_ramp = vec2(0.6141, 0.9876);
uniform float spec_power = 24.0;

void fragment() {
	vec3 nw = toon_to_world(NORMAL, INV_VIEW_MATRIX);
	vec3 vw = toon_to_world(VIEW, INV_VIEW_MATRIX);
	vec3 n = toon_light_normal(nw, MODEL_MATRIX);
	vec3 v = toon_light_normal(vw, MODEL_MATRIX);
	vec3 irr = toon_irr(n, MODEL_MATRIX);
	float d = 0.6172 * bl_lum(irr);
	float s = use_scene_key ? anime_key_shadow(nw) : bl_ramp(d, shadow_ramp_end, shadow_ramp_start);
	vec3 r = reflect(-v, n);
	float spec = bl_lum(toon_irr(r, MODEL_MATRIX)) * pow(max(dot(r, normalize(key_dir)), 0.0), spec_power) + 0.3 * bl_lum(irr);
	float sheen = sheen_max * smoothstep(sheen_ramp.x, sheen_ramp.y, spec);
	vec3 col = base_color * (0.5 + irr);
	col = bl_multiply(col, SKY_SHADOW(shadow_color, sky_shadow_k), bl_sat(s + sheen * s));
	float h = smoothstep(highlight_ramp.x, highlight_ramp.y, spec);
	col = bl_screen(col, highlight_color, h);
	float facing = bl_layer_facing(NORMAL, VIEW, 0.5);
	col = bl_screen(col, rim_color, smoothstep(rim_ramp.x, rim_ramp.y, facing));
	ALBEDO = SKY_LIT(col * toon_scene_level(), sky_light_k);
}
