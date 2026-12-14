// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_layer_view.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled, depth_test_default;

#include "res://addons/terrabrush/Resources/Shaders/clipmap_shader_include.gdshaderinc"

uniform sampler2DArray Splatmaps : repeat_disable;
uniform sampler2DArray LayerTextures : repeat_disable;
uniform sampler2DArray WaterTextures : hint_default_transparent, repeat_disable;
uniform float WaterFactor = 0.0;
uniform int view_kind = 0;
uniform int layer_index = 0;
uniform int layers_per_zone = 1;
uniform int splatmaps_per_zone = 1;
uniform vec4 tint : source_color = vec4(0.35, 0.75, 1.0, 0.7);
uniform float lift = 0.04;

varying vec3 world_vertex;

void vertex() {
	vec3 w;
	calculateVertex(MODEL_MATRIX, COLOR, VERTEX, w);
	world_vertex = w;
	if (WaterFactor > 0.0) {
		vec3 zuv = calculateZoneUV(w);
		if (zuv.z >= 0.0) {
			VERTEX.y -= texture(WaterTextures, zuv).r * WaterFactor;
		}
	}
	VERTEX.y += lift;
}

void fragment() {
	vec3 zuv = calculateZoneUV(world_vertex);
	if (zuv.z < 0.0 || texture(HeightmapTextures, zuv).g > 0.0) {
		discard;
	}
	vec3 fuv = Resolution > 1.0 ? calculateZoneUVResolution(world_vertex, false) : zuv;
	float v = 0.0;
	if (view_kind == 0) {
		int s = layer_index / 4;
		int c = layer_index % 4;
		vec4 sp = texture(Splatmaps, vec3(fuv.xy, float(s) + fuv.z * float(splatmaps_per_zone)));
		v = sp[c];
	} else if (view_kind == 1) {
		v = texture(LayerTextures, vec3(fuv.xy, fuv.z * float(layers_per_zone) + float(layer_index))).r;
	} else {
		v = texture(WaterTextures, zuv).r;
	}

	float bands = smoothstep(0.42, 0.5, fract(v * 4.0)) * 0.12;
	ALBEDO = mix(tint.rgb * 0.35, tint.rgb, v);
	ALPHA = clamp(v * tint.a + bands * step(0.02, v), 0.0, 1.0);
}
