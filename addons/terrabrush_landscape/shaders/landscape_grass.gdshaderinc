// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Shaders/landscape_grass.gdshaderinc
#define LANDSCAPE_FOLIAGE_DATA
#define LANDSCAPE_LAYER_WEIGHT
#ifndef GRASS_PLACEMENT_PASS
#define LANDSCAPE_NORMAL
#endif
#include "res://addons/terrabrush_landscape/shaders/landscape_sampling.gdshaderinc"

#ifndef GRASS_PLACEMENT_PASS
#include "res://addons/terrabrush_landscape/shaders/landscape_sky_light.gdshaderinc"
#include "res://addons/terrabrush_landscape/shaders/landscape_cloud_shadow.gdshaderinc"

#define grass_luma(c) dot((c), vec3(0.2126, 0.7152, 0.0722))

global uniform vec4 sky_horizon_color : source_color;
global uniform vec4 sky_top_color : source_color;
global uniform vec4 sky_sun_color : source_color;
global uniform vec4 sky_phase_weights;
global uniform vec3 sky_moon_dir;

global uniform sampler2D landscape_interaction : filter_linear, repeat_disable;
global uniform vec4 landscape_interaction_rect;
global uniform sampler2D landscape_ground : filter_linear, repeat_disable;
global uniform sampler2D landscape_ground_normal : filter_linear, repeat_disable;
global uniform vec4 landscape_ground_rect;
global uniform float landscape_wetness;
#endif

group_uniforms Placement;
uniform int source_kind = 0;
uniform int source_index = 0;
uniform float weight_min : hint_range(0.0, 1.0) = 0.15;
uniform float weight_max : hint_range(0.0, 1.0) = 0.6;
#ifndef GRASS_PLACEMENT_PASS
uniform bool use_brush_scale = false;
#endif
uniform float spacing = 0.35;
#ifndef GRASS_PLACEMENT_PASS
uniform float view_distance = 70.0;
uniform float lod_start = 22.0;
uniform float emission_distance = 45.0;

uniform float fade_start : hint_range(0.2, 0.95) = 0.6;
#endif
uniform float avoid_water = 0.02;
uniform int avoid_mask = -1;
uniform float avoid_mask_threshold = 0.4;

#ifndef GRASS_PLACEMENT_PASS
uniform float cluster_amount : hint_range(0.0, 1.0) = 0.0;
uniform float cluster_scale = 0.12;
#endif
uniform int water_count = 0;
uniform vec4 water_boxes[16];
uniform float water_levels[16];
#ifndef GRASS_PLACEMENT_PASS
uniform sampler2D placement_map : filter_nearest, repeat_disable;
#endif
uniform vec4 placement_rect = vec4(0.0);

group_uniforms Shape;
#ifndef GRASS_PLACEMENT_PASS
uniform float height_min = 0.35;
uniform float height_max = 0.8;
uniform float height_scale : hint_range(0.05, 4.0) = 1.0;
uniform float width_follow : hint_range(0.0, 1.0) = 0.5;
uniform float width = 0.08;
uniform float lean = 0.25;
uniform float sparse_shrink : hint_range(0.0, 1.0) = 0.45;
uniform bool mesh_shape = false;
uniform float mesh_height = 1.0;
#endif
group_uniforms Natural_Variation;

#ifndef GRASS_PLACEMENT_PASS
uniform float scale_min : hint_range(0.05, 4.0) = 1.0;
uniform float scale_max : hint_range(0.05, 4.0) = 1.0;
uniform float width_variation : hint_range(0.0, 1.0) = 0.0;
uniform float random_pitch : hint_range(0.0, 45.0) = 0.0;
uniform float align_to_normal : hint_range(0.0, 1.0) = 0.0;
uniform float z_offset_min = 0.0;
uniform float z_offset_max = 0.0;
#endif
group_uniforms Color;
#ifndef GRASS_PLACEMENT_PASS
uniform vec4 root_color : source_color = vec4(0.13, 0.27, 0.16, 1.0);
uniform vec4 tip_color : source_color = vec4(0.58, 0.78, 0.36, 1.0);
uniform float gradient_power : hint_range(0.2, 6.0) = 1.3;
uniform float gradient_offset : hint_range(-1.0, 1.0) = 0.0;
uniform bool use_color_ramp = false;
uniform sampler2D color_ramp : source_color, repeat_disable, hint_default_white;
uniform vec4 patch_color : source_color = vec4(0.82, 0.86, 0.42, 1.0);
uniform float patch_scale = 0.045;
uniform float patch_amount : hint_range(0.0, 1.0) = 0.35;
uniform bool use_variation_texture = false;
uniform sampler2D variation_noise : filter_linear, repeat_enable, hint_default_white;
uniform float blade_variation : hint_range(0.0, 1.0) = 0.2;
uniform vec4 tip_highlight : source_color = vec4(0.95, 0.98, 0.7, 1.0);
uniform float tip_highlight_amount : hint_range(0.0, 1.0) = 0.25;
uniform float root_ao : hint_range(0.0, 1.0) = 0.55;
uniform float sky_response : hint_range(0.0, 1.0) = 0.8;
#endif
group_uniforms Light;
#ifndef GRASS_PLACEMENT_PASS
uniform float terminator_position : hint_range(0.0, 1.0) = 0.42;
uniform float terminator_softness : hint_range(0.0, 0.5) = 0.22;
uniform vec4 sss_color : source_color = vec4(0.42, 0.62, 0.22, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.3, 0.4, 0.55, 1.0);
uniform float shadow_floor : hint_range(0.0, 1.0) = 0.3;

uniform float shadow_strength : hint_range(0.0, 1.0) = 0.45;
uniform float shadow_softness : hint_range(0.0, 1.0) = 0.6;
uniform vec4 band_warm : source_color = vec4(1.0, 0.9, 0.55, 1.0);
uniform float band_strength : hint_range(0.0, 1.0) = 0.35;
uniform float light_tint_strength : hint_range(0.0, 1.0) = 0.5;
uniform float transmit_strength : hint_range(0.0, 3.0) = 0.4;
uniform float transmit_power : hint_range(0.5, 8.0) = 3.0;
uniform float sky_ambient : hint_range(0.0, 1.0) = 0.25;
uniform float night_darken : hint_range(0.0, 1.0) = 0.35;
uniform vec4 moon_rim_color : source_color = vec4(0.62, 0.86, 1.0, 1.0);
uniform float moon_rim : hint_range(0.0, 1.0) = 0.22;
uniform vec4 sheen_color : source_color = vec4(1.0, 1.0, 0.8, 1.0);
uniform float sheen_strength : hint_range(0.0, 1.0) = 0.12;
uniform float normal_up : hint_range(0.0, 1.0) = 0.7;
#endif
group_uniforms Harmony;

#ifndef GRASS_PLACEMENT_PASS
uniform float mass_normal : hint_range(0.0, 1.0) = 0.55;
uniform vec4 shade_color : source_color = vec4(0.78, 0.5, 0.8, 1.0);
uniform float shade_harmony : hint_range(0.0, 1.0) = 0.75;
uniform float shade_lift : hint_range(0.0, 1.0) = 0.12;

uniform float depth_tone : hint_range(0.0, 1.0) = 0.45;
#endif
group_uniforms Bioluminescence;

#ifndef GRASS_PLACEMENT_PASS
uniform vec4 bio_color_a : source_color = vec4(0.45, 0.95, 1.0, 1.0);
uniform vec4 bio_color_b : source_color = vec4(0.85, 0.6, 1.0, 1.0);
uniform float bio_patches : hint_range(0.0, 2.0) = 0.9;
uniform float bio_trail : hint_range(0.0, 4.0) = 2.6;
uniform float bio_scale = 0.08;
uniform float bio_speed = 0.35;
#endif
group_uniforms Dew;

#ifndef GRASS_PLACEMENT_PASS
uniform vec4 dew_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);
uniform float dew_amount : hint_range(0.0, 4.0) = 0.35;
uniform float dew_density : hint_range(0.0, 1.0) = 0.035;
uniform float dew_scale = 46.0;
#endif
group_uniforms Golden_Hour;

#ifndef GRASS_PLACEMENT_PASS
uniform float golden_bathe : hint_range(0.0, 3.0) = 0.6;
uniform float golden_backlight : hint_range(0.0, 4.0) = 1.1;
uniform float golden_rim : hint_range(0.0, 2.0) = 0.45;
uniform float golden_noon : hint_range(0.0, 1.0) = 0.45;
#endif
group_uniforms Color_Script;

#ifndef GRASS_PLACEMENT_PASS
uniform float sky_rim : hint_range(0.0, 2.0) = 0.15;
uniform float day_warmth : hint_range(0.0, 1.0) = 0.1;
uniform float day_saturation : hint_range(0.0, 1.0) = 0.0;
uniform vec4 day_shadow_tint : source_color = vec4(0.62, 0.55, 0.95, 1.0);
uniform float night_bathe : hint_range(0.0, 2.0) = 0.7;
uniform float aerial_depth : hint_range(0.0, 1.0) = 0.38;
uniform float aerial_start = 12.0;
#endif
group_uniforms Ground_Match;
#ifndef GRASS_PLACEMENT_PASS
uniform bool ground_enabled = false;
uniform float ground_roughness = 1.0;
#endif
group_uniforms Ground_Blend;

#ifndef GRASS_PLACEMENT_PASS
uniform float root_blend : hint_range(0.0, 1.0) = 0.35;
uniform float root_blend_power : hint_range(0.3, 4.0) = 1.4;
uniform float ground_tint : hint_range(0.0, 1.0) = 0.12;
uniform float distance_blend : hint_range(0.0, 1.0) = 0.55;
uniform float contact_shade : hint_range(0.0, 0.5) = 0.08;
uniform float edge_width : hint_range(0.01, 1.0) = 0.6;
uniform float edge_shrink : hint_range(0.0, 1.0) = 0.6;
uniform float edge_ground : hint_range(0.0, 1.0) = 0.7;
uniform float light_match : hint_range(0.0, 1.0) = 1.0;
#endif
group_uniforms Contact_Shadow;

#ifndef GRASS_PLACEMENT_PASS
uniform float contact_strength : hint_range(0.0, 1.0) = 0.22;
uniform float contact_radius : hint_range(0.1, 4.0) = 1.4;
uniform int contact_count = 0;
uniform vec4 contact_casters[8];
#endif
group_uniforms Rain;

#ifndef GRASS_PLACEMENT_PASS
uniform float wet_darken : hint_range(0.0, 1.0) = 0.2;
uniform float wet_droop : hint_range(0.0, 0.5) = 0.12;
uniform float wet_shine : hint_range(0.0, 2.0) = 0.5;
#endif
group_uniforms Trail;
#ifndef GRASS_PLACEMENT_PASS
uniform vec4 trampled_color : source_color = vec4(0.22, 0.33, 0.14, 1.0);
uniform float trail_strength : hint_range(0.0, 1.0) = 0.65;
uniform float trail_darken : hint_range(0.0, 1.0) = 0.5;
#endif
group_uniforms Wind;
#ifndef GRASS_PLACEMENT_PASS
uniform vec2 wind_direction = vec2(1.0, 0.35);
uniform float wind_strength : hint_range(0.0, 2.0) = 0.45;
uniform float wind_speed : hint_range(0.0, 4.0) = 0.6;
uniform float wind_scale = 0.06;
uniform bool use_wind_textures = false;
uniform sampler2D wind_noise : filter_linear, repeat_enable, hint_default_black;
uniform sampler2D wind_noise_detail : filter_linear, repeat_enable, hint_default_black;
uniform int wind_blend_mode = 0;
uniform float wind_detail_scale = 0.15;
uniform float wind_detail_speed = 1.6;
uniform float wind_detail_blend : hint_range(0.0, 1.0) = 0.4;
uniform float flutter : hint_range(0.0, 1.0) = 0.2;
uniform float perspective_correction : hint_range(0.0, 1.0) = 0.25;
#endif
group_uniforms Hole_Fill;

#ifndef GRASS_PLACEMENT_PASS
uniform float hole_fill : hint_range(0.0, 1.0) = 1.0;
uniform float top_down_fill : hint_range(0.0, 1.0) = 0.35;
uniform float max_fill : hint_range(1.0, 4.0) = 2.8;
#endif
group_uniforms Interaction;
#ifndef GRASS_PLACEMENT_PASS
uniform float bend_strength : hint_range(0.0, 3.0) = 1.4;
uniform float flatten_strength : hint_range(0.0, 1.0) = 0.7;
uniform float flatten_angle : hint_range(0.0, 3.0) = 2.1;
#endif
#ifdef GRASS_TEXTURED
group_uniforms Texture;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, hint_default_white;
uniform float alpha_cut : hint_range(0.0, 1.0) = 0.5;
uniform float texture_tint : hint_range(0.0, 1.0) = 0.0;
#endif

#ifndef GRASS_PLACEMENT_PASS
float g_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float g_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(g_hash(i), g_hash(i + vec2(1.0, 0.0)), f.x), mix(g_hash(i + vec2(0.0, 1.0)), g_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
#endif
vec2 g_jitter(vec2 cell) {
	uvec2 v = uvec2(ivec2(cell)) * 1664525u + 1013904223u;
	v.x += v.y * 1664525u;
	v.y += v.x * 1664525u;
	v ^= v >> 16u;
	v.x += v.y * 1664525u;
	v.y += v.x * 1664525u;
	v ^= v >> 16u;
	return vec2(v >> 8u) / 16777216.0;
}

vec2 grass_source(vec3 p) {
	if (source_kind == 1) {
		return vec2(landscape_mask(p, source_index), 1.0);
	}
	if (source_kind == 2) {
		return vec2(1.0);
	}
	if (source_kind == 3) {
		vec3 uv = landscape_full_uv(p);
		vec4 f = uv.z < 0.0 ? vec4(0.0) : texture(LandscapeFoliage, uv);
		return vec2(f.r, f.a);
	}
	return vec2(landscape_layer_weight(p, source_index), 1.0);
}

#ifndef GRASS_PLACEMENT_PASS
float grass_cluster(vec2 p) {
	float cl = g_noise(p * cluster_scale) * 0.7 + g_noise(p * cluster_scale * 2.7 + 5.3) * 0.3;
	return mix(1.0, smoothstep(0.45, 0.75, cl), cluster_amount);
}
#endif
bool grass_place(inout vec3 base, out vec2 src, out float w) {
	src = grass_source(base);
	w = smoothstep(weight_min, weight_max, src.x);
	bool keep = landscape_inside(base) && !landscape_is_hole(base);
	if (keep && avoid_water > 0.0 && landscape_water_depth(base) > avoid_water) {
		keep = false;
	}
	if (keep && avoid_mask >= 0 && landscape_mask(base, avoid_mask) > avoid_mask_threshold) {
		keep = false;
	}
	if (keep) {
		base.y = landscape_height(base);
		for (int i = 0; i < 16; i++) {
			if (i >= water_count) {
				break;
			}
			vec4 b = water_boxes[i];
			if (base.x > b.x && base.z > b.y && base.x < b.z && base.z < b.w && base.y < water_levels[i] - 0.03) {
				keep = false;
			}
		}
	}
	return keep;
}

#ifdef GRASS_PLACEMENT_PASS
vec4 grass_place_texel(vec2 cell, vec2 j) {
	vec3 base = vec3(cell.x, 0.0, cell.y) * max(spacing, 0.01);
	base.xz += j * spacing * 0.95;
	vec2 src;
	float w;
	bool keep = grass_place(base, src, w);
	float hi = floor(base.y * 4.0) * 0.25;
	return vec4(hi, base.y - hi, keep ? w : 0.0, src.x);
}
#endif
#ifndef GRASS_PLACEMENT_PASS
float grass_wind(vec2 p, vec2 wd) {
	if (!use_wind_textures) {
		return g_noise(p * wind_scale - wd * TIME * wind_speed) * 2.0 - 0.6;
	}
	float primary = texture(wind_noise, p * wind_scale + TIME * wind_speed * wd * 0.05).r;
	float detail = texture(wind_noise_detail, p * wind_detail_scale - TIME * wind_detail_speed * wd * 0.03).r;
	float wave = primary;
	if (wind_blend_mode == 0) {
		wave = mix(primary, primary * detail, wind_detail_blend);
	} else if (wind_blend_mode == 1) {
		wave = mix(primary, primary + detail - 0.5, wind_detail_blend);
	} else {
		wave = mix(primary, detail, wind_detail_blend);
	}
	return wave * 2.0 - 1.0;
}

void grass_vertex(mat4 model, vec4 custom, vec3 cam, inout vec3 vertex, inout vec3 normal, vec2 uv, vec4 vcolor, out float v_tip, out vec3 v_base, out float v_press, out float v_rand, out float v_gust, out vec4 v_ground, out vec3 v_ground_n, out float v_shade) {
	vec3 base = model[3].xyz + vec3(custom.x, 0.0, custom.y);
	vec2 cell = floor(base.xz / max(spacing, 0.01) + 0.5);
	vec2 j = g_jitter(cell) - 0.5;
	base.xz += j * spacing * 0.95;
	float r = g_hash(cell + 3.7);
	v_rand = r;
	v_tip = 0.0;
	v_base = base;
	v_press = 0.0;
	v_gust = 0.0;
	v_ground = vec4(root_color.rgb, 0.0);
	v_ground_n = vec3(0.0, 1.0, 0.0);
	v_shade = 0.0;
	float dist = distance(cam.xz, base.xz);
	float lod = 1.0 - smoothstep(lod_start, view_distance, dist);
	float lod_keep = 0.15 + 0.85 * lod;
	bool keep = dist < view_distance && r < lod_keep;
	vec2 src = vec2(0.0, 1.0);
	float w = 0.0;
	if (keep) {
		bool ok = true;
		vec2 pc = cell - placement_rect.xy;
		if (placement_rect.w > 0.5 && pc.x >= 0.0 && pc.y >= 0.0 && pc.x < placement_rect.z && pc.y < placement_rect.z) {
			vec4 pd = texelFetch(placement_map, ivec2(pc), 0);
			base.y = pd.r + pd.g;
			w = pd.b;
			src.x = pd.a;
		} else {
			ok = grass_place(base, src, w);
		}
		if (cluster_amount > 0.0) {
			w *= grass_cluster(base.xz);
		}
		keep = ok && r < w * lod_keep;
	}
	if (!keep) {
		vertex = vec3(custom.x, -10000.0, custom.y);
		return;
	}
	if (abs(z_offset_max - z_offset_min) > 0.0 || abs(z_offset_min) > 0.0) {
		base.y += mix(z_offset_min, z_offset_max, g_hash(cell + 41.3));
	}
	v_base = base;
	bool g_in = false;
	if (ground_enabled && landscape_ground_rect.w > 0.5) {
		vec2 guv = (base.xz - landscape_ground_rect.xy) / landscape_ground_rect.z;
		if (guv.x > 0.0 && guv.y > 0.0 && guv.x < 1.0 && guv.y < 1.0) {
			v_ground.rgb = textureLod(landscape_ground, guv, 0.0).rgb;
			v_ground_n = normalize(textureLod(landscape_ground_normal, guv, 0.0).rgb * 2.0 - 1.0);
			g_in = true;
		}
	}
	for (int i = 0; i < 8; i++) {
		if (i >= contact_count) {
			break;
		}
		vec4 c = contact_casters[i];
		float r = c.w * contact_radius;
		float d = distance(base.xz, c.xz);
		float above = c.y - base.y;
		v_shade = max(v_shade, (1.0 - smoothstep(0.0, r, d)) * (1.0 - smoothstep(0.0, r, d)) * (1.0 - smoothstep(0.3, 2.5, above)) * step(-0.5, above));
	}

	float edge = source_kind == 2 ? 1.0 : smoothstep(0.0, edge_width, src.x);
	v_ground.a = max(max(smoothstep(lod_start * 0.6, view_distance, dist) * distance_blend, (1.0 - edge) * edge_ground), smoothstep(view_distance * fade_start, view_distance, dist));
	float t = mesh_shape ? clamp(vertex.y / max(mesh_height, 0.001), 0.0, 1.0) : 1.0 - clamp(uv.y, 0.0, 1.0);
	v_tip = 1.0 - clamp(uv.y, 0.0, 1.0);
	float fade = 1.0 - smoothstep(view_distance * (fade_start - 0.15 * r), view_distance, dist);
	float h = mix(height_min, height_max, g_hash(cell + 9.1)) * height_scale * mix(1.0 - sparse_shrink, 1.0, w) * fade;
	if (use_brush_scale) {
		h *= clamp(src.y, 0.0, 1.0);
	}
	h *= mix(1.0 - edge_shrink, 1.0, edge) * (1.0 - landscape_wetness * wet_droop);
	if (abs(scale_max - scale_min) > 0.0 || abs(scale_min - 1.0) > 0.0) {
		h *= mix(scale_min, scale_max, g_hash(cell + 21.7));
	}
	float wv = width_variation > 0.0 ? max(1.0 + (g_hash(cell + 33.1) * 2.0 - 1.0) * width_variation, 0.05) : 1.0;

	vec2 shear = vec2(0.0);
	if (align_to_normal > 0.0) {
		vec3 gn = g_in ? v_ground_n : landscape_normal(base);
		shear = gn.xz / max(gn.y, 0.35) * align_to_normal;
	}
	if (random_pitch > 0.0) {
		float ta = g_hash(cell + 51.9) * 6.2831;
		float pa = radians(random_pitch) * g_hash(cell + 57.3);
		shear += vec2(cos(ta), sin(ta)) * (pa + pa * pa * pa * 0.3333);
	}
	float yaw = g_hash(cell + 5.3) * 6.2831;
	vec2 rx = vec2(cos(yaw), sin(yaw));
	vec2 wd = normalize(wind_direction + vec2(0.0001));
	float blade = vcolor.r;
	float gust = grass_wind(base.xz, wd);
	v_gust = gust;
	float flick = sin(TIME * (2.5 + r * 2.0 + blade * 1.5) + (r + blade) * 6.2831) * flutter;
	vec2 bend = wd * (gust * wind_strength * mix(0.75, 1.25, blade) + flick * 0.3) + vec2(rx.y, -rx.x) * lean * (r - 0.5);
	float press = 0.0;
	vec2 fall = vec2(0.0);
	if (landscape_interaction_rect.w > 0.5) {
		vec2 iuv = (base.xz - landscape_interaction_rect.xy) / landscape_interaction_rect.z;
		if (iuv.x > 0.0 && iuv.y > 0.0 && iuv.x < 1.0 && iuv.y < 1.0) {
			vec4 f = texture(landscape_interaction, iuv);
			bend += f.rg * bend_strength;
			press = clamp(f.b, 0.0, 1.0) * flatten_strength;
			if (press > 0.005) {
				float e = 0.4 / landscape_interaction_rect.z;
				vec2 grad = vec2(
					texture(landscape_interaction, iuv + vec2(e, 0.0)).b - texture(landscape_interaction, iuv - vec2(e, 0.0)).b,
					texture(landscape_interaction, iuv + vec2(0.0, e)).b - texture(landscape_interaction, iuv - vec2(0.0, e)).b);
				float fa = g_hash(cell + 63.1) * 6.2831;
				vec2 rnd = vec2(cos(fa), sin(fa));
				vec2 away = -grad + f.rg * 0.3;
				float al = length(away);
				fall = normalize(mix(rnd, away / max(al, 0.0001), smoothstep(0.01, 0.12, al)) + rnd * 0.35 + vec2(0.0001));
			}
		}
	}
	v_press = press;
	float bl = length(bend);
	if (bl > 1.4) {
		bend *= 1.4 / bl;
		bl = 1.4;
	}
	float curve = pow(t, 1.6);
	vec2 to_cam = cam.xz - base.xz;
	float top_down = clamp((cam.y - base.y) / max(length(to_cam), 1.0), 0.0, 2.0);
	vec2 lean_cam = (length(to_cam) > 0.001 ? normalize(to_cam) : vec2(0.0)) * perspective_correction * 0.35 * top_down;
	vec3 local = vertex;
	vec3 world = base;
	if (mesh_shape) {
		float k = h / max(mesh_height, 0.001);
		vec3 rl = vec3(local.x * rx.x - local.z * rx.y, local.y, local.x * rx.y + local.z * rx.x) * k;

		rl.xz *= pow(max(height_scale, 0.05), -width_follow);
		float lod_fill = (custom.z > 0.0 ? custom.z : 1.0) * inversesqrt(max(lod_keep, 0.15));
		float view_fill = 1.0 + top_down_fill * clamp(top_down - 0.3, 0.0, 1.0);
		rl.xz *= mix(1.0, min(lod_fill * view_fill, max_fill), hole_fill) * wv;
		world += rl;
		world.xz += (bend + lean_cam) * curve * h + shear * rl.y;
		float droop = 1.0 - 0.42 * min(bl * bl, 1.0);
		world.y -= (1.0 - droop) * rl.y;
		if (press > 0.005) {

			float len = max(h * droop, 0.001);
			float u = max(rl.y * droop, 0.0);
			float th = max(press * flatten_angle * mix(0.85, 1.1, r), 0.0001);
			world.y += sin(th * u / len) * len / th - u;
			world.xz += fall * (1.0 - cos(th * u / len)) * len / th;
		}
	} else {
		vec2 side = rx * local.x * width / 0.1 * wv;
		float len = max(h * (1.0 - 0.42 * min(bl * bl, 1.0)), 0.001);
		float up_h = t * len;
		vec2 lay = vec2(0.0);
		if (press > 0.005) {
			float th = max(press * flatten_angle * mix(0.85, 1.1, r), 0.0001);
			lay = fall * (1.0 - cos(th * t)) * len / th;
			up_h = sin(th * t) * len / th;
		}
		world.xz += side + (bend + lean_cam) * curve * h + shear * up_h + lay;
		world.y += up_h + 0.01;
	}
	vertex = world - model[3].xyz;
	vec3 blade_n = normalize(vec3(-rx.y, 0.35, rx.x));
	normal = normalize(mix(blade_n, vec3(0.0, 1.0, 0.0), normal_up));
}

float grass_ground_k(float v_tip) {
	return pow(smoothstep(0.0, max(root_blend, 0.001), v_tip), root_blend_power);
}

vec3 grass_color(vec3 world, float v_tip, vec3 v_base, float v_press, float v_rand, float blade, vec4 ground, float shade) {
	float g = pow(clamp(1.0 - v_tip + gradient_offset, 0.0, 1.0), gradient_power);
	vec3 col = use_color_ramp ? texture(color_ramp, vec2(1.0 - g, 0.5)).rgb : mix(tip_color.rgb, root_color.rgb, g);
	float n = use_variation_texture ? texture(variation_noise, v_base.xz * patch_scale).r : g_noise(v_base.xz * patch_scale) * 0.7 + g_noise(v_base.xz * patch_scale * 3.1) * 0.3;
	col = mix(col, col * patch_color.rgb, smoothstep(0.35, 0.85, n) * patch_amount);
	col *= 1.0 + (v_rand - 0.5) * 0.3 + (blade - 0.5) * blade_variation;
	col += tip_highlight.rgb * smoothstep(0.7, 1.0, v_tip) * tip_highlight_amount;
	col = mix(col, trampled_color.rgb, v_press * trail_strength);
	col *= 1.0 - v_press * trail_darken;
	col *= mix(1.0 - root_ao, 1.0, smoothstep(0.0, 0.4, v_tip));
	vec3 deep = root_color.rgb * mix(vec3(1.0), shade_color.rgb, 0.5);
	col = mix(deep, col, mix(1.0 - depth_tone, 1.0, smoothstep(0.0, 0.65, v_tip)));
	col = sky_lit(col, sky_response);
	vec3 sky_tint = sky_top_color.rgb / max(max(sky_top_color.r, sky_top_color.g), max(sky_top_color.b, 0.001));
	col *= mix(vec3(1.0), sky_tint, sky_ambient * smoothstep(0.2, 1.0, v_tip));
	col *= mix(1.0, 1.0 - night_darken, SKY_NIGHT);
	float wl = grass_luma(col);
	col = mix(col, mix(vec3(wl), col, 1.25) * (1.0 - wet_darken), landscape_wetness);
	if (ground_enabled) {
		vec3 g = ground.rgb;
		float k = grass_ground_k(v_tip);
		float gl = max(grass_luma(g), 0.001);
		col = mix(col, col * mix(vec3(1.0), g / gl, 0.5), ground_tint);
		vec3 root = g * (1.0 - contact_shade * smoothstep(0.0, 1.0, k) * (1.0 - k) * 4.0);
		col = mix(root, col, k);
		col = mix(col, g, ground.a);
	}
	col *= 1.0 - shade * contact_strength * mix(1.0, 0.55, v_tip);
	return apply_cloud_shadow(col, world);
}

vec3 grass_day_color(vec3 col) {
	float d = clamp(sky_phase_weights.y, 0.0, 1.0);
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	vec3 sat = mix(vec3(l), col, 1.0 + day_saturation);
	return mix(col, clamp(sat, 0.0, 1.0), d);
}

vec3 grass_aerial(vec3 col, vec3 world, vec3 cam) {
	float d = distance(world.xz, cam.xz);
	float k = smoothstep(aerial_start, max(view_distance, aerial_start + 1.0), d) * aerial_depth;
	vec3 haze = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.25);
	haze = mix(haze, haze * 0.6 + sky_sun_color.rgb * 0.25, clamp(sky_phase_weights.x + sky_phase_weights.z, 0.0, 1.0));
	return mix(col, haze, k);
}

vec3 grass_emission(vec3 albedo, float v_tip, float v_gust, vec3 n_world, vec3 view_world, vec3 base, float press) {
	float day = 1.0 - SKY_NIGHT;
	float sheen = smoothstep(0.25, 0.95, v_gust) * smoothstep(0.4, 1.0, v_tip);
	vec3 e = sheen_color.rgb * sky_sun_color.rgb * sheen * sheen_strength * day * 0.5;
	float ndv = clamp(dot(n_world, view_world), 0.0, 1.0);
	float facing_moon = clamp(dot(normalize(sky_moon_dir + vec3(0.0, 0.0001, 0.0)), -view_world) * 0.5 + 0.5, 0.0, 1.0);
	e += sky_top_color.rgb * pow(1.0 - ndv, 3.0) * smoothstep(0.5, 1.0, v_tip) * landscape_wetness * wet_shine * mix(1.0, 0.4, SKY_NIGHT);
	e += moon_rim_color.rgb * pow(1.0 - ndv, 2.5) * smoothstep(0.3, 1.0, v_tip) * moon_rim * SKY_NIGHT * mix(0.5, 1.0, facing_moon);
	float day_w = clamp(sky_phase_weights.y, 0.0, 1.0);
	float tipc = smoothstep(0.35, 1.0, v_tip);

	e += sky_top_color.rgb * pow(1.0 - ndv, 3.0) * tipc * day_w * sky_rim;
	e += sky_sun_color.rgb * tipc * day_w * day_warmth * 0.15 * (0.6 + 0.4 * v_gust);

	float nb = smoothstep(0.4, 1.0, sky_phase_weights.w);
	e += mix(sky_top_color.rgb, moon_rim_color.rgb, 0.5) * tipc * tipc * nb * night_bathe * 0.22;
	float dew_sun = smoothstep(-0.02, 0.12, sky_sun_dir.y);
	float dew_w = clamp(sky_phase_weights.x * (1.0 - smoothstep(0.25, 0.6, sky_sun_dir.y)) + landscape_wetness * 0.5, 0.0, 1.0) * dew_sun;
	if (dew_w > 0.0 && dew_amount > 0.0) {
		vec3 dp = floor((base + n_world * 0.02) * dew_scale);
		float h1 = fract(sin(dot(dp.xz + v_tip * 3.0, vec2(12.9898, 78.233))) * 43758.5453);
		float drop = step(1.0 - dew_density, h1) * smoothstep(0.85, 0.99, v_tip);
		float twinkle = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(TIME * 1.2 + h1 * 60.0), 3.0);
		float facing = 0.4 + 0.6 * clamp(dot(normalize(sky_sun_dir + vec3(0.0, 0.0001, 0.0)), -view_world) * 0.5 + 0.5, 0.0, 1.0);
		e += mix(dew_color.rgb, sky_sun_color.rgb, 0.55) * drop * twinkle * facing * dew_w * dew_amount;
	}
	float night_w = smoothstep(0.5, 1.0, sky_phase_weights.w);
	if (night_w > 0.0) {
		vec2 q = base.xz * bio_scale;
		float n1 = g_noise(q + vec2(TIME * bio_speed * 0.2, 0.0));
		float n2 = g_noise(q * 2.3 - vec2(0.0, TIME * bio_speed * 0.15) + 4.1);
		float patch = smoothstep(0.5, 0.78, n1 * 0.65 + n2 * 0.35);
		float pulse = 0.6 + 0.4 * sin(TIME * 1.3 + n2 * 12.0);
		vec3 bio = mix(bio_color_a.rgb, bio_color_b.rgb, n2);
		float tipk = smoothstep(0.3, 0.95, v_tip);
		e += bio * tipk * night_w * (patch * pulse * bio_patches + clamp(press, 0.0, 1.0) * bio_trail);
	}
	return e;
}

void grass_light_blade(vec3 n, vec3 l, vec3 v, vec3 light_color, float attenuation, float v_tip, inout vec3 diffuse) {
	float a = mix(attenuation, smoothstep(0.0, 1.0, attenuation), shadow_softness);
	attenuation = mix(1.0, a, shadow_strength);
	float lit = (dot(n, l) * 0.5 + 0.5) * attenuation;
	vec3 shade_tint = mix(vec3(1.0), day_shadow_tint.rgb, clamp(sky_phase_weights.y, 0.0, 1.0) * 0.6);
	lit = max(lit, shadow_floor * 0.5);
	float soft = max(terminator_softness, 0.002);
	float la = smoothstep(terminator_position - soft, terminator_position + soft, lit);
	float depth = clamp((terminator_position - lit) / max(terminator_position, 0.001), 0.0, 1.0);
	vec3 sh = mix(sss_color.rgb, shadow_color.rgb, depth);
	sh = mix(sh, shade_color.rgb, shade_harmony);
	sh = mix(sh, vec3(1.0), shade_lift);
	sh = sky_shadow(sh, 1.0);
	vec3 tint = mix(sh * shade_tint, vec3(1.0), la);
	float band = smoothstep(soft, 0.0, abs(lit - terminator_position));
	tint = mix(tint, sky_terminator(band_warm.rgb, 1.0), band * (1.0 - la) * band_strength);
	float lum = dot(light_color, vec3(0.299, 0.587, 0.114));
	vec3 li = mix(vec3(lum), light_color, light_tint_strength) / PI;
	diffuse += tint * li;
	float back = pow(clamp(dot(v, -l), 0.0, 1.0), transmit_power);
	diffuse += back * transmit_strength * sss_color.rgb * li * attenuation * smoothstep(0.15, 1.0, v_tip);

	float golden = sky_phase_weights.x + sky_phase_weights.z + sky_phase_weights.y * golden_noon;
	float low_sun = 1.0 - smoothstep(0.15, 0.75, l.y);
	float bath = golden * mix(0.4, 1.0, low_sun) * attenuation * smoothstep(0.1, 1.0, v_tip);
	vec3 sun_col = light_color / PI;
	diffuse += sun_col * bath * golden_bathe * la * (0.6 + 0.4 * v_tip);
	diffuse += sun_col * bath * golden_backlight * pow(clamp(dot(v, -l), 0.0, 1.0), 2.0);
	diffuse += sun_col * bath * golden_rim * pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);
}

void grass_light(vec3 n, vec3 l, vec3 v, vec3 light_color, float attenuation, float v_tip, inout vec3 diffuse) {
	float match = ground_enabled ? (1.0 - grass_ground_k(v_tip)) * light_match : 0.0;

	float toon = smoothstep(-ground_roughness, max(ground_roughness, 0.01), dot(n, l)) * attenuation;
	vec3 ground_diffuse = toon * light_color / PI;
	vec3 blade = vec3(0.0);
	grass_light_blade(n, l, v, light_color, attenuation, v_tip, blade);
	diffuse += mix(blade, ground_diffuse, match);
}

void grass_light_any(vec3 n, vec3 l, vec3 v, vec3 light_color, float attenuation, float v_tip, bool directional, inout vec3 diffuse) {
	if (directional) {
		grass_light(n, l, v, light_color, attenuation, v_tip, diffuse);
		return;
	}
	vec3 local = vec3(0.0);
	grass_light(n, l, v, light_color, 1.0, v_tip, local);
	diffuse += local * attenuation;
}
#endif