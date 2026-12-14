// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/tree_leaves.gdshader
shader_type spatial;
render_mode cull_disabled, specular_disabled, depth_draw_opaque;

#define TREE_CARDS
#include "res://addons/dreamers_shaders/environment/foliage/tree_cards/tree_foliage.gdshaderinc"

void vertex() {
	v_rand = COLOR.r;
	v_depth = COLOR.g;
	v_h = clamp(VERTEX.y / max(crown_height, 0.01), 0.0, 1.0);
	v_radial = clamp(length(VERTEX.xz) / max(crown_radius, 0.01), 0.0, 1.0);
	VERTEX = foliage_card(VERTEX, NORMAL, UV, v_rand, COLOR.b, MODEL_MATRIX, MAIN_CAM_INV_VIEW_MATRIX);
	VERTEX = foliage_sway(VERTEX, NORMAL, UV, MODEL_MATRIX, v_rand, v_h, v_radial, flutter);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 px = UV * vec2(textureSize(leaf_mask, 0));
	float mip = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px)))));
	vec3 face = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	float edge = abs(dot(face, normalize(-VERTEX))) + (v_rand - 0.5) * 0.08;
	ALPHA = texture(leaf_mask, UV).r * (1.0 + mip * far_keep) * smoothstep(edge_fade_start, edge_fade_end, edge);
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	ALBEDO = foliage_albedo(v_h, v_rand, v_depth, v_world, 1.0);
	EMISSION = foliage_emission(NORMAL, INV_VIEW_MATRIX, CAMERA_POSITION_WORLD, v_world, v_depth);
	ROUGHNESS = 0.9;
}
