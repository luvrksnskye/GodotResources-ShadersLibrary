// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_sampling.gdshaderinc
#ifndef LANDSCAPE_SAMPLING
#define LANDSCAPE_SAMPLING

#ifdef LANDSCAPE_FOLIAGE_DATA
#define LANDSCAPE_SPLATMAPS
#endif
#ifdef LANDSCAPE_LAYER_WEIGHT
#ifndef LANDSCAPE_SPLATMAPS
#define LANDSCAPE_SPLATMAPS
#endif
#endif

uniform sampler2DArray HeightmapTextures : hint_default_black, repeat_disable;
uniform vec3 LandscapeOrigin;

#ifdef LANDSCAPE_SPLATMAPS
uniform sampler2DArray Splatmaps : repeat_disable;
uniform int LandscapeTextureCount = 0;
#endif

#ifdef LANDSCAPE_FOLIAGE_DATA
uniform sampler2DArray WaterTextures : hint_default_transparent, repeat_disable;
uniform sampler2DArray LandscapeMasks : hint_default_black, repeat_disable;
uniform sampler2DArray LandscapeFoliage : hint_default_black, repeat_disable;
uniform int LandscapeMaskCount = 0;
uniform bool LandscapeHasWater = false;
#endif

#include "res://addons/terrabrush/Resources/Shaders/zones_shader_include.gdshaderinc"

#define landscape_inside(world) (calculateZoneUV(landscape_local(world)).z >= 0.0)

vec3 landscape_local(vec3 world) {
	return world - LandscapeOrigin;
}

float landscape_height(vec3 world) {
	vec3 uv = calculateZoneUV(landscape_local(world));
	return uv.z < 0.0 ? 0.0 : texture(HeightmapTextures, uv).r + LandscapeOrigin.y;
}

#ifdef LANDSCAPE_FOLIAGE_DATA
bool landscape_is_hole(vec3 world) {
	vec3 uv = calculateZoneUV(landscape_local(world));
	return uv.z < 0.0 || texture(HeightmapTextures, uv).g > 0.0;
}
#endif
#ifdef LANDSCAPE_NORMAL
vec3 landscape_normal(vec3 world) {
	float e = (ZonesSize - 1.0) / max(ZonesSize / max(Resolution, 1.0) - 1.0, 1.0);
	float hl = landscape_height(world - vec3(e, 0.0, 0.0));
	float hr = landscape_height(world + vec3(e, 0.0, 0.0));
	float hb = landscape_height(world - vec3(0.0, 0.0, e));
	float hf = landscape_height(world + vec3(0.0, 0.0, e));
	return normalize(vec3(hl - hr, 2.0 * e, hb - hf));
}
#endif
#ifdef LANDSCAPE_SPLATMAPS
vec3 landscape_full_uv(vec3 world) {
	return Resolution > 1.0 ? calculateZoneUVResolution(landscape_local(world), false) : calculateZoneUV(landscape_local(world));
}
#endif
#ifdef LANDSCAPE_LAYER_WEIGHT
float landscape_layer_weight(vec3 world, int texture_index) {
	vec3 uv = landscape_full_uv(world);
	if (uv.z < 0.0) {
		return 0.0;
	}
	int per_zone = (LandscapeTextureCount + 3) / 4;
	vec4 s = texture(Splatmaps, vec3(uv.xy, float(texture_index / 4) + uv.z * float(per_zone)));
	return dot(s, vec4(equal(ivec4(texture_index % 4), ivec4(0, 1, 2, 3))));
}
#endif
#ifdef LANDSCAPE_FOLIAGE_DATA
float landscape_mask(vec3 world, int mask_index) {
	vec3 uv = landscape_full_uv(world);
	if (uv.z < 0.0 || LandscapeMaskCount <= 0) {
		return 0.0;
	}
	return texture(LandscapeMasks, vec3(uv.xy, uv.z * float(LandscapeMaskCount) + float(mask_index))).r;
}

float landscape_water_depth(vec3 world) {
	if (!LandscapeHasWater) {
		return 0.0;
	}
	vec3 uv = calculateZoneUV(landscape_local(world));
	return uv.z < 0.0 ? 0.0 : texture(WaterTextures, uv).r;
}
#endif
#endif
