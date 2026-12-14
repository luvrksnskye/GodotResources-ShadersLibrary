// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/star_trail.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec4 head_color : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform vec4 tail_color : source_color = vec4(0.72, 0.66, 1.0, 1.0);
uniform float brightness : hint_range(0.0, 6.0) = 0.8;

varying vec4 v_custom;

float t_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float t_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(t_hash(i), t_hash(i + vec2(1.0, 0.0)), f.x), mix(t_hash(i + vec2(0.0, 1.0)), t_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_custom = INSTANCE_CUSTOM;
}

void fragment() {

	float along = UV.y;
	float ndv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float core = pow(ndv, 4.0);
	float strands = t_noise(vec2(UV.x * 18.0 + v_custom.g * 9.0, along * 6.0 - TIME * 3.0));
	float frayed = mix(1.0, smoothstep(0.35, 0.75, strands), smoothstep(0.15, 0.8, along));
	float fade = pow(1.0 - along, 2.4);
	vec3 col = mix(head_color.rgb, tail_color.rgb, smoothstep(0.0, 0.7, along));
	ALBEDO = col * core * frayed * fade * brightness * clamp(v_custom.r, 0.0, 2.0);
}
