// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Core/SkyTime/Shaders/cloud_shadow.gdshaderinc
#ifndef CLOUD_SHADOW_INC
#define CLOUD_SHADOW_INC
uniform vec4 sky_cloud_shadow = vec4(0.0, 0.012, 2.5, 0.42);
uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);

float cs_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float cs_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(cs_hash(i), cs_hash(i + vec2(1.0, 0.0)), f.x), mix(cs_hash(i + vec2(0.0, 1.0)), cs_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float cloud_shadow(vec3 world_pos) {
	if (sky_cloud_shadow.x <= 0.001) {
		return 0.0;
	}
	vec3 s = normalize(sky_sun_dir + vec3(0.0, 0.0001, 0.0));
	vec2 p = world_pos.xz + s.xz / max(s.y, 0.25) * 120.0;
	p += vec2(1.0, 0.35) * TIME * sky_cloud_shadow.z;
	p *= sky_cloud_shadow.y;
	float n = cs_noise(p) * 0.6 + cs_noise(p * 2.3 + 7.1) * 0.3 + cs_noise(p * 5.1 + 3.7) * 0.1;
	float thr = mix(0.68, 0.32, sky_cloud_shadow.w);
	return smoothstep(thr - 0.05, thr + 0.09, n) * sky_cloud_shadow.x;
}

vec3 apply_cloud_shadow(vec3 col, vec3 world_pos) {
	float sh = cloud_shadow(world_pos);
	return col * mix(vec3(1.0), vec3(0.62, 0.68, 0.94), sh);
}
#endif
