// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Core/UI/Fx/ui_glitch.gdshader
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float amount = 0.0;
uniform float seed = 0.0;
uniform vec4 tint : source_color = vec4(1.0);

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float band = floor(uv.y * 34.0);
	float h = hash(band + seed * 17.3);
	float shift = h > 0.72 ? (h - 0.72) * 0.16 * amount * (hash(band * 3.1 + seed) > 0.5 ? 1.0 : -1.0) : 0.0;
	vec2 u = vec2(uv.x + shift, uv.y);
	float split = 0.007 * amount;
	vec3 c;
	c.r = texture(screen_tex, u + vec2(split, 0.0)).r;
	c.g = texture(screen_tex, u).g;
	c.b = texture(screen_tex, u - vec2(split, 0.0)).b;
	c *= mix(1.0, 0.86 + 0.14 * sin(uv.y * 960.0), amount);
	float block = step(0.94, hash(floor(uv.x * 22.0) + floor(uv.y * 13.0) * 7.0 + seed * 5.0));
	c = mix(c, tint.rgb, block * amount * 0.4);
	COLOR = vec4(c, 1.0);
}
