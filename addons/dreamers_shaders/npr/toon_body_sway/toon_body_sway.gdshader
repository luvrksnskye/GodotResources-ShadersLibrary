// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Characters/Shared/Shaders/npr_general_body_sway.gdshader
shader_type spatial;
render_mode cull_back, depth_prepass_alpha, diffuse_burley, specular_disabled;

#include "res://addons/dreamers_shaders/npr/toon_body_sway/sway.gdshaderinc"
#include "res://addons/dreamers_shaders/npr/toon_body/toon_body.gdshaderinc"

void vertex() {
	apply_sway(VERTEX, NORMAL, MODEL_MATRIX[3].xyz, COLOR.r);
}
