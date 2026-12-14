// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Core/UI/Motion/word_reveal.gdshader
shader_type canvas_item;

uniform float t = 10.0;
uniform float seed = 0.0;
uniform float cell = 9.0;
uniform float fill_alpha = 0.1;
uniform float line_alpha = 0.3;
uniform float alpha_k = 1.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	if (t < 0.0) {
		COLOR = vec4(0.0);
	} else {
		float f = floor(t * 30.0);
		vec2 uv = UV;
		float a = 0.0;
		if (t < 0.15) {
			vec4 w = texture(TEXTURE, uv);
			float mask = max(w.r, w.g);
			float dot = step(length(fract(FRAGCOORD.xy / cell) - 0.5), 0.36);
			a = dot * mask * 0.55;
		} else if (t < 0.62) {
			float k = (t - 0.15) / 0.47;
			float band = floor(uv.y * 9.0 + hash(vec2(f, seed)) * 3.0);
			float shift = (hash(vec2(band, f + seed)) - 0.5) * 0.2 * (1.0 - k);
			float pass = mix(0.42, 0.0, k * k * (3.0 - 2.0 * k));
			vec4 w = texture(TEXTURE, vec2(uv.x + shift + pass, uv.y));
			float keep = step(0.0, uv.x + shift + pass) * step(uv.x + shift + pass, 1.0);
			a = max(w.r, w.g) * 0.42 * keep;
		} else if (t < 0.69) {
			float smear = 0.0;
			for (int i = 0; i < 6; i++) {
				vec4 w = texture(TEXTURE, uv + vec2(float(i) * 0.012, 0.0));
				smear = max(smear, max(w.r, w.g) * (1.0 - float(i) / 6.0));
			}
			a = smear * 0.4;
		} else {
			vec4 w = texture(TEXTURE, uv);
			a = w.r * fill_alpha + w.g * line_alpha;
		}
		COLOR = vec4(1.0, 1.0, 1.0, a * alpha_k);
	}
}
