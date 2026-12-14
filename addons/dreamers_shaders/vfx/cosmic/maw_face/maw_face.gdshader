// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_maw_face.gdshader
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec4 neon : source_color = vec4(1.0, 0.32, 0.85, 1.0);
uniform vec4 neon_cold : source_color = vec4(0.45, 0.65, 1.0, 1.0);
uniform vec4 white : source_color = vec4(1.0, 0.96, 1.0, 1.0);
uniform float core_frac = 0.3;
uniform float emission = 2.6;
instance uniform float power = 1.0;
instance uniform float seed = 0.0;

void vertex() {
	mat4 face = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	vec3 scale = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * face * mat4(vec4(scale.x, 0.0, 0.0, 0.0), vec4(0.0, scale.y, 0.0, 0.0), vec4(0.0, 0.0, scale.z, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 3.7) * 43758.5453);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p) / core_frac;
	float a = atan(p.y, p.x);
	vec3 col = vec3(0.0);
	if (r < 0.97) {
		float spin = TIME * 0.6;
		vec2 q = mat2(vec2(cos(spin), -sin(spin)), vec2(sin(spin), cos(spin))) * p / core_frac;
		vec2 cell = floor(q * 10.0);
		vec2 in_cell = fract(q * 10.0) - 0.5 - (vec2(hash(cell + 5.0), hash(cell + 9.0)) - 0.5) * 0.6;
		float dot_shape = 1.0 - smoothstep(0.03, 0.09, length(in_cell));
		float star = step(0.965, hash(cell)) * dot_shape * (0.4 + 0.6 * sin(TIME * 6.0 + hash(cell + 2.0) * 40.0));
		col += white.rgb * max(star, 0.0);
	}
	float rim = exp(-abs(r - 1.0) * 26.0);
	col += mix(neon.rgb, white.rgb, exp(-abs(r - 1.0) * 70.0)) * rim * 1.6;
	for (int i = 0; i < 3; i++) {
		float ph = fract(TIME * 0.9 + float(i) / 3.0 + seed);
		float ring_r = mix(3.1, 1.05, ph * ph);
		float ring = exp(-abs(r - ring_r) * 55.0) * smoothstep(0.0, 0.15, ph) * (1.0 - smoothstep(0.85, 1.0, ph));
		col += mix(neon_cold.rgb, neon.rgb, ph) * ring * 1.1;
	}
	float lane_pos = (a / TAU + 0.5) * 140.0;
	float lane = hash(vec2(floor(lane_pos), 7.0));
	float thin = 1.0 - smoothstep(0.06, 0.16, abs(fract(lane_pos) - 0.5));
	float fallv = fract(r * 0.45 + TIME * 2.2 + lane * 5.0);
	float lines = step(0.82, lane) * thin * smoothstep(0.0, 0.05, fallv) * (1.0 - smoothstep(0.08, 0.3, fallv)) * smoothstep(1.15, 1.5, r) * (1.0 - smoothstep(2.6, 3.3, r));
	col += mix(white.rgb, neon.rgb, 0.4) * lines * 1.3;
	ALBEDO = col * emission * power;
}
