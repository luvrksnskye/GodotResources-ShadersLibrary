// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_land_ring.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec3 ring_color : source_color = vec3(1.0, 0.98, 0.95);
uniform vec3 contact_color : source_color = vec3(0.18, 0.14, 0.3);
uniform float ring_strength : hint_range(0.0, 1.0) = 0.6;
uniform float contact_strength : hint_range(0.0, 1.0) = 0.35;
uniform float ring_radius : hint_range(0.1, 1.0) = 0.78;
uniform float streaks : hint_range(0.0, 1.0) = 0.5;
uniform float sky_react : hint_range(0.0, 1.0) = 0.6;
instance uniform float progress = 0.0;
instance uniform float seed = 0.0;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float ang = atan(p.y, p.x) / TAU + 0.5;
	float t = progress;

	float width = mix(0.16, 0.035, t);
	float band = exp(-pow((r - ring_radius) / width, 2.0));
	band *= smoothstep(ring_radius + width * 2.5, ring_radius, r) * 0.5 + 0.5;
	float fray = texture(noise_tex, vec2(ang * 4.0 + seed, t * 0.5)).r;
	band *= smoothstep(t * 0.9 - 0.1, t * 0.9 + 0.15, fray);

	float lines = pow(texture(noise_tex, vec2(ang * 9.0 + seed * 2.0, 0.3)).g, 3.0);
	float streak = lines * smoothstep(0.25, 0.65, r) * (1.0 - smoothstep(0.65, ring_radius, r)) * streaks * (1.0 - t);

	float contact = exp(-r * r * 9.0) * (1.0 - smoothstep(0.0, 0.55, t));
	float bright = clamp(band * ring_strength + streak * 0.5, 0.0, 1.0) * (1.0 - smoothstep(0.6, 1.0, t));
	float dark = contact * contact_strength;

	vec3 col = mix(contact_color, SKY_LIT(ring_color, sky_react), bright / max(bright + dark, 0.0001));
	ALBEDO = col;
	ALPHA = clamp(bright + dark, 0.0, 1.0) * (1.0 - smoothstep(0.95, 1.0, r));
}
