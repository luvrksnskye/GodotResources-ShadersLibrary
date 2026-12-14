// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Shaders/vfx_caustics_aura.gdshader
shader_type spatial;
render_mode blend_add, cull_disabled, unshaded, depth_draw_never, shadows_disabled;

uniform sampler2D caustics_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 aura_color : source_color = vec4(0.70, 0.90, 1.00, 1.0);
uniform vec4 aura_core : source_color = vec4(0.96, 0.99, 1.00, 1.0);
uniform float intensity : hint_range(0.0, 4.0) = 1.15;
uniform float scroll_speed = 0.20;
uniform float tiling_x : hint_range(0.5, 8.0) = 3.0;
uniform float tiling_y : hint_range(0.5, 8.0) = 1.5;
uniform float distortion : hint_range(0.0, 0.5) = 0.14;
uniform float vein_contrast : hint_range(0.5, 5.0) = 2.4;
uniform float top_fade_start : hint_range(0.0, 1.0) = 0.30;
uniform float bottom_fade : hint_range(0.0, 0.5) = 0.10;
uniform float emerge : hint_range(0.0, 1.0) = 0.0;
uniform float fresnel_power : hint_range(0.1, 6.0) = 1.7;
uniform float base_visibility : hint_range(0.0, 1.0) = 0.35;
uniform float v_flip : hint_range(0.0, 1.0) = 0.0;
uniform float alpha_fade : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float vy = mix(UV.y, 1.0 - UV.y, v_flip);

	vec2 uv1 = vec2(UV.x * tiling_x, vy * tiling_y - TIME * scroll_speed);
	vec2 uv2 = vec2(UV.x * tiling_x * 0.7 + 0.5, vy * tiling_y * 0.6 - TIME * scroll_speed * 0.6);

	float n1 = texture(caustics_texture, uv1).r;
	float n2 = texture(caustics_texture, uv2 + vec2(n1 * distortion)).r;

	float caustic = pow(n1 * n2, vein_contrast);

	float top_fade = smoothstep(1.0, top_fade_start, vy);
	float bot_fade = smoothstep(0.0, bottom_fade + 0.001, vy);
	float height_mask = top_fade * bot_fade;

	float emerge_mask = 1.0 - smoothstep(emerge, emerge + 0.15, vy);
	emerge_mask = max(emerge_mask, step(0.999, emerge));

	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fres = pow(1.0 - ndv, fresnel_power);
	float veil = mix(base_visibility, 1.0, fres);

	vec3 col = mix(aura_color.rgb, aura_core.rgb, caustic);
	float mask = caustic * height_mask * emerge_mask * veil;

	ALBEDO = col * intensity;
	ALPHA = clamp(mask * alpha_fade, 0.0, 1.0);
}
