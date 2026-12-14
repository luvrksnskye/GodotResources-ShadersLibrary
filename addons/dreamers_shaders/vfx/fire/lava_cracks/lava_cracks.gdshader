// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_lava_cracks.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float cells = 6.0;
uniform float width = 0.085;
uniform float open_time = 0.12;
uniform vec4 hot : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform vec4 warm : source_color = vec4(1.0, 0.5, 0.32, 1.0);
uniform vec4 cool : source_color = vec4(0.55, 0.06, 0.12, 1.0);
uniform float emission = 3.0;

instance uniform float progress = 0.0;
instance uniform float seed = 0.0;

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

vec2 voronoi(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 r = g + hash2(i + g) - f;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec2(sqrt(d1), sqrt(d2));
}

void fragment() {
	vec2 uv = UV - 0.5;
	float r = length(uv) * 2.0;
	vec2 warp = texture(noise_tex, uv * 1.3 + vec2(seed)).rg - 0.5;
	vec2 p = uv * cells * mix(1.6, 0.8, r) + warp * 0.9 + vec2(seed * 3.1);
	vec2 v = voronoi(p);
	float edge = v.y - v.x;
	float open = smoothstep(0.0, open_time, progress);
	float inside = 1.0 - smoothstep(open * 1.05 - 0.12, open * 1.05, r);
	float cooling = clamp((progress - open_time) / max(1.0 - open_time, 0.01), 0.0, 1.0);
	float w = width * mix(1.5, 0.55, r) * mix(1.0, 0.45, cooling);
	float crack = (1.0 - smoothstep(0.0, w, edge)) * inside;
	float heat = (1.0 - cooling) * (1.0 - r * 0.55);
	vec3 col = mix(cool.rgb, warm.rgb, smoothstep(0.0, 0.45, heat));
	col = mix(col, hot.rgb, smoothstep(0.55, 0.95, heat));
	float pool = exp(-r * r * 22.0) * heat * 0.35 * inside;
	float rim = 1.0 - smoothstep(0.8, 1.0, r);
	ALBEDO = (col * crack * (0.35 + heat * 0.9) + hot.rgb * pool) * emission * rim;
}
