// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Weapons/UKKO04/Shaders/ukko04_inner_light.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

float bl_sat(float x) {
	return clamp(x, 0.0, 1.0);
}

float bl_ease(float t) {
	t = bl_sat(t);
	return t * t * (3.0 - 2.0 * t);
}

instance uniform float color_lights = 0.15;
instance uniform vec3 danger_color = vec3(1.0, 0.0206, 0.0625);
uniform float stop_danger = 0.2982;
uniform float stop_white = 0.5527;
uniform float strength = 1.3;
uniform float breathe = 0.08;
uniform float night_boost = 0.6;
uniform float excite_boost = 2.5;
instance uniform float excite = 0.0;

void fragment() {
	float t = bl_ease((color_lights * 2.0 - stop_danger) / (stop_white - stop_danger));
	float pulse = 1.0 + breathe * sin(TIME * 3.0);
	ALBEDO = mix(danger_color, vec3(1.0), clamp(t + excite * 0.4, 0.0, 1.0)) * strength * pulse * (1.0 + SKY_NIGHT * night_boost + excite * excite_boost);
}
