// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Creatures/Manta/Shaders/manta_trail_particle.gdshader
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;

group_uniforms Look;
uniform vec4 mote_color : source_color = vec4(0.55, 0.8, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 20.0) = 3.0;
uniform float softness : hint_range(0.5, 8.0) = 2.5;

group_uniforms Night;
uniform bool use_sky_night = true;
uniform float night_boost : hint_range(0.0, 4.0) = 1.2;
uniform float night_manual : hint_range(0.0, 1.0) = 1.0;

uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float d = length(centered) * 2.0;
	float dot_shape = pow(clamp(1.0 - d, 0.0, 1.0), softness);
	float night = use_sky_night ? sky_night_strength : night_manual;
	float boost = mix(1.0, 1.0 + night_boost, night);
	ALBEDO = mote_color.rgb * intensity * boost * COLOR.rgb;
	ALPHA = dot_shape * COLOR.a;
}
