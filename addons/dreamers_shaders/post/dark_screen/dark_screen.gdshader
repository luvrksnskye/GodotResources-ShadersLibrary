// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_dark_screen.gdshader
shader_type canvas_item;

uniform float amount = 0.0;
uniform vec2 center = vec2(0.5, 0.5);
uniform float base_dim = 0.38;
uniform float near_dim = 0.4;
uniform float edge_dim = 0.45;

void fragment() {
	vec2 aspect = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
	float near = 1.0 - smoothstep(0.0, 0.7, length((SCREEN_UV - center) * aspect));
	float edge = smoothstep(0.35, 0.95, length((SCREEN_UV - 0.5) * vec2(1.3, 1.0)));
	float a = base_dim + near_dim * near + edge_dim * edge;
	COLOR = vec4(0.0, 0.0, 0.01, clamp(a * amount, 0.0, 0.93));
}
