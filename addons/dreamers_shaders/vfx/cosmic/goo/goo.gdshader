// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_goo.gdshader
shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;

uniform vec3 rim_color : source_color = vec3(0.45, 0.62, 1.0);
uniform float rim_power = 2.2;
uniform float rim_emission = 2.6;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	ALBEDO = rim_color * rim * rim_emission * COLOR.a;
}
