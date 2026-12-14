// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/foliage_leaves_skyreactive.gdshader
shader_type spatial;
render_mode depth_draw_always, alpha_to_coverage, unshaded, cull_disabled;

uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);
uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);
uniform vec3 sky_moon_dir = vec3(-0.4, -0.7, 0.6);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

group_uniforms Texture;
uniform sampler2D foliage_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 texture_scale = vec2(1.0, 1.0);
uniform float alpha_threshold : hint_range(0.0, 1.0) = 0.1;
uniform int mask_channel : hint_range(0, 3) = 1;
uniform float texture_shading : hint_range(0.0, 1.0) = 0.0;

group_uniforms Base_Color;
uniform vec3 foliage_colour : source_color = vec3(0.13, 0.33, 0.25);
uniform vec3 foliage_colour_shadow : source_color = vec3(0.05, 0.15, 0.15);
uniform float color_strength : hint_range(0.0, 2.0) = 1.0;
uniform float saturation : hint_range(0.0, 2.0) = 1.05;

group_uniforms Volume_Fluff;
uniform float spherize : hint_range(0.0, 1.0) = 0.75;
uniform float sphere_depth : hint_range(0.1, 2.0) = 1.0;
uniform float puff_amount : hint_range(0.0, 0.5) = 0.08;
uniform float base_occlusion : hint_range(0.0, 1.0) = 0.45;
uniform bool height_gradient_flip = false;

group_uniforms Painterly_Lighting;
uniform float sun_wrap : hint_range(0.0, 1.0) = 0.6;
uniform float light_bands : hint_range(1.0, 8.0) = 3.0;
uniform float band_softness : hint_range(0.0, 1.0) = 0.4;
uniform vec3 shadow_tint : source_color = vec3(0.45, 0.55, 0.8);
uniform float shadow_tint_strength : hint_range(0.0, 1.0) = 0.3;
uniform float paint_noise_scale : hint_range(0.0, 60.0) = 14.0;
uniform float paint_noise_strength : hint_range(0.0, 0.5) = 0.12;

group_uniforms Sky_Reaction;
uniform float environment_influence : hint_range(0.0, 1.0) = 1.0;
uniform float sky_react_strength : hint_range(0.0, 1.0) = 1.0;
uniform float sky_tint : hint_range(0.0, 1.0) = 0.45;
uniform float horizon_bias : hint_range(0.0, 1.0) = 0.5;
uniform float ambient_desaturate : hint_range(0.0, 1.0) = 0.35;
uniform float ambient_energy_day : hint_range(0.0, 2.0) = 1.0;
uniform float ambient_energy_night : hint_range(0.0, 2.0) = 0.45;
uniform float sun_light_strength : hint_range(0.0, 2.0) = 0.6;
uniform vec3 biolum_colour : source_color = vec3(0.25, 0.85, 0.7);
uniform float biolum_strength : hint_range(0.0, 3.0) = 0.0;

group_uniforms Fresnel;
uniform vec3 fresnel_colour : source_color = vec3(0.5, 0.7, 0.4);
uniform float fresnel_strength : hint_range(0.0, 1.0) = 0.3;
uniform float fresnel_power : hint_range(0.1, 5.0) = 1.5;

group_uniforms Billboard;
uniform float billboard_strength : hint_range(0.0, 1.0) = 1.0;
uniform vec2 vertex_offset_scale = vec2(1.0, 1.0);
uniform bool flip_normal = true;

group_uniforms Wind;
uniform bool use_wind = true;
uniform float wind_strength : hint_range(0.0, 1.0) = 0.1;
uniform float wind_speed : hint_range(0.1, 5.0) = 1.0;
uniform vec3 wind_direction = vec3(1.0, 0.0, 0.0);

group_uniforms;

varying vec3 v_round_normal;
varying vec3 v_world_pos;
varying float v_height;

float luminance(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

vec3 hue_norm(vec3 c) {
	float m = max(c.r, max(c.g, c.b));
	return c / max(m, 0.0001);
}

vec3 apply_saturation(vec3 c, float s) {
	float l = luminance(c);
	return mix(vec3(l), c, s);
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float sample_mask(vec2 uv) {
	vec4 t = texture(foliage_texture, uv);
	if (mask_channel == 0) {
		return t.r;
	}
	if (mask_channel == 2) {
		return t.b;
	}
	if (mask_channel == 3) {
		return t.a;
	}
	return t.g;
}

void vertex() {
	if (flip_normal) {
		NORMAL = -NORMAL;
	}

	mat4 inv_mv = inverse(MODELVIEW_MATRIX);
	vec2 centered = UV - vec2(0.5);

	vec2 viewspace_offset = centered * vertex_offset_scale;
	VERTEX += (inv_mv * vec4(viewspace_offset, 0.0, 0.0)).xyz * billboard_strength;

	vec3 view_round = normalize(vec3(centered * 2.0 * spherize, sphere_depth));
	VERTEX += (inv_mv * vec4(view_round.xy * puff_amount, 0.0, 0.0)).xyz;
	v_round_normal = normalize((INV_VIEW_MATRIX * vec4(view_round, 0.0)).xyz);

	v_height = height_gradient_flip ? (1.0 - UV.y) : UV.y;

	if (use_wind) {
		float sway = sin(TIME * wind_speed + UV.x * 5.0) * wind_strength;
		VERTEX.xyz += wind_direction * sway;
	}

	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 scaled_uv = UV * texture_scale;
	float mask = sample_mask(scaled_uv);
	if (mask < alpha_threshold) {
		discard;
	}

	vec3 N = normalize(v_round_normal);

	float day = clamp(1.0 - sky_night_strength, 0.0, 1.0);
	float night = clamp(sky_night_strength, 0.0, 1.0);
	vec3 sun_l = normalize(sky_sun_dir);
	vec3 moon_l = normalize(sky_moon_dir);
	vec3 light_dir = normalize(mix(moon_l, sun_l, day));
	vec3 light_col = sky_sun_color.rgb;

	float ndl = dot(N, light_dir);
	float wrapped = clamp((ndl + sun_wrap) / (1.0 + sun_wrap), 0.0, 1.0);

	float bands = max(light_bands, 1.0);
	float scaled = wrapped * bands;
	float lower = floor(scaled);
	float fb = fract(scaled);
	float e = band_softness * 0.5;
	float step_b = smoothstep(0.5 - e, 0.5 + e, fb);
	float terraced = clamp((lower + step_b) / bands, 0.0, 1.0);

	vec3 shad_color = mix(
		foliage_colour_shadow,
		hue_norm(shadow_tint) * luminance(foliage_colour_shadow) * 1.5,
		shadow_tint_strength);
	vec3 leaf = mix(shad_color, foliage_colour, terraced);

	vec3 tone_raw = mix(sky_top_color.rgb, sky_horizon_color.rgb, horizon_bias);
	float tone_lum = luminance(tone_raw);
	vec3 tone_desat = mix(tone_raw, vec3(tone_lum), ambient_desaturate);
	float amb_energy = mix(ambient_energy_night, ambient_energy_day, day);

	float sky_present = step(0.0015, luminance(sky_top_color.rgb) + luminance(sky_horizon_color.rgb));
	float influence = environment_influence * sky_present * sky_react_strength;

	vec3 ambient_term = tone_desat * amb_energy;
	vec3 sun_term = light_col * sun_light_strength * terraced;
	vec3 env_lighting = ambient_term + sun_term;
	vec3 lighting = mix(vec3(1.0), env_lighting, influence);

	vec3 result = leaf * lighting;

	vec3 sky_palette = mix(tone_raw, light_col, terraced * day);
	vec3 sky_hue = hue_norm(sky_palette + vec3(1e-4));
	result *= mix(vec3(1.0), sky_hue, sky_tint * influence);

	result *= mix(1.0, smoothstep(0.0, 1.0, mask), texture_shading);

	float ao = mix(1.0 - base_occlusion, 1.0, v_height);
	result *= ao;

	vec2 cell = floor(v_world_pos.xz * paint_noise_scale + v_world_pos.y * paint_noise_scale);
	float n = hash21(cell);
	float n2 = hash21(cell + 7.1);
	result *= 1.0 + (n - 0.5) * 2.0 * paint_noise_strength;
	vec3 warm = vec3(1.06, 1.0, 0.94);
	vec3 cool = vec3(0.94, 1.0, 1.06);
	result *= mix(vec3(1.0), mix(cool, warm, n2), paint_noise_strength);

	result += biolum_colour * biolum_strength * night * influence;

	vec3 cam_world = INV_VIEW_MATRIX[3].xyz;
	vec3 view_dir = normalize(cam_world - v_world_pos);
	float fres = pow(1.0 - clamp(dot(N, view_dir), 0.0, 1.0), fresnel_power);
	vec3 rim_col = mix(fresnel_colour, fresnel_colour * hue_norm(light_col + 0.001), influence * 0.5);
	result = mix(result, rim_col, fres * fresnel_strength);

	result = apply_saturation(result, saturation);

	ALBEDO = max(result * color_strength, vec3(0.0));
	ALPHA = mask;
}
