// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Explore/Shaders/vfx_dream_ring.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);

uniform vec4 tint_a : source_color = vec4(1.0, 0.85, 0.95, 1.0);
uniform vec4 tint_b : source_color = vec4(0.8, 0.88, 1.0, 1.0);
uniform float glow = 1.1;
instance uniform float progress = 0.0;

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float r = length(c);
	float t = progress;
	float rr = mix(0.12, 0.95, 1.0 - pow(1.0 - t, 2.5));
	float k = exp(-pow((r - rr) * 22.0, 2.0)) * pow(1.0 - t, 1.4);
	k += exp(-pow((r - rr * 0.78) * 40.0, 2.0)) * pow(1.0 - t, 2.2) * 0.5;
	vec3 sky = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.4);
	vec3 col = mix(tint_a.rgb, tint_b.rgb, r) * mix(vec3(1.0), sky / max(max(sky.r, sky.g), max(sky.b, 0.001)), 0.25);
	ALBEDO = col * k * glow * step(r, 1.0);
	ALPHA = 1.0;
}
