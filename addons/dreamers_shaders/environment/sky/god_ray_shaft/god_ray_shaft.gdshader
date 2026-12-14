// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Sky/Shaders/god_ray_shaft.gdshader
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, specular_disabled;

uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

group_uniforms godray_color;
uniform vec4 ray_color : source_color = vec4(1.0, 0.95, 0.75, 1.0);
uniform float intensity : hint_range(0.0, 10.0) = 1.5;
uniform bool invert_along = false;
uniform float length_falloff : hint_range(0.1, 6.0) = 1.6;
group_uniforms;

group_uniforms godray_soft;
uniform float edge_softness : hint_range(0.0, 1.0) = 0.45;
uniform float head_on_fade : hint_range(0.0, 1.0) = 0.6;
uniform float depth_fade_distance : hint_range(0.01, 20.0) = 2.5;
uniform float camera_fade_near : hint_range(0.01, 20.0) = 1.0;
group_uniforms;

group_uniforms godray_dust;
uniform sampler2D dust_noise : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec2 dust_scale = vec2(2.0, 1.0);
uniform vec2 dust_scroll = vec2(0.0, -0.05);
uniform float dust_strength : hint_range(0.0, 1.0) = 0.35;
group_uniforms;

group_uniforms godray_time;
uniform float night_dim : hint_range(0.0, 1.0) = 0.85;
group_uniforms;

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;

void fragment() {
	float along = invert_along ? (1.0 - UV.y) : UV.y;
	float grad = pow(clamp(along, 0.0, 1.0), length_falloff);

	vec3 n = normalize(NORMAL);
	vec3 view_v = normalize(VIEW);
	float facing = abs(dot(n, view_v));
	float edge = smoothstep(0.0, edge_softness, facing);

	vec3 axis_w = normalize((MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 frag_world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 cam_world = INV_VIEW_MATRIX[3].xyz;
	vec3 view_w = normalize(cam_world - frag_world);
	float axis_view = abs(dot(axis_w, view_w));
	float head = 1.0 - smoothstep(head_on_fade, 1.0, axis_view);

	float depth_raw = texture(depth_texture, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
	vec4 view_pos = INV_PROJECTION_MATRIX * ndc;
	view_pos.xyz /= view_pos.w;
	float scene_depth = -view_pos.z;
	float frag_depth = -VERTEX.z;
	float soft = clamp((scene_depth - frag_depth) / depth_fade_distance, 0.0, 1.0);

	float cam_fade = clamp(frag_depth / camera_fade_near, 0.0, 1.0);

	vec2 dust_uv = UV * dust_scale + dust_scroll * TIME;
	float dust = texture(dust_noise, dust_uv).r;
	float dust_mod = mix(1.0, dust, dust_strength);

	float night = 1.0 - night_dim * clamp(sky_night_strength, 0.0, 1.0);

	float a = grad * edge * head * soft * cam_fade * dust_mod;

	ALBEDO = ray_color.rgb * intensity * night;
	ALPHA = clamp(a, 0.0, 1.0);
}
