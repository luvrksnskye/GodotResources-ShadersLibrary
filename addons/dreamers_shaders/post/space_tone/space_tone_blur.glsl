#[compute]
#version 450
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Space/Shaders/space_tone_blur.glsl

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D src_tex;
layout(rgba16f, set = 0, binding = 1) uniform restrict writeonly image2D dst_img;

layout(push_constant, std430) uniform Params {
	vec2 dst_size;
	float mode;
	float threshold;
	float sigma;
	float pad0;
	float pad1;
	float pad2;
} p;

void main() {
	ivec2 px = ivec2(gl_GlobalInvocationID.xy);
	if (px.x >= int(p.dst_size.x) || px.y >= int(p.dst_size.y)) {
		return;
	}
	vec2 uv = (vec2(px) + 0.5) / p.dst_size;
	vec2 texel = 1.0 / vec2(textureSize(src_tex, 0));
	vec3 c = vec3(0.0);
	if (p.mode < 1.5) {
		vec2 o = texel * 0.5;
		vec3 a = texture(src_tex, uv + vec2(-o.x, -o.y)).rgb;
		vec3 b = texture(src_tex, uv + vec2(o.x, -o.y)).rgb;
		vec3 d = texture(src_tex, uv + vec2(-o.x, o.y)).rgb;
		vec3 e = texture(src_tex, uv + vec2(o.x, o.y)).rgb;
		if (p.mode < 0.5) {
			a = max(a - p.threshold, vec3(0.0));
			b = max(b - p.threshold, vec3(0.0));
			d = max(d - p.threshold, vec3(0.0));
			e = max(e - p.threshold, vec3(0.0));
		}
		c = (a + b + d + e) * 0.25;
	} else {
		vec2 dir = p.mode < 2.5 ? vec2(texel.x, 0.0) : vec2(0.0, texel.y);
		int r = int(ceil(p.sigma * 3.0));
		float wsum = 0.0;
		for (int i = -r; i <= r; i++) {
			float w = exp(-float(i * i) / (2.0 * p.sigma * p.sigma));
			c += texture(src_tex, uv + dir * float(i)).rgb * w;
			wsum += w;
		}
		c /= wsum;
	}
	imageStore(dst_img, px, vec4(c, 1.0));
}
