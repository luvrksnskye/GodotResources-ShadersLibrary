// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/tree_foliage.gdshaderinc
#ifndef TREE_FOLIAGE_INC
#define TREE_FOLIAGE_INC
#include "res://addons/dreamers_shaders/core/includes/cloud_shadow.gdshaderinc"
#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_phase_weights = vec4(0.0, 1.0, 0.0, 0.0);

group_uniforms Leaves;
uniform sampler2D leaf_mask : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec4 leaf_light : source_color = vec4(0.98, 0.66, 0.66, 1.0);
uniform vec4 leaf_dark : source_color = vec4(0.66, 0.32, 0.44, 1.0);
uniform float crown_height = 35.0;
uniform float crown_radius = 23.0;
uniform float height_gradient : hint_range(0.0, 1.0) = 0.45;
uniform float card_variation : hint_range(0.0, 0.5) = 0.14;
uniform float inner_shade : hint_range(0.0, 1.0) = 0.85;
uniform float depth_darken : hint_range(0.0, 1.0) = 0.35;

group_uniforms Light;
uniform float receive_shadow : hint_range(0.0, 1.0) = 0.45;
uniform float terminator_position : hint_range(0.0, 1.0) = 0.48;
uniform float terminator_softness : hint_range(0.0, 0.5) = 0.24;
uniform vec4 shade_color : source_color = vec4(0.78, 0.5, 0.8, 1.0);
uniform float shade_lift : hint_range(0.0, 1.0) = 0.12;
uniform vec4 transmit_color : source_color = vec4(1.0, 0.82, 0.74, 1.0);
uniform float transmit_strength : hint_range(0.0, 3.0) = 0.5;
uniform float transmit_power : hint_range(0.5, 8.0) = 3.0;
uniform float sky_response : hint_range(0.0, 1.0) = 0.8;
uniform float sky_ambient : hint_range(0.0, 1.0) = 0.25;
uniform float night_darken : hint_range(0.0, 1.0) = 0.35;
uniform float golden_bathe : hint_range(0.0, 3.0) = 0.3;
uniform float golden_backlight : hint_range(0.0, 4.0) = 0.5;

group_uniforms Wind;
uniform vec2 wind_direction = vec2(1.0, 0.35);
uniform float wind_strength : hint_range(0.0, 4.0) = 0.6;
uniform float wind_speed : hint_range(0.0, 4.0) = 0.4;
uniform float wind_scale = 0.03;
uniform bool use_wind_texture = false;
uniform sampler2D wind_noise : filter_linear, repeat_enable, hint_default_black;
uniform float wind_lean : hint_range(0.0, 1.0) = 0.35;
uniform float flutter_speed : hint_range(0.0, 10.0) = 3.2;
group_uniforms;

#ifdef TREE_CARDS
uniform vec3 sky_moon_dir = vec3(-0.4, -0.7, 0.6);

group_uniforms Cards;
uniform float alpha_cut : hint_range(0.0, 1.0) = 0.5;
uniform float billboard : hint_range(0.0, 1.0) = 1.0;
uniform float card_roll : hint_range(0.0, 1.0) = 1.0;
uniform float card_scale : hint_range(0.2, 3.0) = 1.0;
uniform float card_size_norm = 12.0;
uniform float distance_grow : hint_range(0.0, 2.0) = 0.5;
uniform float distance_grow_start = 25.0;
uniform float distance_grow_range = 150.0;
uniform float far_keep : hint_range(0.0, 1.0) = 0.3;
uniform float edge_fade_start : hint_range(0.0, 1.0) = 0.1;
uniform float edge_fade_end : hint_range(0.0, 1.0) = 0.32;
uniform float flutter : hint_range(0.0, 1.0) = 0.15;
uniform float rim : hint_range(0.0, 2.0) = 0.3;
uniform vec4 moon_rim_color : source_color = vec4(0.62, 0.86, 1.0, 1.0);
uniform float moon_rim : hint_range(0.0, 1.0) = 0.2;
group_uniforms;

vec3 foliage_card(vec3 center, vec3 normal, vec2 uv, float rand, float size01, mat4 model, mat4 main_inv_view) {
	vec2 c = (uv - 0.5) * size01 * card_size_norm * card_scale;
	float ang = rand * TAU * card_roll;
	c = mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * c;
	vec3 n = normalize(normal);
	vec3 t = normalize(cross(abs(n.y) < 0.95 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0), n));
	vec3 fixed_off = t * c.x + cross(n, t) * c.y;
	mat3 to_local = inverse(mat3(model));
	vec3 bb_off = normalize(to_local * main_inv_view[0].xyz) * c.x + normalize(to_local * main_inv_view[1].xyz) * c.y;
	float dist = length((model * vec4(center, 1.0)).xyz - main_inv_view[3].xyz);
	float grow = 1.0 + distance_grow * clamp((dist - distance_grow_start) / max(distance_grow_range, 0.01), 0.0, 1.0);
	return center + mix(fixed_off, bb_off, billboard) * grow;
}

vec3 foliage_emission(vec3 view_normal, mat4 inv_view, vec3 cam, vec3 world, float depth) {
	vec3 nw = normalize((inv_view * vec4(view_normal, 0.0)).xyz);
	vec3 vw = normalize(cam - world);
	float ndv = clamp(dot(nw, vw), 0.0, 1.0);
	float day = clamp(sky_phase_weights.y, 0.0, 1.0);
	float outer = 1.0 - smoothstep(0.0, 0.6, depth);
	vec3 e = sky_top_color.rgb * pow(1.0 - ndv, 3.0) * rim * day * 0.5 * outer;
	float facing_moon = clamp(dot(normalize(sky_moon_dir + vec3(0.0, 0.0001, 0.0)), -vw) * 0.5 + 0.5, 0.0, 1.0);
	e += moon_rim_color.rgb * pow(1.0 - ndv, 2.5) * moon_rim * SKY_NIGHT * mix(0.5, 1.0, facing_moon) * outer;
	return e;
}
#endif

varying float v_rand;
varying float v_h;
varying float v_radial;
varying float v_depth;
varying vec3 v_world;

float leaf_gust(vec2 p, vec2 wd) {
	if (use_wind_texture) {
		return texture(wind_noise, p * wind_scale + TIME * wind_speed * wd * 0.05).r * 2.0 - 1.0;
	}
	return sin(TIME * wind_speed * 1.7 + dot(p, wd) * 0.08) * 0.6 + sin(TIME * wind_speed * 2.9 + dot(p, vec2(-wd.y, wd.x)) * 0.05) * 0.4;
}

vec3 foliage_sway(vec3 local, vec3 normal, vec2 uv, mat4 model, float rand, float h, float radial, float flutter_amount) {
	vec3 root = model[3].xyz;
	vec2 wd = normalize(wind_direction + vec2(0.0001));
	float gust = leaf_gust(root.xz + local.xz * 0.2, wd) + sin(TIME * wind_speed * 3.1 + rand * TAU) * 0.25 + wind_lean;
	float reach = radial * radial * (0.35 + 0.65 * h);
	vec3 wl = inverse(mat3(model)) * vec3(wd.x, 0.0, wd.y);
	vec3 p = local + normalize(wl + vec3(0.0001)) * gust * wind_strength * reach;
	float phase = rand * 31.0 + uv.x * 1.7 + uv.y * 2.3;
	return p + normal * sin(TIME * flutter_speed * (0.8 + rand * 0.6) + phase) * flutter_amount * (0.3 + 0.7 * radial);
}

vec3 foliage_albedo(float h, float rand, float depth, vec3 world, float pattern) {
	vec3 col = mix(leaf_dark.rgb, leaf_light.rgb, mix(1.0 - height_gradient, 1.0, h));
	col *= 1.0 + (rand - 0.5) * 2.0 * card_variation;
	col *= pattern;
	col = mix(col, col * mix(vec3(1.0), shade_color.rgb, 0.6) * (1.0 - depth_darken), smoothstep(0.0, 1.0, depth) * inner_shade);
	col = SKY_LIT(col, sky_response);
	vec3 sky_tint = sky_top_color.rgb / max(max(sky_top_color.r, sky_top_color.g), max(sky_top_color.b, 0.001));
	col *= mix(vec3(1.0), sky_tint, sky_ambient);
	col *= mix(1.0, 1.0 - night_darken, SKY_NIGHT);
	return apply_cloud_shadow(col, world);
}

void light() {
	float att = LIGHT_IS_DIRECTIONAL ? mix(1.0, ATTENUATION, receive_shadow) : 1.0;
	float lit = (dot(NORMAL, LIGHT) * 0.5 + 0.5) * att;
	float soft = max(terminator_softness, 0.002);
	float la = smoothstep(terminator_position - soft, terminator_position + soft, lit);
	vec3 sh = mix(shade_color.rgb, vec3(1.0), shade_lift);
	sh = SKY_SHADOW(sh, 1.0);
	vec3 tint = mix(sh, vec3(1.0), la);
	float lum = dot(LIGHT_COLOR, vec3(0.299, 0.587, 0.114));
	vec3 li = mix(vec3(lum), LIGHT_COLOR, 0.5) / PI;
	vec3 d = tint * li;
	float back = pow(clamp(dot(VIEW, -LIGHT), 0.0, 1.0), transmit_power);
	d += back * transmit_strength * transmit_color.rgb * li * att;
	if (LIGHT_IS_DIRECTIONAL) {
		float golden = sky_phase_weights.x + sky_phase_weights.z;
		float low_sun = 1.0 - smoothstep(0.15, 0.75, LIGHT.y);
		vec3 sun_col = LIGHT_COLOR / PI;
		d += sun_col * golden * low_sun * att * (golden_bathe * la + golden_backlight * pow(clamp(dot(VIEW, -LIGHT), 0.0, 1.0), 2.0));
		DIFFUSE_LIGHT += d;
	} else {
		DIFFUSE_LIGHT += d * ATTENUATION;
	}
}
#endif
