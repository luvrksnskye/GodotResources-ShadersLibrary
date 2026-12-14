// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Water/Shaders/waterfall_overlay_big.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert, specular_schlick_ggx;

group_uniforms textures;
uniform sampler2D base_color_texture : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D water_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water_texture2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D displacement_tut : filter_linear_mipmap, repeat_enable;

uniform vec2 uv_scale = vec2(2.5, 2.5);
uniform vec2 uv_scale2 = vec2(2.5, 2.5);
uniform vec2 uv_dis_scale = vec2(2.5, 2.5);
uniform vec2 scroll = vec2(0.0, -1.0);
uniform vec2 scroll2 = vec2(0.0, -1.0);
uniform vec2 dis_scroll = vec2(0.0, -0.4);

uniform float overlay_alpha : hint_range(0.0, 1.0) = 1.0;
uniform float displace_parameter : hint_range(-2.0, 2.0) = 0.15;
group_uniforms;

group_uniforms surface;
uniform float roughness_uv : hint_range(0.0, 1.0) = 0.20;
uniform float metallic_uv : hint_range(0.0, 1.0) = 0.10;
uniform float specular_uv : hint_range(0.0, 1.0) = 0.55;
group_uniforms;

vec2 scaled_uv(vec2 uv, vec2 scale) {
	vec2 c = vec2(0.5);
	return (uv - c) * scale + c;
}

void vertex() {
	vec2 dis_uv = scaled_uv(UV, uv_dis_scale);
	dis_uv += TIME * dis_scroll;

	vec3 dis_sample = texture(displacement_tut, dis_uv).xyz;
	vec3 disp = (NORMAL + dis_sample) * displace_parameter;
	VERTEX += disp;
}

void fragment() {
	vec2 uv1 = scaled_uv(UV, uv_scale) + TIME * scroll;
	vec2 uv2 = scaled_uv(UV, uv_scale2) + TIME * scroll2;

	vec4 tex1 = texture(water_texture, uv1);
	vec4 tex2 = texture(water_texture2, uv2);
	vec4 base = texture(base_color_texture, UV);

	vec4 overlay = tex1 * tex2 * overlay_alpha;
	vec4 combined = base + overlay;

	ALBEDO = combined.rgb;
	ALPHA = clamp(base.a + overlay_alpha * dot(overlay.rgb, vec3(0.333)), 0.0, 1.0);
	ROUGHNESS = roughness_uv;
	METALLIC = metallic_uv;
	SPECULAR = specular_uv;
}
