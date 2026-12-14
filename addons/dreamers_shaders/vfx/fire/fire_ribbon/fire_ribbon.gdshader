// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_blaze_ribbon.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

uniform vec4 head_color : source_color = vec4(1.0, 0.96, 0.98, 1.0);
uniform vec4 mid_color : source_color = vec4(1.0, 0.36, 0.66, 1.0);
uniform vec4 tail_color : source_color = vec4(0.5, 0.36, 1.0, 1.0);
uniform vec4 glow_color : source_color = vec4(0.55, 0.45, 1.0, 1.0);
uniform float length_frac = 0.5;
uniform float wave = 0.12;
uniform float wave_count = 2.0;
uniform float emission = 4.5;

instance uniform float head = 0.0;
instance uniform float clock = 0.0;
instance uniform float fade = 1.0;

varying float v_behind;

void vertex() {
	float a = UV.x * TAU;
	VERTEX.y += sin(a * wave_count + clock * 1.7) * wave;
	VERTEX.xz *= 1.0 + cos(a * wave_count * 0.5 + clock * 1.1) * wave * 0.6;
	v_behind = fract(UV.x - head);
}

void fragment() {
	float t = v_behind / max(length_frac, 0.01);
	if (t >= 1.0) {
		discard;
	}
	float body = pow(1.0 - t, 1.6);
	float across = abs(UV.y - 0.5) * 2.0;
	float width = mix(0.12, 1.0, body);
	float core = 1.0 - smoothstep(0.0, width, across);
	float glow = exp(-across * 3.0 / max(width, 0.05));
	vec3 col = mix(head_color.rgb, mid_color.rgb, smoothstep(0.0, 0.12, t));
	col = mix(col, tail_color.rgb, smoothstep(0.3, 1.0, t));
	vec3 light = col * core * 1.4 + mix(col, glow_color.rgb, 0.6) * glow * 0.7;
	ALBEDO = light * emission * body * fade * (1.0 + SKY_NIGHT * night_glow_boost);
}
