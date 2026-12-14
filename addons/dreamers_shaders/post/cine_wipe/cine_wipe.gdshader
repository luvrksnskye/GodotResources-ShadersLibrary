// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_cine_wipe.gdshader
shader_type canvas_item;

uniform float progress = -1.0;
uniform float angle = 0.35;
uniform float width = 0.16;
uniform vec4 core : source_color = vec4(1.0, 0.95, 1.0, 1.0);
uniform vec4 edge_a : source_color = vec4(1.0, 0.3, 0.8, 1.0);
uniform vec4 edge_b : source_color = vec4(0.4, 0.6, 1.0, 1.0);

void fragment() {
	if (progress < 0.0 || progress > 1.0) {
		discard;
	}
	vec2 uv = SCREEN_UV;
	float axis = uv.x + (uv.y - 0.5) * angle;
	float head = mix(-0.3, 1.3, progress);
	float d = axis - head;
	float band = 1.0 - smoothstep(0.0, width, abs(d));
	float fringe_a = exp(-abs(d - width * 0.9) * 60.0);
	float fringe_b = exp(-abs(d + width * 0.9) * 60.0);
	float lines = step(0.6, fract(uv.y * 90.0 + progress * 7.0)) * band * 0.3;
	vec3 col = core.rgb * band + edge_a.rgb * fringe_a + edge_b.rgb * fringe_b + lines;
	float a = clamp(band * 0.92 + fringe_a + fringe_b, 0.0, 1.0);
	COLOR = vec4(col, a);
}
