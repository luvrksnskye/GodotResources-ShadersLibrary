// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Ark/Shaders/vfx_ark_glow.gdshader
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://addons/dreamers_shaders/core/includes/sky_light.gdshaderinc"

uniform int shape : hint_range(0, 5) = 0;
uniform bool billboard = true;
uniform vec3 core : source_color = vec3(1.0, 0.96, 0.9);
uniform vec3 tint : source_color = vec3(0.25, 0.6, 1.0);
uniform float energy = 4.0;
uniform float alpha = 1.0;
uniform float ring_width = 0.08;
uniform float ring_radius = 0.42;
uniform float spikes = 0.0;
uniform float night_glow_boost : hint_range(0.0, 1.0) = 0.3;

void vertex() {
	if (billboard) {
		float sx = length(MODEL_MATRIX[0].xyz);
		float sy = length(MODEL_MATRIX[1].xyz);
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * sx, INV_VIEW_MATRIX[1] * sy, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	}
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = 0.0;
	float hot = 0.0;
	float ca = COLOR.a;
	if (shape == 0) {
		a = (exp(-r * r * 5.0) + 0.35 * exp(-r * 2.6)) * smoothstep(1.0, 0.6, r);
		hot = exp(-r * r * 40.0);
	} else if (shape == 1) {
		float ax = abs(p.x);
		float ay = abs(p.y);
		float star = exp(-ax * 60.0) * exp(-ay * 2.2) + exp(-ay * 60.0) * exp(-ax * 2.2);
		float diag = (exp(-abs(ax - ay) * 70.0) * exp(-r * 4.5)) * 0.35;
		a = star + diag + exp(-r * r * 12.0) * 0.8;
		hot = exp(-r * r * 90.0) + star * 0.5;
	} else if (shape == 2) {
		float d = abs(r - ring_radius);
		a = exp(-d * d / (ring_width * ring_width)) * smoothstep(1.0, 0.92, r);
		float ang = atan(p.y, p.x);
		a *= 1.0 - spikes * 0.5 * (0.5 + 0.5 * sin(ang * 23.0 + TIME * 3.0));
		hot = exp(-d * d / (ring_width * ring_width * 0.12));
	} else if (shape == 3) {
		a = smoothstep(1.0, 0.0, r);
		a *= a;
		hot = smoothstep(0.35, 0.0, r);
	} else if (shape == 5) {
		float disc = smoothstep(1.0, 0.9, r);
		a = disc * 0.3 + smoothstep(0.7, 0.93, r) * disc * 0.7;
		hot = 0.0;
	} else {
		float line = exp(-abs(p.x) * 45.0) * smoothstep(1.0, 0.2, abs(p.y));
		a = line + exp(-abs(p.x) * 6.0) * 0.25 * smoothstep(1.0, 0.0, abs(p.y));
		hot = exp(-abs(p.x) * 140.0) * smoothstep(0.9, 0.0, abs(p.y));
	}
	vec3 col = mix(tint, core, clamp(hot, 0.0, 1.0));
	float k = a * alpha * ca * energy * (1.0 + SKY_NIGHT * night_glow_boost);
	ALBEDO = col * COLOR.rgb * k;
}
