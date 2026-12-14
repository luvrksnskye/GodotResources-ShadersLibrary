// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_puff3d.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_opaque;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.6;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 lit : source_color = vec4(0.98, 0.9, 0.86, 1.0);
uniform vec4 shade : source_color = vec4(0.7, 0.58, 0.78, 1.0);
uniform vec4 rim_color : source_color = vec4(0.5, 0.42, 0.62, 1.0);
uniform vec3 light_dir = vec3(-0.45, 0.8, 0.4);
uniform float lumps = 0.3;
uniform float rim = 0.8;
uniform float terminator = 0.08;
uniform float fps = 15.0;

instance uniform float progress = -1.0;

varying float v_life;
varying float v_seed;
varying vec3 v_wn;

void vertex() {
	v_life = progress >= 0.0 ? progress : INSTANCE_CUSTOM.y;
	v_seed = fract(float(INSTANCE_ID) * 0.6180339) * 10.0;
	float t = floor(TIME * fps) / fps;
	vec3 nn = normalize(NORMAL);
	float a = texture(noise_tex, nn.xy * 0.35 + vec2(v_seed, t * 0.04)).r;
	float b = texture(noise_tex, nn.zy * 0.35 + vec2(-v_seed, t * 0.03)).g;
	VERTEX += NORMAL * ((a + b) * 0.5 - 0.35) * lumps * 2.0;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float life = clamp(v_life, 0.0, 1.0);
	vec3 wn = normalize(v_wn);
	float hole = texture(noise_tex, UV * vec2(2.0, 1.4) + vec2(v_seed, 0.0)).b;
	if (hole < pow(life, 1.6) * 1.15 - 0.05) {
		discard;
	}
	float l = dot(wn, normalize(light_dir));
	vec3 col = SKY_LIT(lit.rgb, sky_react);
	if (l < terminator) {
		col = SKY_SHADOW(SKY_LIT(shade.rgb, sky_react), 1.0);
	}
	float edge = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	if (edge > rim) {
		col = SKY_LIT(rim_color.rgb, sky_react);
	}
	ALBEDO = col;
}
