// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_slash_smoke.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

#include "res://addons/dreamers_shaders/vfx/slash/slash_crescent/slash_crescent.gdshaderinc"

void fragment() {
	vec4 c = crescent(UV, NORMAL, VIEW, TIME);
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
