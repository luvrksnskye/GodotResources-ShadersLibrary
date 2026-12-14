// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_puffy_star.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_disabled, fog_disabled;

uniform vec4 body_color : source_color = vec4(1.0, 0.36, 0.66, 1.0);
uniform vec4 deep_color : source_color = vec4(0.82, 0.16, 0.5, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.86, 0.95, 1.0);
uniform float emission = 1.9;
uniform float rim_power = 2.4;
uniform float rim_glow = 2.2;
uniform float swirl = 3.0;

instance uniform float fade = 1.0;
instance uniform float seed = 0.0;

varying vec3 v_obj;

void vertex() {
	v_obj = VERTEX;
}

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float rim = pow(1.0 - facing, rim_power);
	float r = length(v_obj.xy);
	float a = atan(v_obj.y, v_obj.x);
	float wave = 0.5 + 0.5 * sin(a * 2.0 + r * swirl * 3.0 - TIME * 2.5 + seed);
	vec3 col = mix(deep_color.rgb, body_color.rgb, smoothstep(0.1, 0.9, wave * 0.6 + facing * 0.5));
	col = mix(col, rim_color.rgb, clamp(rim * 1.4, 0.0, 1.0));
	float hot = smoothstep(0.35, 0.0, r) * 0.6;
	ALBEDO = (col + rim_color.rgb * hot) * emission * (1.0 + rim * rim_glow);
	ALPHA = clamp((0.62 + rim * 0.38) * fade, 0.0, 1.0);
}
