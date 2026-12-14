// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_space_shatter.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"
uniform float sky_react : hint_range(0.0, 1.0) = 0.45;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D ramp_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform float spread = 2.2;
uniform float lift_up = 0.0;
uniform float gravity = 0.0;
uniform float gap = 0.14;
uniform float spin = 14.0;
uniform float refraction = 0.07;
uniform float chroma = 0.012;
uniform float rim_emission = 5.0;
uniform float rim_width = 0.07;
uniform float void_amount = 0.6;
uniform vec4 void_color : source_color = vec4(0.04, 0.0, 0.1, 1.0);
uniform float crack_time = 0.12;
instance uniform float progress = 0.0;

varying vec3 v_bary;
varying float v_seed;
varying float v_life;

mat3 rot(vec3 axis, float a) {
	axis = normalize(axis);
	float s = sin(a);
	float c = cos(a);
	float oc = 1.0 - c;
	return mat3(
		vec3(oc * axis.x * axis.x + c, oc * axis.x * axis.y + axis.z * s, oc * axis.z * axis.x - axis.y * s),
		vec3(oc * axis.x * axis.y - axis.z * s, oc * axis.y * axis.y + c, oc * axis.y * axis.z + axis.x * s),
		vec3(oc * axis.z * axis.x + axis.y * s, oc * axis.y * axis.z - axis.x * s, oc * axis.z * axis.z + c));
}

void vertex() {
	vec3 c = CUSTOM0.xyz;
	float seed = CUSTOM0.w;
	v_seed = seed;
	v_bary = COLOR.rgb;
	float p = clamp(progress, 0.0, 1.0);
	v_life = p;
	float crack = smoothstep(0.0, crack_time, p);
	float blow = smoothstep(crack_time * 0.8, 1.0, p);
	blow = 1.0 - pow(1.0 - blow, 3.0);
	vec3 radial = length(c) > 0.0001 ? normalize(c) : vec3(0.0, 1.0, 0.0);
	vec3 out_dir = normalize(mix(radial, vec3(0.0, 1.0, 0.0), lift_up));
	float travel = blow * spread * (0.4 + seed * 1.2);
	vec3 axis = vec3(seed - 0.5, 0.7, fract(seed * 7.13) - 0.5);
	mat3 r = rot(axis, blow * (seed - 0.5) * spin);
	vec3 local = r * (VERTEX - c);
	float shrink = (1.0 - gap * crack) * (1.0 - smoothstep(0.55, 1.0, p + seed * 0.15));
	vec3 fall = vec3(0.0, -1.0, 0.0) * blow * blow * gravity * (0.6 + seed);
	VERTEX = c + out_dir * travel + local * shrink + fall;
	NORMAL = r * NORMAL;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec2 off = n.xy * refraction * (1.0 - v_life * 0.5);
	vec3 scene;
	scene.r = textureLod(screen_tex, SCREEN_UV + off + vec2(chroma, 0.0), 0.0).r;
	scene.g = textureLod(screen_tex, SCREEN_UV + off, 0.0).g;
	scene.b = textureLod(screen_tex, SCREEN_UV + off - vec2(chroma, 0.0), 0.0).b;
	float e = min(min(v_bary.x, v_bary.y), v_bary.z);
	float rim = 1.0 - smoothstep(0.0, rim_width, e);
	float fres = pow(1.0 - clamp(abs(dot(n, VIEW)), 0.0, 1.0), 2.0);
	vec3 ramp = texture(ramp_tex, vec2(clamp(0.3 + v_seed * 0.5 + fres * 0.3, 0.0, 1.0), 0.5)).rgb;
	vec3 col = mix(scene, void_color.rgb, void_amount * (1.0 - fres)) + scene * fres * 0.5;
	float crack_glow = 1.0 - smoothstep(0.0, crack_time * 2.0, v_life);
	col += ramp * rim * rim_emission * (1.0 - v_life * 0.6) * (1.0 + crack_glow * 2.0);
	float fade = 1.0 - smoothstep(0.7, 1.0, v_life + v_seed * 0.1);
	ALBEDO = SKY_LIT(col, sky_react);
	ALPHA = clamp(fade * (0.85 + rim * 0.15), 0.0, 1.0);
}
