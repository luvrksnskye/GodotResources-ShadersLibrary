// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Particles/RainSplash.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, unshaded;

uniform vec4 splash_color : source_color = vec4(0.85, 0.92, 1.0, 0.4);

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv);
	float alpha = smoothstep(0.5, 0.3, dist) * COLOR.a;

	ALBEDO = splash_color.rgb;
	ALPHA = alpha * splash_color.a;
}
