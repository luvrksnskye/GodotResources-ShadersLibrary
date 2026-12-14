// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Water/Shaders/waterfall_mist.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, shadows_disabled, unshaded;

group_uniforms color;
uniform vec4 mist_color : source_color = vec4(0.95, 0.98, 1.0, 1.0);
uniform vec4 mist_shadow_color : source_color = vec4(0.78, 0.88, 0.98, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.55;
uniform float brightness : hint_range(0.5, 2.5) = 1.2;
group_uniforms;

group_uniforms sky;
uniform vec4 sky_phase_weights = vec4(0.0, 1.0, 0.0, 0.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;
group_uniforms;

group_uniforms palettes;
uniform vec4 mist_dawn : source_color = vec4(0.98, 0.88, 0.85, 1.0);
uniform vec4 mist_noon : source_color = vec4(0.95, 0.98, 1.0, 1.0);
uniform vec4 mist_dusk : source_color = vec4(0.95, 0.78, 0.82, 1.0);
uniform vec4 mist_night : source_color = vec4(0.42, 0.55, 0.78, 1.0);
group_uniforms;

group_uniforms noise;
uniform sampler2D noise_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 noise_tiling_a = vec2(0.6, 0.6);
uniform vec2 noise_tiling_b = vec2(1.4, 1.4);
uniform vec2 noise_speed_a = vec2(0.08, 0.04);
uniform vec2 noise_speed_b = vec2(-0.06, 0.09);
uniform float noise_contrast : hint_range(0.5, 4.0) = 1.6;
group_uniforms;

group_uniforms shape;
uniform float height_curve_strength : hint_range(0.0, 1.0) = 1.0;
uniform float density_peak : hint_range(0.0, 1.0) = 0.3;
uniform float profile_softness : hint_range(0.05, 0.6) = 0.35;
group_uniforms;

group_uniforms soft_particles;
uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform float soft_fade_distance : hint_range(0.0, 3.0) = 0.8;
group_uniforms;

group_uniforms distance_fade;
uniform float fade_start_distance : hint_range(0.0, 100.0) = 50.0;
uniform float fade_end_distance : hint_range(10.0, 500.0) = 250.0;
group_uniforms;

group_uniforms glow;
uniform float self_glow : hint_range(0.0, 1.0) = 0.25;
group_uniforms;

varying vec2 v_uv;
varying vec3 v_world_pos;
varying vec3 v_view_pos;
varying vec4 v_part_color;

void vertex() {
	v_uv = UV;
	v_part_color = COLOR;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_view_pos = (VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME;
	vec2 uv = v_uv;

	vec2 uv_a = uv * noise_tiling_a + t * noise_speed_a;
	vec2 uv_b = uv * noise_tiling_b + t * noise_speed_b;
	float n_a = texture(noise_texture, uv_a).r;
	float n_b = texture(noise_texture, uv_b).r;
	float n = mix(n_a, n_b, 0.5);
	n = pow(n, noise_contrast);

	vec2 centered = uv - 0.5;
	float radial_dist = length(centered) * 2.0;

	float radial_falloff = exp(-radial_dist * radial_dist * 2.5);

	float shape_mask = radial_falloff;
	if (height_curve_strength > 0.001) {
		float vert_factor = 1.0 - abs(uv.y - density_peak) / max(profile_softness, 0.01);
		vert_factor = clamp(vert_factor, 0.0, 1.0);
		vert_factor = smoothstep(0.0, 1.0, vert_factor);
		shape_mask = mix(radial_falloff, radial_falloff * vert_factor, height_curve_strength * 0.6);
	}

	float dens = n * shape_mask * density;

	vec4 w = sky_phase_weights;
	vec4 ws = w * w * (3.0 - 2.0 * w);
	float sum = ws.x + ws.y + ws.z + ws.w;
	ws = (sum > 0.001) ? ws / sum : w;
	vec3 mist_phase = mist_dawn.rgb * ws.x + mist_noon.rgb * ws.y + mist_dusk.rgb * ws.z + mist_night.rgb * ws.w;

	vec3 mist_main = mix(mist_phase, mist_color.rgb, 0.0);

	vec3 sky_tint = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.45);
	vec3 col_top = mist_main * mix(vec3(1.0), sky_tint * 1.4, 0.35 * (1.0 - sky_night_strength * 0.6));
	vec3 col_bot = mist_shadow_color.rgb * mix(vec3(1.0), sky_tint * 0.9, 0.25);
	col_bot = mix(col_bot, col_bot * mist_phase * 1.2, 0.3);
	vec3 col = mix(col_bot, col_top, uv.y);
	col *= brightness;
	col += col_top * self_glow * dens;

	float scene_depth_raw = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, scene_depth_raw);
	vec4 scene_view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	float scene_view_z = -scene_view.z / scene_view.w;
	float frag_view_z = -v_view_pos.z;
	float depth_diff = scene_view_z - frag_view_z;
	float soft_factor = clamp(depth_diff / max(soft_fade_distance, 0.001), 0.0, 1.0);

	float cam_dist = length(v_world_pos - CAMERA_POSITION_WORLD);
	float dist_factor = 1.0 - smoothstep(fade_start_distance, fade_end_distance, cam_dist);

	float alpha = dens * v_part_color.a * soft_factor * dist_factor;
	alpha = clamp(alpha, 0.0, 1.0);

	col *= v_part_color.rgb;

	ALBEDO = col;
	ALPHA = alpha;
}
