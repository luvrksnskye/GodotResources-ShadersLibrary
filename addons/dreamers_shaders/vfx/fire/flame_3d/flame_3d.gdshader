// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_flame3d.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never, blend_mix;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.05;

uniform int mode : hint_range(0, 2) = 0;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D flame_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 deep : source_color = vec4(0.85, 0.21, 0.62, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.31, 0.545, 1.0);
uniform vec4 warm : source_color = vec4(1.0, 0.56, 0.28, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.95, 0.82, 1.0);
uniform vec3 bands = vec3(0.16, 0.38, 0.66);
uniform float softness = 0.07;
uniform float rim = 0.55;
uniform float wobble = 0.12;
uniform float lick = 0.18;
uniform float fps = 30.0;
uniform float scroll = 1.5;
uniform float burn = 1.0;
uniform float glow = 4.2;
uniform float edge_glow = 1.7;
uniform float flare = 2.6;
uniform float heat_bias = 0.0;

instance uniform float progress = -1.0;
instance uniform float seed = 0.0;

varying float v_life;
varying float v_seed;
varying float v_h;

void vertex() {
	v_life = progress >= 0.0 ? progress : INSTANCE_CUSTOM.y;
	v_seed = fract(seed + float(INSTANCE_ID) * 0.6180339) * 10.0;
	float t = floor(TIME * fps) / fps;
	v_h = mode == 1 ? UV.x : UV.y;
	vec2 nuv = vec2((mode == 1 ? UV.y : UV.x) * 1.3 + v_seed, v_h * 0.8 - t * scroll);
	vec3 n = texture(noise_tex, nuv).rgb - 0.5;
	float amt = wobble * (mode == 0 ? (0.3 + v_h) : 1.0);
	VERTEX += NORMAL * n.r * amt;
	if (mode == 0) {
		VERTEX.xz += vec2(sin(t * 7.0 + v_seed * 3.0), cos(t * 6.0 + v_seed * 5.0)) * lick * v_h * v_h;
	} else {
		VERTEX.y += n.g * amt * 0.6;
	}
}

void fragment() {
	float t = floor(TIME * fps) / fps;
	float life = clamp(v_life, 0.0, 1.0);
	float across = mode == 1 ? UV.y : UV.x;
	vec3 n = texture(noise_tex, vec2(across * 0.9 + v_seed, v_h * 0.7 - t * scroll * 0.5)).rgb;
	float f = texture(flame_tex, vec2(across * 0.5 + v_seed * 0.37, v_h * 0.7 - t * scroll * 0.8)).r;
	float cut = smoothstep(0.3, 1.0, life) * burn * 1.3 + (mode == 0 ? v_h : 1.0 - v_h) * smoothstep(0.2, 1.0, life) * 0.4;
	if (n.g < cut) {
		discard;
	}
	float edge = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	if (mode != 0) {
		edge = abs(UV.y - 0.5) * 2.0;
	}
	float heat = (1.0 - edge) * (mode == 0 ? 1.0 - v_h * 0.55 : 1.0) + (f - 0.5) * 0.4 - life * 0.4 + heat_bias;
	vec3 col = deep.rgb * edge_glow;
	col = mix(col, hot.rgb * mix(edge_glow, glow, 0.3), smoothstep(bands.x - softness, bands.x + softness, heat));
	col = mix(col, warm.rgb * mix(edge_glow, glow, 0.6), smoothstep(bands.y - softness, bands.y + softness, heat));
	col = mix(col, core.rgb * glow, smoothstep(bands.z - softness, bands.z + softness, heat));
	float burnt = cut > 0.001 ? 1.0 - smoothstep(0.0, 0.07, n.g - cut) : 0.0;
	col += warm.rgb * burnt * flare;
	ALBEDO = SKY_LIT(col, sky_react);
	ALPHA = clamp(1.0 - smoothstep(rim, 1.0, edge), 0.0, 1.0) * (0.35 + 0.65 * (1.0 - life * life));
}
