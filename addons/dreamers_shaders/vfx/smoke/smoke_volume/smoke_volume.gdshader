// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_smoke_volume.gdshader
// Technique learned from The Godot Shaders Bible by Fabrizio Espindola (Jettelly), https://jettelly.com/store/the-godot-shaders-bible
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, blend_mix, fog_disabled, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.45;

#define STEPS 16
#define LIGHT_STEPS 2

uniform sampler3D density_tex : hint_default_white, filter_linear, repeat_enable;
uniform vec4 lit : source_color = vec4(0.66, 0.4, 0.64, 1.0);
uniform vec4 shade : source_color = vec4(0.25, 0.09, 0.27, 1.0);
uniform vec4 fire : source_color = vec4(1.0, 0.34, 0.55, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.82, 0.55, 1.0);
uniform vec4 rim : source_color = vec4(1.0, 0.45, 0.68, 1.0);
uniform float density_scale = 7.0;
uniform float noise_scale = 1.6;
uniform float light_step = 0.12;
uniform float light_absorb = 2.4;
uniform float darkness = 0.22;
uniform float band = 0.06;
uniform float heat_glow = 3.4;
uniform float cool = 0.45;
uniform float rise = 0.35;

instance uniform float progress = 0.0;
instance uniform float seed = 0.0;

varying vec3 v_obj;
varying vec3 v_cam;

float hash21(vec2 uv) {
	return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	v_obj = VERTEX;
	v_cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

float sample_density(vec3 p, float life) {
	float shape = 1.0 - smoothstep(0.18, 0.5, length(p * vec3(1.0, 1.15, 1.0)));
	vec3 q = p * noise_scale + vec3(seed, -TIME * rise - seed * 0.37, seed * 0.61);
	float n = texture(density_tex, q).r;
	float n2 = texture(density_tex, q * 2.3 + 0.5).r;
	float body = n * 0.7 + n2 * 0.3;
	float erode = mix(0.18, 0.75, smoothstep(0.15, 1.0, life));
	return max(shape * body - erode * (1.0 - shape * 0.5), 0.0) * density_scale;
}

void fragment() {
	float life = clamp(progress, 0.0, 1.0);
	vec3 rd = normalize(v_obj - v_cam);
	float b = dot(v_cam, rd);
	float c = dot(v_cam, v_cam) - 0.25;
	float h = b * b - c;
	if (h <= 0.0) {
		discard;
	}
	h = sqrt(h);
	float t0 = max(-b - h, 0.0);
	float t1 = -b + h;
	float step_len = (t1 - t0) / float(STEPS);
	float t = t0 + step_len * hash21(SCREEN_UV * 731.0);
	float transmittance = 1.0;
	float light = 0.0;
	float glow = 0.0;
	float heat = 1.0 - smoothstep(0.0, cool, life);
	for (int i = 0; i < STEPS; i++) {
		vec3 p = v_cam + rd * t;
		float d = sample_density(p, life);
		if (d > 0.001) {
			float occlusion = 0.0;
			vec3 lp = p;
			for (int j = 0; j < LIGHT_STEPS; j++) {
				lp += vec3(0.0, light_step, 0.0);
				occlusion += sample_density(lp, life);
			}
			float sun = darkness + exp(-occlusion * light_step * light_absorb) * (1.0 - darkness);
			float absorbed = 1.0 - exp(-d * step_len);
			light += sun * absorbed * transmittance;
			glow += smoothstep(0.1, -0.45, p.y) * absorbed * transmittance;
			transmittance *= exp(-d * step_len);
			if (transmittance < 0.03) {
				break;
			}
		}
		t += step_len;
	}
	float alpha = 1.0 - transmittance;
	if (alpha < 0.01) {
		discard;
	}
	float lit_k = light / max(alpha, 0.001);
	vec3 col = mix(shade.rgb, lit.rgb, smoothstep(0.42 - band, 0.42 + band, lit_k));
	col = SKY_LIT(col, sky_react);
	float burn = clamp(glow / max(alpha, 0.001), 0.0, 1.0) * heat;
	col = mix(col, mix(fire.rgb, hot.rgb, smoothstep(0.55, 1.0, burn)) * heat_glow, smoothstep(0.15, 0.6, burn));
	col += rim.rgb * (1.0 - smoothstep(0.2, 0.7, alpha)) * (0.35 + heat) * 0.8;
	ALBEDO = col;
	ALPHA = clamp(alpha * (1.0 - smoothstep(0.75, 1.0, life)), 0.0, 1.0);
}
