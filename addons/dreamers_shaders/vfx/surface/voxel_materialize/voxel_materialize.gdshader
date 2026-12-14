// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Tests/Scripts/mesh_form.gdshader
shader_type spatial;
render_mode cull_back, depth_draw_opaque;

group_uniforms Build;
uniform float progress : hint_range(0.0, 1.0) = 0.6;
uniform float settle : hint_range(0.0, 1.0) = 0.0;
uniform float materialize_tail : hint_range(0.05, 0.9) = 0.35;
uniform float order_bias : hint_range(0.0, 1.0) = 0.4;
uniform float reveal_softness : hint_range(0.0, 0.2) = 0.03;
uniform vec3 mesh_min = vec3(-0.5);
uniform vec3 mesh_size = vec3(1.0);
uniform float cell_size = 0.0625;

group_uniforms Glow;
uniform vec4 cold_color : source_color = vec4(0.3, 0.78, 1.0, 1.0);
uniform vec4 white_color : source_color = vec4(0.93, 0.97, 1.0, 1.0);
uniform float emission_strength = 3.0;
uniform float glitch : hint_range(0.0, 1.0) = 0.6;
uniform float line_width : hint_range(0.0, 0.5) = 0.04;

group_uniforms Surface;
uniform vec4 surface_albedo : source_color = vec4(1.0);
uniform bool use_vertex_color = true;
uniform vec4 surface_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float surface_emission_energy = 0.0;
uniform float surface_metallic : hint_range(0.0, 1.0) = 0.0;
uniform float surface_roughness : hint_range(0.0, 1.0) = 0.6;
group_uniforms;

varying vec3 v_cell_pos;
varying vec3 v_normal;
varying vec4 v_color;

float cell_hash(vec3 c) {
	uvec3 v = uvec3(ivec3(c) + ivec3(4096));
	uint h = (v.x * 73856093u) ^ (v.y * 19349663u) ^ (v.z * 83492791u);
	h = ((h >> 16u) ^ h) * 73244475u;
	h = ((h >> 16u) ^ h) * 73244475u;
	h = (h >> 16u) ^ h;
	return float(h & 16777215u) / 16777216.0;
}

float hash13(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void vertex() {
	v_cell_pos = (VERTEX - mesh_min) / max(cell_size, 0.0001);
	v_normal = NORMAL;
	v_color = COLOR;
}

void fragment() {
	vec3 n = normalize(v_normal);
	vec3 cell = floor(v_cell_pos - n * 0.5);
	float h = cell_hash(cell);
	float height = clamp((cell.y + 0.5) * cell_size / max(mesh_size.y, 0.0001), 0.0, 1.0);
	float since = progress - mix(h, height, order_bias);
	if (smoothstep(-reveal_softness, reveal_softness, since) < 0.02) {
		discard;
	}

	vec3 f = fract(v_cell_pos);
	vec3 d = min(f, 1.0 - f);
	vec3 edge = 1.0 - smoothstep(vec3(0.0), fwidth(v_cell_pos) * 1.5 + 0.001 + line_width, d);
	float lines = clamp(dot(edge, 1.0 - abs(n)), 0.0, 1.0);

	float fresh = 1.0 - smoothstep(0.0, 0.18, since);
	float reveal = clamp(max(smoothstep(0.0, materialize_tail, since), settle), 0.0, 1.0);

	float luma = dot(v_color.rgb, vec3(0.299, 0.587, 0.114));
	vec3 cold = mix(vec3(luma), cold_color.rgb * luma + white_color.rgb * 0.3, 0.5);
	vec3 albedo = surface_albedo.rgb * (use_vertex_color ? v_color.rgb : vec3(1.0));
	ALBEDO = clamp(mix(cold, albedo, reveal), 0.0, 1.0);

	float flick = mix(1.0, hash13(vec3(floor(TIME * 28.0), h * 53.0, 0.0)), glitch * fresh);
	vec3 glow = (white_color.rgb * lines * 0.6 + cold_color.rgb * fresh * 1.5) * flick * emission_strength;
	EMISSION = mix(glow, surface_emission.rgb * surface_emission_energy, reveal);
	METALLIC = surface_metallic * reveal;
	ROUGHNESS = mix(0.6, surface_roughness, reveal);
}
