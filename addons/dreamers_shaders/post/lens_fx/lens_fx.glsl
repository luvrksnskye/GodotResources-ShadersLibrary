#[compute]
#version 450
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Ark/Shaders/ark_lens_fx.glsl

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D color_tex;
layout(set = 0, binding = 1) uniform sampler2D depth_tex;
layout(set = 0, binding = 2) uniform sampler2D glow_tex;
layout(rgba16f, set = 0, binding = 3) uniform image2D out_img;

layout(push_constant, std430) uniform Params {
	vec2 size;
	vec2 sun_uv;
	float mode;
	float sun_on;
	float rays;
	float flare;
	float threshold;
	float decay;
	float vignette;
	float grain;
	float time;
	float aspect;
	float pad0;
	float pad1;
} p;

float luma(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

float hash(vec2 v) {
	return fract(sin(dot(v, vec2(12.9898, 78.233))) * 43758.5453);
}

vec3 bright_sky(vec2 uv) {
	vec3 c = textureLod(color_tex, uv, 0.0).rgb;
	float d = textureLod(depth_tex, uv, 0.0).r;
	float sky = d <= 0.000001 ? 1.0 : 0.0;
	float b = max(luma(c) - p.threshold, 0.0);
	return c * (b / max(luma(c), 0.0001)) * sky;
}

void main() {
	ivec2 px = ivec2(gl_GlobalInvocationID.xy);
	if (px.x >= int(p.size.x) || px.y >= int(p.size.y)) {
		return;
	}
	vec2 uv = (vec2(px) + 0.5) / p.size;
	if (p.mode < 0.5) {
		vec3 acc = vec3(0.0);
		if (p.sun_on > 0.0 && p.rays > 0.0) {
			vec2 step_uv = (p.sun_uv - uv) / 48.0;
			vec2 s = uv + step_uv * hash(uv * p.size + p.time);
			float w = 1.0;
			for (int i = 0; i < 48; i++) {
				acc += bright_sky(s) * w;
				w *= p.decay;
				s += step_uv;
			}
			acc *= p.rays / 48.0;
		}
		if (p.sun_on > 0.0 && p.flare > 0.0) {
			vec2 axis = vec2(0.5) - p.sun_uv;
			float vis = luma(bright_sky(p.sun_uv)) > 0.0 ? 1.0 : 0.25;
			const float ghost_pos[5] = float[](0.45, 0.8, 1.15, 1.5, 2.1);
			const float ghost_size[5] = float[](0.035, 0.09, 0.05, 0.14, 0.06);
			const vec3 ghost_tint[5] = vec3[](vec3(0.6, 0.75, 1.0), vec3(0.75, 0.55, 1.0), vec3(1.0, 0.7, 0.5), vec3(0.45, 0.8, 0.9), vec3(0.9, 0.6, 1.0));
			for (int k = 0; k < 5; k++) {
				vec2 g = p.sun_uv + axis * ghost_pos[k] * 2.0;
				vec2 dv = (uv - g) * vec2(p.aspect, 1.0);
				float r = length(dv) / ghost_size[k];
				float disc = smoothstep(1.0, 0.75, r) * (0.35 + 0.65 * smoothstep(0.4, 1.0, r));
				acc += ghost_tint[k] * disc * 0.08 * p.flare * vis;
			}
			vec2 hv = (uv - vec2(0.5)) * vec2(p.aspect, 1.0);
			vec2 sv = (p.sun_uv - vec2(0.5)) * vec2(p.aspect, 1.0);
			float ring = abs(length(hv) - 0.42);
			acc += vec3(0.5, 0.65, 1.0) * exp(-ring * ring * 1800.0) * 0.03 * p.flare * vis * smoothstep(0.9, 0.2, length(sv));
			vec2 dsun = (uv - p.sun_uv) * vec2(p.aspect, 1.0);
			acc += vec3(0.8, 0.85, 1.0) * exp(-abs(dsun.y) * 260.0) * exp(-abs(dsun.x) * 3.0) * 0.12 * p.flare * vis;
		}
		imageStore(out_img, px, vec4(acc, 1.0));
	} else {
		vec4 c = imageLoad(out_img, px);
		vec3 add = textureLod(glow_tex, uv, 0.0).rgb;
		vec3 col = c.rgb + add;
		vec2 v = (uv - 0.5) * vec2(p.aspect, 1.0);
		col *= 1.0 - p.vignette * smoothstep(0.35, 1.05, length(v));
		float n = hash(uv * p.size + fract(p.time * 13.7) * 100.0) - 0.5;
		col *= 1.0 + n * p.grain;
		imageStore(out_img, px, vec4(col, c.a));
	}
}
