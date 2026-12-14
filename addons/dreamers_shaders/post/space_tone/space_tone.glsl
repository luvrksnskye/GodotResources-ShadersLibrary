#[compute]
#version 450
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Space/Shaders/space_tone.glsl

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(rgba16f, set = 0, binding = 0) uniform restrict image2D color_img;
layout(set = 0, binding = 1) uniform sampler2D level0;
layout(set = 0, binding = 2) uniform sampler2D level1;
layout(set = 0, binding = 3) uniform sampler2D level2;
layout(set = 0, binding = 4) uniform sampler2D level3;

layout(push_constant, std430) uniform Params {
	vec2 size;
	float white;
	float whiten;
	vec4 weights;
	float vignette;
	float pad0;
	float pad1;
	float pad2;
} p;

void main() {
	ivec2 px = ivec2(gl_GlobalInvocationID.xy);
	if (px.x >= int(p.size.x) || px.y >= int(p.size.y)) {
		return;
	}
	vec2 uv = (vec2(px) + 0.5) / p.size;
	vec4 src = imageLoad(color_img, px);
	vec3 col = src.rgb;
	col += texture(level0, uv).rgb * p.weights.x + texture(level1, uv).rgb * p.weights.y;
	col += texture(level2, uv).rgb * p.weights.z + texture(level3, uv).rgb * p.weights.w;
	float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
	float lt = lum * (1.0 + lum / (p.white * p.white)) / (1.0 + lum);
	col *= lt / max(lum, 0.00001);
	float mx = max(col.r, max(col.g, col.b));
	col = mix(col, vec3(clamp(mx, 0.0, 1.0)), smoothstep(0.75, 1.6, mx) * p.whiten);
	vec2 q = vec2(uv.x - 0.5, (uv.y - 0.48) * 0.8);
	col *= 1.0 - p.vignette * smoothstep(0.45, 1.25, length(q) * 1.6);
	imageStore(color_img, px, vec4(col, src.a));
}
