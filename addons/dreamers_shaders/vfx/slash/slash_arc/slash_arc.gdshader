// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_slash_arc.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

uniform sampler2D ramp_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D chroma_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform float across_center = 0.5;
uniform float across_half = 0.5;
uniform bool along_is_v = false;
uniform bool flip_along = false;
uniform float core_width = 0.08;
uniform float glow_width = 0.55;
uniform float emission = 3.5;
uniform float head_end : hint_range(0.05, 1.0) = 0.35;
uniform float tail_start : hint_range(0.0, 1.0) = 0.25;
uniform float softness = 0.18;
uniform float noise_scale = 6.0;
uniform float noise_bite = 0.55;
uniform float chroma_amount = 0.6;
uniform float taper = 0.6;
uniform float edge_on_fade : hint_range(0.0, 1.0) = 0.85;
uniform float glow_falloff = 2.4;

instance uniform float progress = 0.0;
instance uniform float power = 1.0;

void fragment() {
	float along = along_is_v ? UV.y : UV.x;
	along = flip_along ? 1.0 - along : along;
	float across_raw = along_is_v ? UV.x : UV.y;
	float across = clamp(abs(across_raw - across_center) / max(across_half, 0.0001), 0.0, 1.0);

	float head = clamp(progress / head_end, 0.0, 1.0) * (1.0 + softness);
	float tail = clamp((progress - tail_start) / max(1.0 - tail_start, 0.001), 0.0, 1.0) * (1.0 + softness);
	float span = smoothstep(head, head - softness, along) * smoothstep(tail - softness, tail, along);
	float local = clamp((along - tail) / max(head - tail, 0.001), 0.0, 1.0);

	float width_shape = mix(1.0, local, taper);
	float core = smoothstep(core_width * width_shape, 0.0, across);
	float glow = exp(-glow_falloff * across / max(glow_width * max(width_shape, 0.15), 0.01)) * smoothstep(1.0, 0.6, across);

	float n = texture(noise_tex, vec2(along * noise_scale - TIME * 1.5, across * 1.5)).g;
	float bite = smoothstep(noise_bite * (1.0 - local), noise_bite * (1.0 - local) + 0.25, n + local * 0.5);

	float intensity = (core * 1.6 + glow * 0.8) * span * bite * power;
	vec3 base = texture(ramp_tex, vec2(clamp(core * 0.6 + glow * 0.4 + local * 0.2, 0.0, 1.0), 0.5)).rgb;
	vec3 fringe = texture(chroma_tex, vec2(clamp(across * 1.2, 0.0, 1.0), 0.5)).rgb;
	vec3 col = mix(base, fringe, chroma_amount * smoothstep(0.3, 0.9, across) * glow);
	ALBEDO = col * intensity * emission;
	ALBEDO *= 1.0 + SKY_NIGHT * night_glow_boost;
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO *= mix(1.0, smoothstep(0.05, 0.45, facing), edge_on_fade);
	ALPHA = 1.0;
}
