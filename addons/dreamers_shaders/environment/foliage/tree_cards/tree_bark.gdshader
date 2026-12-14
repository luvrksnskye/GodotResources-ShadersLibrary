// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/tree_bark.gdshader
shader_type spatial;
render_mode cull_back, specular_disabled;

#include "res://addons/dreamers_shaders/core/includes/cloud_shadow.gdshaderinc"
#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_phase_weights = vec4(0.0, 1.0, 0.0, 0.0);

group_uniforms Bark;
uniform sampler2D bark_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 bark_tint : source_color = vec4(1.0, 0.96, 0.97, 1.0);
uniform float bark_brightness : hint_range(0.5, 2.0) = 1.0;
uniform float bark_contrast : hint_range(0.0, 1.5) = 1.0;
uniform float crown_dark : hint_range(0.0, 1.0) = 0.25;
uniform float crown_start = 9.0;
uniform float crown_fade = 8.0;
uniform float hue_variation : hint_range(0.0, 0.3) = 0.05;
uniform float value_variation : hint_range(0.0, 0.5) = 0.12;

group_uniforms Light;
uniform float terminator_position : hint_range(0.0, 1.0) = 0.45;
uniform float terminator_softness : hint_range(0.0, 0.5) = 0.28;
uniform vec4 shade_color : source_color = vec4(0.62, 0.48, 0.66, 1.0);
uniform float shade_lift : hint_range(0.0, 1.0) = 0.2;
uniform float sky_response : hint_range(0.0, 1.0) = 0.8;
uniform float sky_ambient : hint_range(0.0, 1.0) = 0.25;
uniform float night_darken : hint_range(0.0, 1.0) = 0.35;
uniform float golden_warmth : hint_range(0.0, 2.0) = 0.3;
uniform float rim : hint_range(0.0, 2.0) = 0.25;

varying vec3 v_obj;
varying vec3 v_world;
varying float v_tree;

void vertex() {
	v_obj = VERTEX;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 o = MODEL_MATRIX[3].xyz;
	v_tree = fract(sin(dot(o, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void fragment() {
	vec3 col = texture(bark_tex, UV).rgb * bark_tint.rgb;
	col = max((col - 0.15) * bark_contrast + 0.15, vec3(0.0));
	col *= bark_brightness;
	col *= 1.0 + (v_tree - 0.5) * 2.0 * value_variation;
	col = mix(col, col.gbr, (v_tree - 0.5) * hue_variation);
	col *= mix(1.0, 1.0 - crown_dark, smoothstep(crown_start, crown_start + crown_fade, v_obj.y));
	col = SKY_LIT(col, sky_response);
	vec3 sky_tint = sky_top_color.rgb / max(max(sky_top_color.r, sky_top_color.g), max(sky_top_color.b, 0.001));
	col *= mix(vec3(1.0), sky_tint, sky_ambient);
	col *= mix(1.0, 1.0 - night_darken, SKY_NIGHT);
	ALBEDO = apply_cloud_shadow(col, v_world);
	float ndv = clamp(dot(normalize(NORMAL), normalize(-VERTEX)), 0.0, 1.0);
	EMISSION = sky_top_color.rgb * pow(1.0 - ndv, 3.0) * rim * clamp(sky_phase_weights.y, 0.0, 1.0) * 0.3;
	ROUGHNESS = 1.0;
}

void light() {
	float att = LIGHT_IS_DIRECTIONAL ? ATTENUATION : 1.0;
	float lit = (dot(NORMAL, LIGHT) * 0.5 + 0.5) * att;
	float soft = max(terminator_softness, 0.002);
	float la = smoothstep(terminator_position - soft, terminator_position + soft, lit);
	vec3 sh = SKY_SHADOW(mix(shade_color.rgb, vec3(1.0), shade_lift), 1.0);
	float lum = dot(LIGHT_COLOR, vec3(0.299, 0.587, 0.114));
	vec3 li = mix(vec3(lum), LIGHT_COLOR, 0.5) / PI;
	vec3 d = mix(sh, vec3(1.0), la) * li;
	if (LIGHT_IS_DIRECTIONAL) {
		float golden = sky_phase_weights.x + sky_phase_weights.z;
		d += LIGHT_COLOR / PI * golden * (1.0 - smoothstep(0.15, 0.75, LIGHT.y)) * la * golden_warmth;
		DIFFUSE_LIGHT += d;
	} else {
		DIFFUSE_LIGHT += d * ATTENUATION;
	}
}
