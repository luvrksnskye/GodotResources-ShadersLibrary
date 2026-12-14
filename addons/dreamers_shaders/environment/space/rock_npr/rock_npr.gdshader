// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Ark/Shaders/ark_rock.gdshader
shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;

uniform vec3 base : source_color = vec3(0.08, 0.09, 0.15);
uniform vec3 lit : source_color = vec3(0.42, 0.42, 0.52);
uniform vec3 rim_color : source_color = vec3(1.0, 0.75, 0.42);
uniform float rim_amount = 0.8;
uniform vec3 fog_color : source_color = vec3(0.06, 0.1, 0.24);
uniform float fog_start = 1500.0;
uniform float fog_end = 9000.0;

varying float v_dist;

void vertex() {
	v_dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float haze = smoothstep(fog_start, fog_end, v_dist);
	ALBEDO = mix(base, fog_color, haze);
	EMISSION = fog_color * haze * 0.6 + rim_color * smoothstep(0.62, 0.7, 1.0 - facing) * rim_amount * (1.0 - haze);
}

void light() {
	if (LIGHT_IS_DIRECTIONAL && SPECULAR_AMOUNT > 0.75) {
		float b = smoothstep(0.18, 0.24, dot(NORMAL, LIGHT) * ATTENUATION);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(vec3(0.6), lit / max(base, vec3(0.001)), b) * (1.0 - smoothstep(fog_start, fog_end, v_dist));
	}
}
