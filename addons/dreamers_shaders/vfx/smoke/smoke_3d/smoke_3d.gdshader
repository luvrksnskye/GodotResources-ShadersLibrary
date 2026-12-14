// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_smoke3d.gdshader
// Technique learned from The Godot Shaders Bible by Fabrizio Espindola (Jettelly), https://jettelly.com/store/the-godot-shaders-bible
shader_type spatial;
render_mode unshaded, cull_back, fog_disabled, depth_prepass_alpha, blend_mix;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.45;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 sky : source_color = vec4(0.64, 0.38, 0.62, 1.0);
uniform vec4 ground : source_color = vec4(0.2, 0.07, 0.22, 1.0);
uniform vec4 fire : source_color = vec4(1.0, 0.36, 0.55, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.82, 0.55, 1.0);
uniform vec4 ember : source_color = vec4(1.0, 0.45, 0.66, 1.0);
uniform float smoothness : hint_range(0.0, 0.5, 0.01) = 0.3;
uniform float heat_glow = 3.2;
uniform float edge_glow = 2.4;
uniform float rim_glow = 1.1;
uniform float lumps = 0.16;
uniform float opacity = 0.95;
uniform float fps = 24.0;
uniform float burn_start = 0.3;
uniform float cool = 0.42;

instance uniform float progress = -1.0;
instance uniform float seed = 0.0;

varying float v_life;
varying float v_seed;
varying vec3 v_wn;

float hash21(vec2 uv) {
	return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

float hemisphere(vec3 n, float s) {
	return smoothstep(0.0 + s, 1.0 - s, n.y * 0.5 + 0.5);
}

void vertex() {
	v_life = progress >= 0.0 ? progress : INSTANCE_CUSTOM.y;
	v_seed = fract(seed + float(INSTANCE_ID) * 0.6180339) * 10.0;
	float t = floor(TIME * fps) / fps;
	vec3 nn = normalize(NORMAL);
	float a = texture(noise_tex, nn.xy * 0.3 + vec2(v_seed, t * 0.05)).r;
	float b = texture(noise_tex, nn.zy * 0.3 + vec2(-v_seed, t * 0.04)).g;
	VERTEX += NORMAL * ((a + b) * 0.5 - 0.4) * lumps * 2.0;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float life = clamp(v_life, 0.0, 1.0);
	float heat = 1.0 - smoothstep(0.0, cool, life);
	vec3 low = mix(ground.rgb, mix(fire.rgb, hot.rgb, heat * heat) * heat_glow, heat);
	vec3 high = SKY_LIT(mix(sky.rgb, fire.rgb * heat_glow * 0.6, heat * 0.5), sky_react);
	vec3 col = mix(low, high, hemisphere(normalize(v_wn), smoothness));
	float edge = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	col += ember.rgb * rim_glow * smoothstep(0.55, 1.0, edge) * (0.25 + heat);
	float hole = texture(noise_tex, UV * vec2(1.2, 0.9) + vec2(v_seed, life * 0.2)).b;
	float cut = smoothstep(burn_start, 1.0, life);
	float keep = smoothstep(cut - 0.12, cut + 0.22, hole);
	float border = (1.0 - smoothstep(0.0, 0.18, hole - cut)) * step(0.001, cut) * (1.0 - smoothstep(cool, cool * 1.8, life));
	col = mix(col, ember.rgb * edge_glow, border * 0.7);
	float focus = 1.0 - smoothstep(0.42, 0.98, edge);
	float grain = hash21(SCREEN_UV * 731.0 + v_seed);
	ALBEDO = col;
	ALPHA = clamp(mix(grain, 1.0, focus) * focus * keep * opacity * (1.0 - smoothstep(0.7, 1.0, life)), 0.0, 1.0);
}
