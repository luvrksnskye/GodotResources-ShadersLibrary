// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_fire_cracks.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, fog_disabled;

uniform float inflate = 0.006;
uniform float width = 0.07;
uniform vec4 hot : source_color = vec4(1.0, 0.95, 0.82, 1.0);
uniform vec4 warm : source_color = vec4(1.0, 0.45, 0.3, 1.0);
uniform vec4 cool : source_color = vec4(0.5, 0.05, 0.12, 1.0);
uniform float emission = 2.3;
uniform float rim_glow = 0.22;

instance uniform float heat = 1.0;
instance uniform float cells = 5.0;
instance uniform float seed = 0.0;

varying vec3 v_obj;

vec3 hash3(vec3 p) {
	p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453123);
}

vec2 voronoi(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int z = -1; z <= 1; z++) {
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec3 g = vec3(float(x), float(y), float(z));
				vec3 r = g + hash3(i + g) - f;
				float d = dot(r, r);
				if (d < d1) {
					d2 = d1;
					d1 = d;
				} else if (d < d2) {
					d2 = d;
				}
			}
		}
	}
	return vec2(sqrt(d1), sqrt(d2));
}

void vertex() {
	v_obj = VERTEX;
	VERTEX += NORMAL * inflate;
}

void fragment() {
	vec3 p = v_obj * cells + vec3(seed);
	vec2 a = voronoi(p);
	vec2 b = voronoi(p * 2.3 + vec3(7.1, 3.3, 5.7));
	float w = width * mix(0.4, 1.0, heat);
	float crack = 1.0 - smoothstep(0.0, w, a.y - a.x);
	float fine = (1.0 - smoothstep(0.0, w * 0.55, b.y - b.x)) * 0.55;
	float mask = max(crack, fine);
	float patch = hash3(floor(p)).x;
	float h = clamp(heat * 1.3 - patch * 0.35, 0.0, 1.0);
	vec3 col = mix(cool.rgb, warm.rgb, smoothstep(0.0, 0.55, h));
	col = mix(col, hot.rgb, smoothstep(0.62, 1.0, h));
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = (col * mask * h + warm.rgb * rim * rim_glow * heat) * emission;
}
