// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Creatures/Manta/Shaders/manta_ring_pulse.gdshader
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;

group_uniforms Look;
uniform vec4 pulse_color : source_color = vec4(0.5, 0.8, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 20.0) = 4.0;
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;
uniform float core_opacity : hint_range(0.0, 1.0) = 0.1;

group_uniforms Animation;
uniform float shell_alpha : hint_range(0.0, 1.0) = 0.0;

group_uniforms Night;
uniform bool use_sky_night = true;
uniform float night_boost : hint_range(0.0, 4.0) = 1.5;
uniform float night_manual : hint_range(0.0, 1.0) = 1.0;

uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fres = pow(1.0 - ndv, fresnel_power);
	float shape = max(fres, core_opacity);
	float night = use_sky_night ? sky_night_strength : night_manual;
	float boost = mix(1.0, 1.0 + night_boost, night);
	ALBEDO = pulse_color.rgb * intensity * shape * boost;
	ALPHA = clamp(shape * shell_alpha, 0.0, 1.0);
}
