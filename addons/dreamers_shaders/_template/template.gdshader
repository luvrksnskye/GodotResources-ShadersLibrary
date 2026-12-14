// SPDX-License-Identifier: MIT
// Copyright (c) 2026 <your name>
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never;

#include "res://addons/dreamers_shaders/core/includes/catppuccin_mocha.gdshaderinc"

group_uniforms color;
uniform vec4 tint : source_color = vec4(0.796, 0.651, 0.969, 1.0);
uniform float intensity : hint_range(0.0, 8.0) = 2.0;
group_uniforms;

group_uniforms animation;
uniform float progress : hint_range(0.0, 1.0) = 0.5;
uniform float speed : hint_range(0.0, 4.0) = 1.0;
group_uniforms;

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float fres = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);
	float pulse = 0.5 + 0.5 * sin(TIME * speed * TAU);
	float fade = smoothstep(0.0, 0.15, progress) * (1.0 - smoothstep(0.85, 1.0, progress));
	ALBEDO = mix(tint.rgb, MOCHA_PINK, pulse * 0.35) * intensity * fres * fade;
}
