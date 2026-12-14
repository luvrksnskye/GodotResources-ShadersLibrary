// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/npr_daisy_sway.gdshader
shader_type spatial;
render_mode world_vertex_coords, cull_disabled, diffuse_toon, specular_disabled;

uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

group_uniforms Surface;
uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 albedo_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.5;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.9;

group_uniforms PetalGradient;
uniform vec4 stem_tint : source_color = vec4(0.72, 0.82, 0.55, 1.0);
uniform vec4 petal_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float petal_start_height : hint_range(0.0, 1.0) = 0.55;
uniform float gradient_softness : hint_range(0.01, 0.5) = 0.2;
uniform float gradient_curve : hint_range(0.1, 4.0) = 1.4;

group_uniforms BendMask;
uniform float plant_height : hint_range(0.05, 4.0) = 0.5;
uniform float bend_exponent : hint_range(0.5, 4.0) = 1.4;
uniform bool use_vertex_color_mask = false;

group_uniforms FlowerHead;
uniform float head_start_height : hint_range(0.0, 1.0) = 0.55;
uniform float head_nod_strength : hint_range(0.0, 1.0) = 0.12;
uniform float head_droop : hint_range(0.0, 0.5) = 0.05;

group_uniforms Wind;
uniform vec2 wind_direction = vec2(1.0, 0.35);
uniform float wind_strength : hint_range(0.0, 2.0) = 0.14;
uniform float wind_speed : hint_range(0.0, 10.0) = 1.7;
uniform float wind_wavelength : hint_range(0.5, 40.0) = 6.0;
uniform float gust_strength : hint_range(0.0, 2.0) = 0.22;
uniform float gust_speed : hint_range(0.0, 5.0) = 0.7;
uniform float gust_scale : hint_range(0.005, 1.0) = 0.12;

group_uniforms PetalFlutter;
uniform float flutter_strength : hint_range(0.0, 0.3) = 0.03;
uniform float flutter_speed : hint_range(0.0, 24.0) = 9.0;

group_uniforms Idle;
uniform float breath_strength : hint_range(0.0, 0.2) = 0.015;
uniform float breath_speed : hint_range(0.0, 6.0) = 1.1;

group_uniforms Water;
uniform float water_blend : hint_range(0.0, 1.0) = 0.0;
uniform bool auto_water_by_level = false;
uniform float water_level = 0.0;
uniform float water_level_softness : hint_range(0.05, 4.0) = 0.5;
uniform vec2 current_direction = vec2(0.6, 1.0);
uniform float current_strength : hint_range(0.0, 2.0) = 0.25;
uniform float current_speed : hint_range(0.0, 5.0) = 0.6;
uniform float water_wave_strength : hint_range(0.0, 1.5) = 0.14;
uniform float water_wave_speed : hint_range(0.0, 8.0) = 1.2;
uniform float water_height_lag : hint_range(0.0, 6.0) = 2.0;
uniform float water_bob_strength : hint_range(0.0, 1.0) = 0.04;

group_uniforms SkyTint;
uniform bool sky_tint_enabled = false;
uniform float sky_tint_strength : hint_range(0.0, 1.0) = 0.25;
uniform float sky_night_desaturation : hint_range(0.0, 1.0) = 0.4;

group_uniforms Stability;
uniform float length_preservation : hint_range(0.0, 1.0) = 0.5;
uniform float instance_variation : hint_range(0.0, 1.0) = 1.0;

varying float v_rel_height;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

vec2 safe_normalize2(vec2 v) {
	float len = length(v);
	if (len < 0.0001) {
		return vec2(1.0, 0.0);
	}
	return v / len;
}

void vertex() {
	vec3 world_origin = MODEL_MATRIX[3].xyz;
	vec3 base_pos = VERTEX;

	float rel_h = (base_pos.y - world_origin.y) / max(plant_height, 0.001);
	rel_h = clamp(rel_h, 0.0, 1.0);
	v_rel_height = rel_h;

	float bend_mask = pow(rel_h, bend_exponent);
	if (use_vertex_color_mask) {
		bend_mask *= COLOR.r;
	}

	float head_mask = smoothstep(head_start_height, 1.0, rel_h);

	float inst_seed = hash12(world_origin.xz * 7.31) * instance_variation;
	float inst_phase = inst_seed * TAU;

	vec2 wdir = safe_normalize2(wind_direction);
	float travel = dot(base_pos.xz, wdir) / max(wind_wavelength, 0.1);
	float wt = TIME * wind_speed + inst_phase;
	float sway = sin(wt - travel * TAU) * 0.6
			+ sin(wt * 0.53 + inst_phase * 1.7 - travel * TAU * 0.5) * 0.4;
	float gust = value_noise(base_pos.xz * gust_scale - wdir * TIME * gust_speed) * 2.0 - 1.0;

	vec2 stem_offset = wdir * (sway * wind_strength + gust * gust_strength) * bend_mask;
	vec2 head_offset = wdir * sway * head_nod_strength * head_mask;
	vec2 wind_offset = stem_offset + head_offset;
	float head_dip = head_droop * head_mask * (0.5 + 0.5 * sway);

	float wblend = water_blend;
	if (auto_water_by_level) {
		float submersion = smoothstep(0.0, max(water_level_softness, 0.001),
				water_level - world_origin.y);
		wblend = max(wblend, submersion);
	}

	vec2 cdir = safe_normalize2(current_direction);
	vec2 cperp = vec2(-cdir.y, cdir.x);
	float lag = rel_h * water_height_lag;
	float aqt = TIME * water_wave_speed + inst_phase;
	float aq_sway = sin(aqt - lag) * 0.7 + sin(aqt * 0.41 + 1.7 - lag * 0.6) * 0.3;
	float push_pulse = 0.6 + 0.4 * sin(TIME * current_speed + inst_phase);
	vec2 water_offset = (cdir * current_strength * push_pulse
			+ cperp * aq_sway * water_wave_strength) * bend_mask;
	float water_bob = sin(aqt * 0.8 + rel_h * 2.0) * water_bob_strength * bend_mask;

	vec2 offset_xz = mix(wind_offset, water_offset, wblend);
	float offset_y = mix(-head_dip, water_bob, wblend);

	offset_y += sin(TIME * breath_speed + inst_phase) * breath_strength * head_mask;

	float vertex_seed = hash12(base_pos.xz * 13.7 + vec2(base_pos.y * 5.3, inst_seed));
	float flutter_amp = flutter_strength * mix(1.0, 0.35, wblend);
	float flutter = sin(TIME * flutter_speed + vertex_seed * TAU + base_pos.y * 3.0)
			* flutter_amp * head_mask;

	float dip = dot(offset_xz, offset_xz) * 0.5 * length_preservation
			/ max(plant_height, 0.001);

	VERTEX.x += offset_xz.x;
	VERTEX.z += offset_xz.y;
	VERTEX.y += offset_y - dip;
	VERTEX += NORMAL * flutter;
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV) * albedo_tint;

	float split = smoothstep(petal_start_height - gradient_softness,
			petal_start_height + gradient_softness, v_rel_height);
	split = pow(split, gradient_curve);
	vec3 grad_tint = mix(stem_tint.rgb, petal_tint.rgb, split);

	vec3 base_rgb = tex.rgb * grad_tint;

	if (sky_tint_enabled) {
		base_rgb = mix(base_rgb, base_rgb * sky_horizon_color.rgb, sky_tint_strength);
		float lum = dot(base_rgb, vec3(0.299, 0.587, 0.114));
		base_rgb = mix(base_rgb, vec3(lum), sky_night_strength * sky_night_desaturation);
	}

	ALBEDO = base_rgb;
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;
	ROUGHNESS = roughness_value;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}
