// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_maw_swirl.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.45;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 deep : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.3, 0.82, 1.0);
uniform vec4 edge : source_color = vec4(1.0, 0.95, 1.0, 1.0);
uniform float arms = 5.0;
uniform float twist = 2.4;
uniform float speed = 1.4;
uniform float core = 0.2;
uniform float emission = 2.2;
instance uniform float power = 1.0;
instance uniform float seed = 0.0;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	if (r > 1.0 || r < core) {
		discard;
	}
	float a = atan(p.y, p.x) / TAU;
	float s = fract(a * arms + log(r) * twist + TIME * speed + seed);
	float n = texture(noise_tex, vec2(a * 3.0 + seed, r * 1.5 - TIME * 0.2)).g;
	float arm = step(0.42 + (n - 0.5) * 0.25, s);
	float lead = arm * (1.0 - step(0.5 + (n - 0.5) * 0.25, s));
	float outer = 1.0 - smoothstep(0.7, 1.0, r + (n - 0.5) * 0.35);
	float inner = smoothstep(core, core + 0.08, r);
	vec3 col = deep.rgb;
	float neon_edge = lead * (1.0 - smoothstep(0.46, 0.5, s));
	col = mix(col, mix(hot.rgb, edge.rgb, neon_edge) * emission * 1.4, lead);
	float shard = step(0.5, texture(noise_tex, vec2(a * 14.0 + seed, floor(r * 9.0) * 0.21)).r);
	float alpha = arm * outer * inner * mix(1.0, shard, smoothstep(0.65, 0.9, r));
	ALBEDO = SKY_LIT(col, sky_react);
	ALPHA = clamp(alpha * power, 0.0, 1.0);
}
