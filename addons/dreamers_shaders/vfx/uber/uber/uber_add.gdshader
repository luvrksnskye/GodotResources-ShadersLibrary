// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_uber_add.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

#include "res://addons/dreamers_shaders/vfx/uber/uber/uber.gdshaderinc"

void fragment() {
	vec3 c;
	float a;
	vfx_shade(UV, COLOR, NORMAL, VIEW, SCREEN_UV, INV_PROJECTION_MATRIX, c, a);
	ALBEDO = c * a * (1.0 + SKY_NIGHT * night_glow_boost);
	ALPHA = 1.0;
}
