// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Shaders/vfx_magic_circle.gdshader
shader_type spatial;
render_mode blend_add, cull_disabled, unshaded, depth_draw_never, shadows_disabled, depth_test_default;

uniform sampler2D base_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tint_color : source_color = vec4(0.55, 0.80, 1.00, 1.0);
uniform vec4 core_color : source_color = vec4(0.90, 0.96, 1.00, 1.0);
uniform float intensity : hint_range(0.0, 4.0) = 1.35;
uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform float reveal_feather : hint_range(0.001, 0.5) = 0.14;
uniform float lead_glow : hint_range(0.0, 4.0) = 1.6;
uniform float lead_width : hint_range(0.01, 0.4) = 0.07;
uniform float rotation_speed = 0.30;
uniform float pattern_swirl : hint_range(-2.0, 2.0) = 0.55;
uniform float radial_softness : hint_range(0.0, 1.0) = 0.18;
uniform float inner_cut : hint_range(0.0, 0.5) = 0.05;
uniform float alpha_fade : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered) * 2.0;
	float raw_angle = atan(centered.y, centered.x);
	float a01 = raw_angle / TAU + 0.5;

	float total_rot = TIME * rotation_speed + (1.0 - dist) * pattern_swirl;
	float cs = cos(total_rot);
	float sn = sin(total_rot);
	mat2 rot_mat = mat2(vec2(cs, -sn), vec2(sn, cs));
	vec2 ruv = rot_mat * centered + vec2(0.5);

	vec4 tex = texture(base_texture, ruv);

	float sweep = 1.0 - smoothstep(reveal - reveal_feather, reveal, a01);
	float full = smoothstep(0.985, 1.0, reveal);
	sweep = max(sweep, full);

	float ring_fade = 1.0 - smoothstep(1.0 - radial_softness, 1.0, dist);
	ring_fade *= smoothstep(0.0, inner_cut + 0.001, dist);

	float lead = exp(-pow((a01 - reveal) / lead_width, 2.0));
	lead *= (1.0 - full);
	lead *= step(0.0001, reveal);

	float bright = tex.a;
	vec3 col = mix(tint_color.rgb, core_color.rgb, smoothstep(0.15, 0.9, bright));
	col += core_color.rgb * lead * lead_glow;

	float mask = bright * sweep * ring_fade;

	ALBEDO = col * intensity;
	ALPHA = clamp(mask * alpha_fade, 0.0, 1.0);
}
