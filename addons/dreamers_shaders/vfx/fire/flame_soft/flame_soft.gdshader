// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_tail_flame.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 veil : source_color = vec4(0.8, 0.4, 0.86, 1.0);
uniform vec4 body : source_color = vec4(1.0, 0.31, 0.545, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.56, 0.34, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.9, 0.7, 1.0);
uniform float intensity = 1.9;
uniform float core_boost = 1.5;
uniform float slim = 0.42;
uniform float rise = 1.1;
uniform float erode = 0.6;
uniform float lick = 0.09;
uniform float heat_shift = 0.0;
uniform float softness = 1.6;
uniform float sky_react : hint_range(0.0, 1.0) = 0.05;
uniform bool particles = false;

instance uniform float strength = 1.0;
instance uniform float seed = 0.0;

varying float v_h;
varying float v_life;
varying float v_seed;

void vertex() {
	v_h = UV.y;
	v_life = particles ? INSTANCE_CUSTOM.y : 0.0;
	v_seed = seed + (particles ? float(INSTANCE_ID) * 1.618 : 0.0);
	if (particles) {
		VERTEX.xz *= slim;
	}
	float sway = v_h * v_h;
	VERTEX.x += (sin(TIME * 5.3 + v_seed * 2.1 + v_h * 3.0) + 0.35 * sin(TIME * 11.7 + v_seed)) * lick * sway;
	VERTEX.z += cos(TIME * 4.6 + v_seed * 3.7 + v_h * 2.5) * lick * sway;
	float n = texture(noise_tex, vec2(UV.x + v_seed * 0.13, v_h * 0.6 - TIME * rise * 0.5)).r - 0.5;
	VERTEX += NORMAL * n * 0.08 * (0.3 + v_h);
}

void fragment() {
	float h = v_h;
	vec2 flow = vec2(UV.x * 2.0 + v_seed * 0.27, h * 1.1 - TIME * rise);
	float n1 = texture(noise_tex, flow * vec2(0.5, 0.6)).r;
	float n2 = texture(noise_tex, flow * vec2(1.1, 1.3) + vec2((n1 - 0.5) * 0.35, -TIME * rise * 0.7)).g;
	float n = mix(n1, n2, 0.55);
	float facing = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float body_d = pow(facing, softness);
	float age = clamp(v_life, 0.0, 1.0);
	float bite = smoothstep(0.05, 1.0, h) * erode + age * 0.55;
	float wisp = smoothstep(bite - 0.12, bite + 0.14, n + (1.0 - h) * 0.25);
	float dens = body_d * wisp * smoothstep(0.0, 0.12, h);
	float heat = body_d * (1.05 - h) + (n - 0.5) * 0.4 + heat_shift - age * 0.5;
	vec3 col = veil.rgb;
	col = mix(col, body.rgb, smoothstep(0.1, 0.36, heat));
	col = mix(col, gold.rgb, smoothstep(0.42, 0.66, heat) * 0.85);
	col = mix(col, core.rgb * core_boost, smoothstep(0.72, 0.94, heat));
	float flick = 0.82 + 0.18 * texture(noise_tex, vec2(TIME * 0.9 + v_seed, 0.37)).b;
	ALBEDO = SKY_LIT(col * intensity * flick, sky_react);
	ALPHA = clamp(dens * strength * (1.0 - age * age), 0.0, 1.0);
}
