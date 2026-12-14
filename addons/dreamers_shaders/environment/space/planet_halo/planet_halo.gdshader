// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Ark/Shaders/ark_planet_halo.gdshader
shader_type spatial;
render_mode blend_add, unshaded, cull_front, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 sun_dir = vec3(0.88, 0.36, -0.3);
uniform vec3 atmo : source_color = vec3(0.35, 0.7, 1.0);
uniform vec3 atmo_warm : source_color = vec3(1.0, 0.72, 0.42);
uniform float energy = 1.6;
uniform float falloff = 1.6;
uniform float limb = 0.34;

void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float ndl = dot(-n, normalize(sun_dir));
	float edge = clamp(dot(-n, v), 0.0, 1.0);
	float glow = pow(smoothstep(0.0, limb, edge), falloff);
	float side = smoothstep(-0.4, 0.3, ndl);
	float term = smoothstep(-0.25, -0.02, ndl) * (1.0 - smoothstep(0.05, 0.3, ndl));
	ALBEDO = mix(atmo, atmo_warm, term) * glow * side * energy;
}
