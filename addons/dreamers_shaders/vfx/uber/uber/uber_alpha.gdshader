// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_uber_alpha.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.45;

#include "res://addons/dreamers_shaders/vfx/uber/uber/uber.gdshaderinc"

void fragment() {
	vec3 c;
	float a;
	vfx_shade(UV, COLOR, NORMAL, VIEW, SCREEN_UV, INV_PROJECTION_MATRIX, c, a);
	ALBEDO = SKY_LIT(c, sky_react);
	ALPHA = a;
}
