// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Fire/Shaders/vfx_fire_pillar.gdshader
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 core_color : source_color = vec4(1.0, 0.96, 0.9, 1.0);
uniform vec4 body_color : source_color = vec4(1.0, 0.5, 0.45, 1.0);
uniform vec4 edge_color : source_color = vec4(0.9, 0.16, 0.3, 1.0);
uniform vec4 ink_color : source_color = vec4(0.18, 0.03, 0.09, 1.0);
uniform vec4 ether_color : source_color = vec4(0.38, 0.82, 1.0, 1.0);
uniform float emission = 2.2;
uniform float tiling = 5.0;
uniform float stretch = 0.3;
uniform float speed = 2.2;
uniform float twist = 0.5;
uniform float density = 0.55;
uniform float core_amount = 1.0;
uniform float ink = 0.6;
uniform float rise_time = 0.14;
uniform float wear_from = 0.55;
uniform bool front_only = false;

instance uniform float progress = 0.0;
instance uniform float seed = 0.0;
instance uniform float ether = 0.0;

varying float v_h;

void vertex() {
	v_h = clamp(VERTEX.y + 0.5, 0.0, 1.0);
	VERTEX.xz *= 1.0 + 0.07 * sin(v_h * 9.0 + TIME * 7.0 + seed * 5.0);
}

void fragment() {
	float rise = smoothstep(0.0, rise_time, progress);
	if (v_h > rise * 1.02 || (front_only && !FRONT_FACING)) {
		discard;
	}
	float u = UV.x + v_h * twist + seed;
	vec2 sp = vec2(u * tiling, v_h * stretch * tiling - TIME * speed * 0.25 - progress * 1.5);
	float n = texture(noise_tex, sp).r;
	float n2 = texture(noise_tex, sp * vec2(2.0, 1.3) + vec2(3.7, 1.9)).g;
	float wear = smoothstep(wear_from, 1.0, progress);
	float top_fade = 1.0 - smoothstep(0.6, 1.0, v_h / max(rise, 0.01));
	float bottom = smoothstep(0.0, 0.05, v_h);
	float thr = mix(1.0 - density, 1.05, wear) + (1.0 - top_fade) * 0.35;
	float stroke = smoothstep(thr, thr + 0.035, n);
	float inkline = clamp(smoothstep(thr - 0.09, thr - 0.03, n) - stroke, 0.0, 1.0);
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float core = pow(facing, 2.5) * core_amount;
	float band = floor(n2 * 3.0) / 2.0;
	vec3 col = mix(edge_color.rgb, body_color.rgb, clamp(band, 0.0, 1.0));
	col = mix(col, core_color.rgb, clamp(core * smoothstep(0.25, 0.75, n), 0.0, 1.0));
	col = mix(col, ether_color.rgb, ether * (1.0 - smoothstep(0.0, 0.55, v_h)) * step(0.62, n2));
	vec3 lit = col * emission;
	lit = mix(lit, ink_color.rgb, clamp(inkline * ink, 0.0, 1.0));
	ALBEDO = lit;
	ALPHA = clamp(max(stroke, inkline * ink * (1.0 - wear)) * top_fade * bottom, 0.0, 1.0);
}
