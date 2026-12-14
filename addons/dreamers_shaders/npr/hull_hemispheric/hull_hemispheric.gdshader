// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Ark/Shaders/ark_hull.gdshader
// Technique learned from The Godot Shaders Bible by Fabrizio Espindola (Jettelly), https://jettelly.com/store/the-godot-shaders-bible
shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;

#include "res://addons/dreamers_shaders/core/includes/space_light.gdshaderinc"

uniform vec4 sky_mid_color : source_color = vec4(0.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D ao_tex : hint_default_white, filter_linear_mipmap;
uniform int mode : hint_range(0, 1) = 1;
uniform float hull_gain = 0.55;
uniform float accent_wrap = 0.35;
uniform float accent_rim = 1.4;

group_uniforms Hemisphere;
uniform vec3 hemi_axis = vec3(0.0, -1.0, 0.0);
uniform float hemi_sky = 0.68;
uniform float hemi_planet = 0.75;
uniform float hemi_amount = 1.0;

group_uniforms Toon;
uniform vec3 shadow_tint : source_color = vec3(0.55, 0.58, 0.68);
uniform vec3 mid_tint : source_color = vec3(0.86, 0.88, 0.93);
uniform float lit_gain = 2.2;
uniform float shadow_gain = 0.15;
uniform float spec_gain = 1.2;
uniform float spec_size = 0.9;
uniform vec3 rim_color : source_color = vec3(0.85, 0.9, 1.0);
uniform float rim_amount = 0.25;
uniform float matcap = 0.0;
uniform vec3 matcap_tint : source_color = vec3(1.0);
uniform float ao_strength = 0.7;

group_uniforms WhiteBase;
uniform vec3 wb_ao_mid : source_color = vec3(0.418, 0.402, 0.563);
uniform vec3 wb_edge : source_color = vec3(0.565, 0.563, 0.753);
uniform vec3 wb_cavity : source_color = vec3(0.03, 0.065, 0.191);
uniform float wb_key = 0.75;
uniform float wb_fill = 0.25;
uniform float wb_floor = 0.2;
uniform float wb_glow = 0.1;
uniform float wb_top = 0.9;
uniform vec3 wb_light : source_color = vec3(1.0, 0.92, 0.95);

varying float v_ao_near;
varying float v_ao_far;
varying vec3 v_wb_ramp;

vec3 wb_ao_ramp(float a) {
	vec3 c = mix(vec3(0.0), wb_ao_mid, smoothstep(0.0, 0.247, a));
	return mix(c, vec3(1.0), smoothstep(0.247, 0.473, a));
}

float matcap_ramp(float x) {
	float v = mix(0.03, 0.12, smoothstep(0.0, 0.3, x));
	v = mix(v, 0.2, smoothstep(0.3, 0.48, x));
	v = mix(v, 1.6, smoothstep(0.48, 0.52, x));
	v = mix(v, 0.1, smoothstep(0.58, 0.62, x));
	v = mix(v, 0.28, smoothstep(0.62, 0.8, x));
	v = mix(v, 0.75, smoothstep(0.8, 0.92, x));
	return mix(v, 0.35, smoothstep(0.92, 1.0, x));
}

void fragment() {
	vec3 base = texture(albedo_tex, UV).rgb;
	vec2 ao = texture(ao_tex, UV).rg;
	v_ao_near = ao.r;
	v_ao_far = ao.g;
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	if (mode == 0) {
		vec3 ramp = wb_ao_ramp(ao.r);
		v_wb_ramp = ramp;
		float peak = max(max(ramp.r, ramp.g), max(ramp.b, 0.001));
		vec3 hue = ramp / peak;
		float fres = pow(1.0 - facing, 5.0) * 0.96 + 0.04;
		float edge = smoothstep(0.178, 0.476, fres);
		vec3 edge_mul = mix(vec3(1.0), wb_edge, edge);
		vec3 cav = mix(wb_cavity, vec3(1.0), smoothstep(0.143, 1.0, ao.r));
		ALBEDO = base * hue * edge_mul * cav;
		EMISSION = ALBEDO * wb_light * (wb_floor + ramp.b * wb_glow) * hull_gain;
	} else {
		ALBEDO = base * mix(1.0, ao.g, ao_strength);
		float rim = smoothstep(0.74, 0.78, 1.0 - facing);
		EMISSION = rim_color * rim * rim_amount * 0.75 * hull_gain;
	}
	ROUGHNESS = 0.4;
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float hemi = dot(wn, normalize(hemi_axis)) * 0.5 + 0.5;
	vec3 away = space_linear(sky_mid_color.rgb) * hemi_sky;
	vec3 toward = space_linear(sky_horizon_color.rgb) * hemi_planet;
	EMISSION += ALBEDO * mix(away, toward, hemi) * hemi_amount * mix(1.0, ao.g, 0.85);
}

void light() {
	if (!LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * max(dot(NORMAL, LIGHT), 0.0) / PI;
	} else if (SPECULAR_AMOUNT < 0.75) {
		float ndl = dot(NORMAL, LIGHT);
		float wrap = clamp((ndl + accent_wrap) / (1.0 + accent_wrap), 0.0, 1.0);
		float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * smoothstep(-0.3, 0.4, ndl);
		vec3 c = LIGHT_COLOR / PI;
		DIFFUSE_LIGHT += c * wrap * wrap * 0.55 * hull_gain;
		SPECULAR_LIGHT += c * edge * accent_rim * hull_gain;
	} else {
		float ndl = max(dot(NORMAL, LIGHT), 0.0);
		vec3 key = LIGHT_COLOR / PI;
		vec3 hv = normalize(VIEW + LIGHT);
		float spec = pow(max(dot(NORMAL, hv), 0.0), 48.0) * ATTENUATION;
		if (mode == 0) {
			float b = v_wb_ramp.b * (wb_fill + wb_key * ndl * ATTENUATION) + spec * 0.6;
			float v = clamp(wb_floor + b, wb_floor, wb_top) - wb_floor;
			DIFFUSE_LIGHT += key * wb_light * v * hull_gain;
		} else {
			float lum = ndl * ATTENUATION * (0.4 + 0.6 * v_ao_far);
			float s1 = smoothstep(0.05, 0.2, lum);
			float s2 = smoothstep(0.28, 0.55, lum);
			vec3 band = mix(mix(shadow_tint * shadow_gain, mid_tint, s1), vec3(lit_gain), s2);
			float mc = matcap_ramp(NORMAL.y * 0.5 + 0.5 + NORMAL.x * 0.15);
			vec3 metal = vec3(mc) * matcap_tint * 3.0 * (0.35 + 0.65 * s1);
			float sband = smoothstep(spec_size, spec_size + 0.04, spec);
			vec3 tone = mix(band, metal, matcap);
			DIFFUSE_LIGHT += key * tone * hull_gain;
			SPECULAR_LIGHT += key * mix(ALBEDO, vec3(1.0), 0.5) * sband * spec_gain * hull_gain;
		}
	}
}
