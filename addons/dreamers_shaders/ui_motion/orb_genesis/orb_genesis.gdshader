// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Core/UI/Motion/orb_genesis.gdshader
shader_type canvas_item;

uniform vec2 frame = vec2(640.0, 640.0);
uniform vec4 ring = vec4(0.0);
uniform vec4 disc = vec4(0.0);

void fragment() {
	vec2 p = (UV - 0.5) * frame;
	float d = length(p);
	float a = 0.0;
	if (ring.z > 0.0) {
		float e = abs(d - ring.x) - ring.y * 0.5;
		a = max(a, (1.0 - smoothstep(-0.8, 0.8, e)) * ring.z);
		a = max(a, exp(-max(e, 0.0) / max(ring.w, 0.001)) * ring.z * 0.35 * step(0.001, ring.w));
	}
	if (disc.y > 0.0) {
		a = max(a, (1.0 - smoothstep(disc.x - 1.0, disc.x + 1.0, d)) * disc.y);
	}
	if (disc.w > 0.0) {
		float g = clamp(1.0 - d / max(disc.z, 1.0), 0.0, 1.0);
		a = max(a, g * g * disc.w);
	}
	COLOR = vec4(1.0, 1.0, 1.0, a);
}
