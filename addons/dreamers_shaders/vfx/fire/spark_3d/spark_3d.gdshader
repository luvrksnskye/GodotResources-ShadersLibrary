// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_spark3d.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_opaque;

uniform vec4 core : source_color = vec4(1.0, 0.945, 0.855, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.478, 0.302, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.31, 0.545, 1.0);
uniform float glow = 1.7;
uniform float night_glow = 1.6;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	vec3 col = mix(rim_color.rgb, edge_color.rgb, smoothstep(0.2, 0.5, facing));
	col = mix(col, core.rgb, step(0.72, facing));
	ALBEDO = col * (glow + SKY_NIGHT * night_glow);
}
