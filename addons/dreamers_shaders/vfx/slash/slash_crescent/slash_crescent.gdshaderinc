// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_slash_crescent.gdshaderinc
#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform sampler2D ramp_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float emission = 3.0;
uniform float alpha = 1.0;
uniform float sweep : hint_range(0.02, 0.95) = 0.18;
uniform float reveal_soft = 0.1;
uniform float band_end : hint_range(0.05, 1.0) = 1.0;
uniform float band_power = 1.6;
uniform float edge_soft = 0.06;
uniform float toon_steps = 3.0;
uniform float toon_mix : hint_range(0.0, 1.0) = 0.6;
uniform float core_width : hint_range(0.0, 1.0) = 0.16;
uniform float core_glow = 1.5;
uniform float distort = 0.1;
uniform float distort_scale = 2.0;
uniform float erosion = 1.0;
uniform float erode_start : hint_range(0.0, 1.0) = 0.25;
uniform float trail_bias = 0.6;
uniform float inner_bias = 0.4;
uniform float feather = 0.45;
uniform float ramp_top : hint_range(0.1, 1.0) = 0.68;
uniform vec2 streak_scale = vec2(1.6, 7.0);
uniform float noise_speed = 0.8;
uniform float glints = 0.5;
uniform vec2 glint_cells = vec2(34.0, 5.0);
uniform vec4 edge_color : source_color = vec4(0.85, 0.95, 1.0, 1.0);
uniform float edge_glow = 1.4;
uniform float edge_on_fade : hint_range(0.0, 1.0) = 0.4;
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.55;

instance uniform float progress = 0.0;
instance uniform float power = 1.0;
instance uniform float seed = 0.0;

float slash_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float slash_glint(vec2 uv, float time) {
	vec2 g = uv * glint_cells;
	vec2 id = floor(g);
	vec2 f = fract(g) - 0.5;
	float h = slash_hash(id + seed);
	if (h < 0.78) {
		return 0.0;
	}
	vec2 o = vec2(slash_hash(id + 3.1), slash_hash(id + 7.7)) - 0.5;
	vec2 d = (f - o * 0.5) * vec2(glint_cells.y / glint_cells.x * 3.0, 1.0);
	float r = length(d);
	float cross_ = max(smoothstep(0.05, 0.0, abs(d.x)) * smoothstep(0.32, 0.0, abs(d.y)), smoothstep(0.05, 0.0, abs(d.y)) * smoothstep(0.32, 0.0, abs(d.x)));
	float twinkle = 0.5 + 0.5 * sin(time * 14.0 + h * 40.0);
	return (smoothstep(0.1, 0.0, r) + cross_ * 0.7) * twinkle;
}

vec4 crescent(vec2 uv, vec3 normal, vec3 view, float time) {
	float u = uv.x;
	float warp = texture(noise_tex, vec2(u * distort_scale + seed - time * noise_speed * 0.5, uv.y * 0.6 + seed * 0.3)).g - 0.5;
	float v = clamp(uv.y + warp * distort * (0.4 + uv.y), 0.0, 1.0);
	float head = smoothstep(0.0, sweep, progress) * (1.0 + reveal_soft);
	float reveal = smoothstep(head, head - reveal_soft, u);
	float vb = v / band_end;
	float body = pow(clamp(1.0 - vb, 0.0, 1.0), band_power) * smoothstep(0.0, edge_soft, v);
	float toon = floor(body * toon_steps + 0.5) / toon_steps;
	body = mix(body, max(toon, body * 0.35), toon_mix);
	float n = texture(noise_tex, vec2(u * streak_scale.x - progress * 0.9 + seed, v * streak_scale.y - time * noise_speed * 0.2)).r;
	float wear = clamp((progress - erode_start) / max(1.0 - erode_start, 0.01), 0.0, 1.0);
	wear *= wear;
	float thr = wear * (1.0 + erosion) + ((1.0 - u) * trail_bias + vb * inner_bias) * wear + pow(vb, 2.0) * feather - 0.08;
	float keep = smoothstep(thr, thr + 0.18, n);
	float rim = clamp(smoothstep(thr - 0.08, thr + 0.04, n) - keep, 0.0, 1.0) * step(0.001, wear);
	float core = smoothstep(core_width, core_width * 0.4, v) * smoothstep(0.0, edge_soft * 0.5, v);
	float star = slash_glint(vec2(u, v), time) * glints * smoothstep(0.95, 0.3, vb) * smoothstep(0.0, 0.25, u);
	float heat = pow(clamp(body * keep, 0.0, 1.0), 0.55);
	vec3 col = texture(ramp_tex, vec2(clamp(heat * ramp_top + 0.08, 0.0, 1.0), 0.5)).rgb;
	float a = body * keep * reveal * power;
	vec3 glow = col * a;
	glow += edge_color.rgb * (core * core_glow * keep + rim * edge_glow * smoothstep(1.0, 0.5, vb) + star * keep) * reveal * power;
	float facing = abs(dot(normalize(normal), normalize(view)));
	float side = mix(1.0, smoothstep(0.03, 0.35, facing), edge_on_fade);
	return vec4(glow * emission * (1.0 + SKY_NIGHT * night_glow_boost) * side, clamp((a + rim * reveal) * side, 0.0, 1.0) * alpha);
}
