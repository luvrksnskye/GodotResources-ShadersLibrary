// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Water/Shaders/paper_boat.gdshader
shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, diffuse_burley;

uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;
uniform float sky_deep_night_weight : hint_range(0.0, 1.0) = 0.0;

group_uniforms Paper;
uniform vec3 paper_color : source_color = vec3(0.94, 0.92, 0.86);
uniform sampler2D paper_texture : source_color, hint_default_white;
uniform float paper_roughness : hint_range(0.0, 1.0) = 0.82;
uniform float fiber_scale : hint_range(1.0, 400.0) = 140.0;
uniform float fiber_strength : hint_range(0.0, 0.5) = 0.06;

group_uniforms Fold;
uniform float crease_gain : hint_range(0.0, 40.0) = 12.0;
uniform float crease_darken : hint_range(0.0, 1.0) = 0.55;

group_uniforms Toon;
uniform float toon_edge : hint_range(0.0, 1.0) = 0.5;
uniform float toon_softness : hint_range(0.001, 0.5) = 0.08;
uniform float toon_wrap : hint_range(0.0, 1.0) = 0.35;
uniform vec3 shadow_tint : source_color = vec3(0.55, 0.6, 0.78);
uniform float sky_shadow_influence : hint_range(0.0, 1.0) = 0.6;

group_uniforms Translucency;
uniform vec3 translucency_color : source_color = vec3(1.0, 0.85, 0.62);
uniform float translucency_strength : hint_range(0.0, 3.0) = 1.1;
uniform float translucency_power : hint_range(1.0, 12.0) = 3.5;

group_uniforms Glow;
uniform vec3 glow_color : source_color = vec3(0.55, 0.78, 1.0);
uniform float glow_intensity : hint_range(0.0, 6.0) = 1.4;
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float glow_pulse_speed : hint_range(0.0, 8.0) = 1.6;
uniform float glow_pulse_amount : hint_range(0.0, 1.0) = 0.45;
uniform float glow_pulse_phase = 0.0;
uniform float night_glow_boost : hint_range(0.0, 5.0) = 2.2;
uniform float inner_glow : hint_range(0.0, 3.0) = 0.35;

group_uniforms Waterline;
uniform float water_world_y = 0.0;
uniform vec3 waterline_color : source_color = vec3(0.7, 0.9, 1.0);
uniform float waterline_glow : hint_range(0.0, 6.0) = 1.8;
uniform float waterline_softness : hint_range(0.001, 0.5) = 0.05;
uniform float wet_darken : hint_range(0.0, 1.0) = 0.6;
uniform float wet_depth : hint_range(0.001, 1.0) = 0.15;

group_uniforms Float;
uniform float float_speed : hint_range(0.0, 6.0) = 0.9;
uniform float float_phase = 0.0;
uniform float bob_amplitude : hint_range(0.0, 0.5) = 0.05;
uniform float tilt_amplitude : hint_range(0.0, 0.4) = 0.06;
uniform float float_pivot_y = 0.0;

varying float v_world_y;

void vertex() {
	float t = TIME * float_speed + float_phase;
	float bob = sin(t) * bob_amplitude;
	float pitch = sin(t * 0.9 + 0.5) * tilt_amplitude;
	float roll = sin(t * 1.13 + 1.7) * tilt_amplitude;

	float cp = cos(pitch);
	float sp = sin(pitch);
	float cr = cos(roll);
	float sr = sin(roll);

	mat3 rx = mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cp, sp), vec3(0.0, -sp, cp));
	mat3 rz = mat3(vec3(cr, sr, 0.0), vec3(-sr, cr, 0.0), vec3(0.0, 0.0, 1.0));
	mat3 rot = rz * rx;

	vec3 pivot = vec3(0.0, float_pivot_y, 0.0);
	vec3 local = rot * (VERTEX - pivot) + pivot;
	local.y += bob;

	VERTEX = local;
	NORMAL = normalize(rot * NORMAL);

	v_world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = n;

	vec3 base = paper_color * texture(paper_texture, UV).rgb;

	float grain = fract(sin(dot(floor(UV * fiber_scale), vec2(12.9898, 78.233))) * 43758.5453);
	base *= 1.0 + (grain - 0.5) * 2.0 * fiber_strength;

	vec3 nd = fwidth(n);
	float crease = clamp((nd.x + nd.y + nd.z) * crease_gain, 0.0, 1.0);
	base *= mix(1.0, crease_darken, crease);

	float below = smoothstep(water_world_y + wet_depth, water_world_y - wet_depth, v_world_y);
	base = mix(base, base * wet_darken, below);

	ALBEDO = base;
	ROUGHNESS = mix(paper_roughness, paper_roughness * 0.4, below);
	METALLIC = 0.0;

	float fres = pow(1.0 - clamp(dot(normalize(n), normalize(VIEW)), 0.0, 1.0), rim_power);
	float pulse = 0.5 + 0.5 * sin(TIME * glow_pulse_speed + glow_pulse_phase);
	float night = clamp(sky_night_strength + sky_deep_night_weight * 0.5, 0.0, 1.0);
	float glow_amt = glow_intensity * (1.0 + night * night_glow_boost) * mix(1.0, pulse, glow_pulse_amount);

	vec3 emission = glow_color * fres * glow_amt;
	emission += glow_color * inner_glow * night;

	float band = 1.0 - smoothstep(0.0, waterline_softness, abs(v_world_y - water_world_y));
	emission += waterline_color * band * waterline_glow;

	EMISSION = emission;
}

void light() {
	vec3 n = normalize(NORMAL);
	vec3 l = normalize(LIGHT);
	float ndl = dot(n, l);
	float wrapped = ndl * (1.0 - toon_wrap) + toon_wrap;
	float ramp = smoothstep(toon_edge - toon_softness, toon_edge + toon_softness, wrapped);

	vec3 sky_tone = mix(sky_top_color.rgb, sky_horizon_color.rgb, 0.5);
	float lum = dot(sky_tone, vec3(0.299, 0.587, 0.114));
	sky_tone = mix(sky_tone, vec3(lum), 0.4);
	vec3 shade = mix(shadow_tint, sky_tone, sky_shadow_influence);

	vec3 lit_col = mix(shade, vec3(1.0), ramp);
	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR * ALBEDO * lit_col;

	float trans = pow(clamp(dot(VIEW, -l), 0.0, 1.0), translucency_power);
	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR * translucency_color * trans * translucency_strength * ALBEDO;
}
