// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_black_hole.gdshader
// Based on "Quad mesh Black hole" by TTien63 (CC0), https://godotshaders.com/shader/3d-space-black-hole/
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, fog_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float core_radius : hint_range(0.0, 0.5) = 0.08;
uniform float distortion_strength : hint_range(0.0, 2.0) = 1.4;
uniform vec3 ring_color : source_color = vec3(1.0, 0.45, 0.85);
uniform vec3 ring_color_outer : source_color = vec3(0.45, 0.35, 1.0);
uniform float ring_width = 0.05;
uniform float ring_glow = 3.0;
uniform float outer_fade_start : hint_range(0.0, 1.0) = 0.25;
uniform float outer_fade_end : hint_range(0.0, 1.0) = 0.5;
uniform float spin = 2.5;

instance uniform float progress : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	mat4 face = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	vec3 scale = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * face * mat4(vec4(scale.x, 0.0, 0.0, 0.0), vec4(0.0, scale.y, 0.0, 0.0), vec4(0.0, 0.0, scale.z, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 c = UV - vec2(0.5);
	float dist = length(c);
	float grow = sin(clamp(progress, 0.0, 1.0) * PI);
	float core = core_radius * grow;

	vec2 bent = SCREEN_UV;
	if (dist > core) {
		float d = 1.0 - core / max(dist, 0.0001);
		bent = SCREEN_UV - normalize(c) * d * distortion_strength * 0.1 * grow * (1.0 - smoothstep(outer_fade_start, outer_fade_end, dist));
	}
	vec3 col = texture(screen_tex, bent).rgb;
	col = mix(vec3(0.0), col, smoothstep(core * 0.85, core * 1.05, dist));

	float a = atan(c.y, c.x) + TIME * spin;
	float n = texture(noise_tex, vec2(a / TAU * 3.0, dist * 4.0 - TIME * 0.6)).g;
	float ring = exp(-pow((dist - core * 1.35) / max(ring_width * grow, 0.001), 2.0)) * (0.6 + 0.8 * n);
	vec3 rc = mix(ring_color, ring_color_outer, smoothstep(core, core * 2.0, dist));
	col += rc * ring * ring_glow * grow;

	ALBEDO = col;
	ALPHA = (1.0 - smoothstep(outer_fade_start, outer_fade_end, dist)) * step(0.001, grow);
}
