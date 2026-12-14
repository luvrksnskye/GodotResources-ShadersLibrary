// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Ark/Shaders/ark_nebula_card.gdshader
shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform sampler2D card : source_color, filter_linear_mipmap;
uniform float brightness = 1.0;
uniform float opacity = 1.0;
uniform float flow = 0.004;
uniform float flow_speed = 0.02;
uniform vec3 tint : source_color = vec3(1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

void fragment() {
	vec2 w = vec2(vnoise(UV * 6.0 + TIME * flow_speed), vnoise(UV * 6.0 + 7.3 - TIME * flow_speed)) - 0.5;
	vec4 c = texture(card, UV + w * flow);
	ALBEDO = c.rgb * tint * brightness;
	ALPHA = c.a * opacity;
}
