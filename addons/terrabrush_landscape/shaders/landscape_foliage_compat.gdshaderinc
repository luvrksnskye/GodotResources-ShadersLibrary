// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_foliage_compat.gdshaderinc
uniform vec3 GlobalPosition;
uniform vec3 OffsetPosition;
uniform float InitialCellWidth = 1.0;
uniform int LODRowsPerLevel = 10;
uniform int LODLevels = 5;
uniform float WindStrength = 0.1;
uniform vec4 FoliageAlbedo: source_color = vec4(1.0);
uniform sampler2DArray FoliageAlbedoTextures: source_color, hint_default_white, repeat_disable;
uniform sampler2DArray FoliageAlbedoTexturesNearest: source_color, hint_default_white, repeat_disable, filter_nearest_mipmap;
uniform int FoliageNumberOfTexture;
uniform bool UseGroundColor = true;
uniform vec3 MeshScale = vec3(1.0);
uniform bool UseBrushScale = true;
uniform sampler2D ScaleNoiseTexture: hint_default_white;
uniform float RandomPlacementRange = 2.0;
uniform int[100] ApplyOnTextureIndexes;
uniform int NumberOfTexturesToApplyOn = 0;
uniform bool NearestFilter = false;

uniform sampler2DArray HeightmapTextures: hint_default_black, repeat_disable;
uniform sampler2DArray FoliageTextures : hint_default_black, repeat_disable;
uniform sampler2D NoiseTexture : hint_default_transparent, repeat_disable;

uniform sampler2DArray Textures : source_color;
uniform sampler2DArray ColorTextures: hint_default_transparent, repeat_disable;
uniform sampler2DArray Splatmaps : repeat_disable;
uniform int TextureDetail;
uniform int NumberOfTextures;

uniform sampler2DArray WaterTextures : hint_default_transparent, repeat_disable;
uniform float WaterFactor;

uniform vec3 LandscapeOrigin;
uniform float LandscapeViewDistance = 120.0;
uniform float LandscapeBendStrength = 1.2;
uniform float LandscapeFlatten = 0.6;
uniform float LandscapeBendHeight = 1.0;
uniform bool LandscapeHasWater = false;
uniform int water_count = 0;
uniform vec4 water_boxes[16];
uniform float water_levels[16];

global uniform sampler2D landscape_interaction : filter_linear, repeat_disable;
global uniform vec4 landscape_interaction_rect;

#include "res://addons/terrabrush/Resources/Shaders/zones_shader_include.gdshaderinc"

vec3 hash_noise_range(vec3 p) {
	p *= mat3(vec3(127.1, 311.7, -53.7), vec3(269.5, 183.3, 77.1), vec3(-301.7, 27.3, 215.3));
	return 2.0 * fract(fract(p) * 4375.55) - 1.;
}

mat3 rotateZ(float theta) {
	float cosa = cos(theta);
	float sina = sin(theta);
	return mat3(vec3(cosa, -sina, 0.0), vec3(sina, cosa, 0.0), vec3(0.0, 0.0, 1.0));
}

mat3 rotateY(float theta) {
	float cosa = cos(theta);
	float sina = sin(theta);
	return mat3(vec3(cosa, 0.0, sina), vec3(0.0, 1.0, 0.0), vec3(-sina, 0.0, cosa));
}

mat3 rotateX(float theta) {
	float cosa = cos(theta);
	float sina = sin(theta);
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cosa, -sina), vec3(0.0, sina, cosa));
}

bool calculateTexturePresence(vec3 zoneUV) {
	float splatmapLayers = (zoneUV.z * ceil(float(NumberOfTextures) / 4.0));
	for (int i = 0; i < NumberOfTexturesToApplyOn; i++) {
		int textureIndex = ApplyOnTextureIndexes[i];
		vec3 splatmapUV = vec3(zoneUV.x, zoneUV.y, floor(float(textureIndex / 4)) + splatmapLayers);
		int channelIndex = textureIndex % 4;
		vec4 currentSplatmap = texture(Splatmaps, splatmapUV);
		if (currentSplatmap[channelIndex] > 0.2) {
			return true;
		}
	}
	return false;
}

vec4 calculateGroundColor(vec3 zoneUV) {
	vec4 resultTexture = vec4(0.0);
	float splatmapLayers = (zoneUV.z * ceil(float(NumberOfTextures) / 4.0));
	for (int i = 0; i < NumberOfTextures; i++) {
		vec3 textureUV = vec3(zoneUV.x * float(TextureDetail), zoneUV.y * float(TextureDetail), float(i));
		vec3 splatmapUV = vec3(zoneUV.x, zoneUV.y, floor(float(i / 4)) + splatmapLayers);
		vec4 currentSplatmap = texture(Splatmaps, splatmapUV);
		float channelValue = currentSplatmap[i % 4];
		if (channelValue <= 0.0001) {
			continue;
		}
		resultTexture += texture(Textures, textureUV) * channelValue;
	}
	vec4 color = texture(ColorTextures, zoneUV);
	return vec4(mix(resultTexture.rgb, color.rgb, color.a), 1.0);
}

void landscape_foliage_vertex(mat4 model, vec4 custom, vec3 cam, inout vec3 vertex, inout vec3 normal, inout vec4 color, out vec3 instancePosition) {
	vec3 grid = model[3].xyz + vec3(custom.x, 0.0, custom.y);
	vec3 particlePosition = vec3(grid.x, 0.0, grid.z) - LandscapeOrigin;
	instancePosition = particlePosition + vec3(LandscapeOrigin.x, 0.0, LandscapeOrigin.z);
	if (distance(cam.xz, grid.xz) > LandscapeViewDistance) {
		vertex = vec3(0.0);
		return;
	}
	vec3 worldVertex = vec3(particlePosition.x, 0, particlePosition.z);
	vec3 foliageZoneUV = calculateZoneUVResolution(worldVertex, false);
	vec4 noiseTextureValue = texture(NoiseTexture, foliageZoneUV.xy);
	vec3 noiseRandom = hash_noise_range(noiseTextureValue.rgb);
	particlePosition.x += mix(-RandomPlacementRange, RandomPlacementRange, noiseRandom.x);
	particlePosition.z += mix(-RandomPlacementRange, RandomPlacementRange, noiseRandom.z);
	worldVertex = vec3(particlePosition.x, 0, particlePosition.z);
	foliageZoneUV = calculateZoneUVResolution(worldVertex, false);
	if (foliageZoneUV.z < 0.0) {
		vertex = vec3(0.0);
		return;
	}
	vec4 foliagePosition = texture(FoliageTextures, foliageZoneUV);
	bool foliagePresence = false;
	bool presenceByTexture = false;
	if (NumberOfTexturesToApplyOn > 0) {
		foliagePresence = calculateTexturePresence(foliageZoneUV);
		presenceByTexture = foliagePresence;
	}
	if (!foliagePresence) {
		foliagePresence = foliagePosition.x > 0.0;
	}
	if (!foliagePresence) {
		vertex = vec3(0.0);
		return;
	}
	vec3 heightmapZoneUV = foliageZoneUV;
	if (Resolution > 1.0) {
		heightmapZoneUV = calculateZoneUV(worldVertex);
	}
	vec4 heightMapPosition = texture(HeightmapTextures, heightmapZoneUV);
	if (heightMapPosition.g > 0.0) {
		vertex = vec3(0.0);
		return;
	}
	float height = heightMapPosition.x;
	if (LandscapeHasWater && WaterFactor > 0.0) {
		height -= texture(WaterTextures, heightmapZoneUV).x * WaterFactor;
	}
	particlePosition.y = height;
	vec3 ground = particlePosition + LandscapeOrigin;
	for (int i = 0; i < 16; i++) {
		if (i >= water_count) {
			break;
		}
		vec4 b = water_boxes[i];
		if (ground.x > b.x && ground.z > b.y && ground.x < b.z && ground.z < b.w && ground.y < water_levels[i] - 0.03) {
			vertex = vec3(0.0);
			return;
		}
	}
	vertex *= MeshScale;
	if (UseBrushScale && !presenceByTexture) {
		vertex *= foliagePosition.a;
	}
	vertex *= texture(ScaleNoiseTexture, foliageZoneUV.xy).r;
	vertex += particlePosition;
	float randomValue = hash_noise_range(instancePosition - vec3(LandscapeOrigin.x, 0.0, LandscapeOrigin.z)).x;
	float windDirection = randomValue > 0.5 ? sin(TIME) : cos(TIME);
	windDirection *= randomValue * WindStrength;
	vertex = ((vertex - particlePosition) * rotateX(windDirection)) + particlePosition;
	mat3 randomRotationMat = rotateY(mix(0.0, radians(360.0), randomValue));
	vertex = ((vertex - particlePosition) * randomRotationMat) + particlePosition;
	normal *= randomRotationMat;
	if (UseGroundColor) {
		color = calculateGroundColor(foliageZoneUV);
	}
	vec3 world = vertex + LandscapeOrigin;
	vec3 base = particlePosition + LandscapeOrigin;
	if (landscape_interaction_rect.w > 0.5) {
		vec2 iuv = (base.xz - landscape_interaction_rect.xy) / landscape_interaction_rect.z;
		if (iuv.x > 0.0 && iuv.y > 0.0 && iuv.x < 1.0 && iuv.y < 1.0) {
			vec4 f = texture(landscape_interaction, iuv);
			float up = max(world.y - base.y, 0.0);
			float tip = clamp(up / max(LandscapeBendHeight, 0.01), 0.0, 1.0);
			world.xz += f.rg * LandscapeBendStrength * tip * tip * up;
			float press = clamp(f.b, 0.0, 1.0) * LandscapeFlatten;
			if (press > 0.005) {

				float e = 0.4 / landscape_interaction_rect.z;
				vec2 grad = vec2(
					texture(landscape_interaction, iuv + vec2(e, 0.0)).b - texture(landscape_interaction, iuv - vec2(e, 0.0)).b,
					texture(landscape_interaction, iuv + vec2(0.0, e)).b - texture(landscape_interaction, iuv - vec2(0.0, e)).b);
				float fa = fract(sin(dot(base.xz, vec2(12.9898, 78.233))) * 43758.5453) * 6.2831;
				vec2 rnd = vec2(cos(fa), sin(fa));
				vec2 away = -grad + f.rg * 0.3;
				float al = length(away);
				vec2 fall = normalize(mix(rnd, away / max(al, 0.0001), smoothstep(0.01, 0.12, al)) + rnd * 0.35 + vec2(0.0001));
				float len = max(LandscapeBendHeight, 0.05);
				float th = max(press * 2.1, 0.0001);
				float uu = min(up, len);
				float extra = max(up - len, 0.0);
				world.y = base.y + sin(th * uu / len) * len / th + cos(th) * extra;
				world.xz += fall * ((1.0 - cos(th * uu / len)) * len / th + sin(th) * extra);
			}
		}
	}
	vertex = world - model[3].xyz;
}

void calculateFoliageFragment(vec2 uv, vec4 color, vec3 instancePosition, out vec3 albedo, out float alpha, out float alphaScissorThreshold, out float alphaAntiAliasingEdge) {
	vec4 albedoTexture = vec4(1.0);
	if (FoliageNumberOfTexture > 0) {
		float randomValue = hash_noise_range(instancePosition).x;
		float randomTexture = mix(0.0, float(FoliageNumberOfTexture - 1), randomValue);
		albedoTexture = NearestFilter ? texture(FoliageAlbedoTexturesNearest, vec3(uv.x, uv.y, randomTexture)) : texture(FoliageAlbedoTextures, vec3(uv.x, uv.y, randomTexture));
	}
	albedo = color.rgb * albedoTexture.rgb * FoliageAlbedo.rgb;
	alpha = FoliageAlbedo.a * albedoTexture.a;
	alphaScissorThreshold = 0.01;
	alphaAntiAliasingEdge = 0.5;
}
