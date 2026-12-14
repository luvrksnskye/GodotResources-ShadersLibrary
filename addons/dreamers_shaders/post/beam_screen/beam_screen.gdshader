// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Ark/Shaders/vfx_ark_screen.gdshader
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec2 focus = vec2(0.5);
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0, 0.97, 0.92);
uniform float wash = 0.0;
uniform vec3 wash_color : source_color = vec3(1.0, 0.56, 0.26);
uniform float aberration = 0.0;
uniform float heat = 0.0;
uniform float pull = 0.0;
uniform float vignette = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - focus;
	float r = length(d * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0));
	vec2 dir = d / max(length(d), 0.0001);
	float ripple = (vnoise(uv * 38.0 + vec2(0.0, -TIME * 4.0)) - 0.5) * heat * 0.012 * exp(-r * 3.0);
	uv += vec2(ripple, ripple * 0.7);
	uv -= dir * pull * 0.04 * exp(-r * 2.0);
	vec2 off = dir * aberration * 0.012 * r;
	vec3 col;
	col.r = textureLod(screen_tex, uv + off, 0.0).r;
	col.g = textureLod(screen_tex, uv, 0.0).g;
	col.b = textureLod(screen_tex, uv - off, 0.0).b;
	float glow_r = exp(-r * 1.8);
	col = mix(col, col * wash_color * 1.4 + wash_color * 0.35 * glow_r, wash * (0.55 + 0.45 * glow_r));
	col += flash_color * flash * (0.6 + 0.4 * glow_r);
	float v = smoothstep(0.35, 1.05, length((SCREEN_UV - 0.5) * vec2(1.4, 1.0)));
	col *= 1.0 - vignette * v;
	COLOR = vec4(col, 1.0);
}
