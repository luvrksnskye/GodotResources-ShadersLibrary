// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_space_rift.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.45;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D ramp_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform float thickness = 0.3;
uniform float jag = 0.12;
uniform float bulge = 0.35;
uniform float edge_sharp = 40.0;
uniform float edge_emission = 6.0;
uniform float pull = 0.08;
uniform float halo = 7.0;
uniform vec4 void_color : source_color = vec4(0.02, 0.0, 0.07, 1.0);
uniform vec4 void_glow : source_color = vec4(0.35, 0.05, 0.7, 1.0);
instance uniform float progress = 0.0;
instance uniform float seed = 0.0;

varying float v_open;

float hash(float x) {
	return fract(sin(x * 127.1 + seed * 311.7) * 43758.5453);
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 17.3) * 43758.5453);
}

float vnoise(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f));
}

float jagged(float x) {
	return (vnoise(x * 9.0) - 0.5) + (vnoise(x * 31.0) - 0.5) * 0.45;
}

float open_amount(float p) {
	return smoothstep(0.0, 0.12, p) * (1.0 - smoothstep(0.55, 1.0, p));
}

void vertex() {
	float p = clamp(progress, 0.0, 1.0);
	v_open = open_amount(p);
	float x = UV.x;
	float body = pow(sin(clamp(x, 0.0, 1.0) * PI), 0.6);
	float across = 1.0 - clamp(abs(UV.y - 0.5) * 2.0, 0.0, 1.0);
	VERTEX.y += jagged(x) * jag * v_open * body;
	VERTEX.z += across * across * bulge * v_open * body * (0.6 + 0.4 * sin(x * 20.0 + TIME * 30.0));
	VERTEX.x *= mix(0.4, 1.0, smoothstep(0.0, 0.2, p));
}

void fragment() {
	float x = UV.x;
	float body = pow(sin(clamp(x, 0.0, 1.0) * PI), 0.6);
	float y = UV.y - 0.5 - jagged(x) * jag * 0.5 * v_open * body;
	float flick = 0.65 + 0.35 * vnoise(x * 30.0 + TIME * 8.0);
	float width = v_open * thickness * body * flick;
	float d = abs(y) - width;
	float inside = 1.0 - smoothstep(-0.004, 0.004, d);
	float edge = exp(-abs(d) * edge_sharp) * step(0.001, width);
	float near = exp(-max(d, 0.0) * halo) * v_open;
	vec2 tear_dir = normalize(BINORMAL.xy + vec2(0.0001));
	vec2 off = -tear_dir * sign(y) * pull * near;
	vec3 scene;
	scene.r = textureLod(screen_tex, SCREEN_UV + off * 1.2, 0.0).r;
	scene.g = textureLod(screen_tex, SCREEN_UV + off, 0.0).g;
	scene.b = textureLod(screen_tex, SCREEN_UV + off * 0.8, 0.0).b;
	vec2 cell = floor(vec2(x * 160.0, y * 50.0));
	float star = step(0.975, hash2(cell)) * (0.5 + 0.5 * sin(TIME * 12.0 + hash2(cell + 3.0) * 30.0));
	float depth = clamp(-d / max(width, 0.001), 0.0, 1.0);
	vec3 void_col = mix(void_glow.rgb, void_color.rgb, depth) + vec3(star) * 1.5;
	vec3 ramp = texture(ramp_tex, vec2(clamp(0.45 + edge * 0.5, 0.0, 1.0), 0.5)).rgb;
	vec3 col = mix(scene, void_col, inside) + ramp * edge * edge_emission * v_open;
	ALBEDO = SKY_LIT(col, sky_react);
	ALPHA = clamp(max(inside, max(edge, near * 0.95)), 0.0, 1.0);
}
