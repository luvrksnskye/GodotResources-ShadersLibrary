// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_blaze_flower.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 rim_color : source_color = vec4(1.0, 0.9, 0.95, 1.0);
uniform vec4 fill_color : source_color = vec4(1.0, 0.31, 0.545, 1.0);
uniform vec4 deep_color : source_color = vec4(0.85, 0.21, 0.62, 1.0);
uniform vec4 glitter_color : source_color = vec4(1.0, 0.85, 0.66, 1.0);
uniform float petals = 8.0;
uniform float petal_depth = 0.12;
uniform float rim_width = 0.05;
uniform float inner = 0.45;
uniform float fill = 0.4;
uniform float glitter = 1.0;
uniform float glitter_cells = 34.0;
uniform float emission = 3.0;
uniform float wobble = 0.04;
uniform float open_at = 0.22;
uniform float burn_from = 0.35;

instance uniform float progress = 0.0;
instance uniform float seed = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 c = UV - 0.5;
	float r = length(c) * 2.0;
	float a = atan(c.y, c.x);
	float life = clamp(progress, 0.0, 1.0);
	float open = 1.0 - pow(1.0 - min(life / open_at, 1.0), 3.0);
	float spread = mix(0.18, 0.86, open) + 0.1 * life;
	float n = texture(noise_tex, vec2(a / TAU * 3.0 + seed, life * 0.4)).r;
	float scallop = pow(abs(cos(a * petals * 0.5 + seed * 6.0)), 0.7);
	float edge = spread * (1.0 - petal_depth + petal_depth * scallop) + (n - 0.5) * wobble;
	float d = r - edge;
	float rim = exp(-pow(d / rim_width, 2.0));
	float inside = 1.0 - smoothstep(-0.015, 0.01, d);
	float toward = smoothstep(0.0, max(edge, 0.01), r);
	float scallop2 = pow(abs(cos(a * petals * 0.5 + seed * 6.0 + PI * 0.5)), 0.7);
	float edge2 = edge * (0.6 + 0.06 * scallop2);
	float rim2 = exp(-pow((r - edge2) / (rim_width * 0.7), 2.0)) * inner;
	vec2 g = UV * glitter_cells + vec2(seed * 17.0, seed * 31.0);
	vec2 cell = floor(g);
	float h = hash(cell);
	vec2 spot = vec2(hash(cell + 3.1), hash(cell + 7.7)) * 0.6 + 0.2;
	float dot_ = 1.0 - smoothstep(0.03, 0.16, length(fract(g) - spot));
	float twinkle = 0.55 + 0.45 * sin(TIME * 14.0 + h * 50.0);
	float sparkle = step(0.84, h) * dot_ * twinkle * inside * glitter;
	float burn = smoothstep(burn_from, 1.0, life) * 1.15;
	float hole = smoothstep(burn * edge - 0.06, burn * edge + 0.06, r + (n - 0.5) * 0.2);
	float fade = 1.0 - smoothstep(0.72, 1.0, life);
	vec3 body = mix(deep_color.rgb, fill_color.rgb, toward) * inside * fill * (0.35 + 0.65 * toward);
	vec3 col = rim_color.rgb * rim * 2.4 + rim_color.rgb * rim2 + body + glitter_color.rgb * sparkle * 2.6;
	col *= emission * hole * fade;
	ALBEDO = col * (1.0 + SKY_NIGHT * night_glow_boost);
	ALPHA = 1.0;
}
