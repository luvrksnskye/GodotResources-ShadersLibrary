// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/leaf_card.gdshader
shader_type spatial;
render_mode blend_mix, cull_disabled, diffuse_toon, specular_disabled;

uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

group_uniforms Leaf;
uniform sampler2D leaf_texture : source_color, hint_default_white, filter_linear_mipmap;
uniform bool use_procedural_leaf = true;
uniform vec4 leaf_color_top : source_color = vec4(0.86, 0.63, 0.29, 1.0);
uniform vec4 leaf_color_base : source_color = vec4(0.58, 0.30, 0.17, 1.0);
uniform float vein_strength : hint_range(0.0, 1.0) = 0.35;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.9;
uniform float alpha_clip : hint_range(0.0, 1.0) = 0.4;

group_uniforms Flutter;
uniform float card_flutter_strength : hint_range(0.0, 0.3) = 0.05;
uniform float card_flutter_speed : hint_range(0.0, 20.0) = 7.0;

group_uniforms SkyTint;
uniform bool sky_tint_enabled = false;
uniform float sky_tint_strength : hint_range(0.0, 1.0) = 0.3;
uniform float sky_night_desaturation : hint_range(0.0, 1.0) = 0.35;

varying float v_fade;

float procedural_leaf(vec2 uv, out float shade) {
	vec2 p = uv * 2.0 - 1.0;
	float body = 1.0 - smoothstep(0.72, 0.92, length(vec2(p.x * 1.8, p.y)));
	float tip = 1.0 - smoothstep(0.85, 1.0, abs(p.y));
	float vein = smoothstep(0.05, 0.0, abs(p.x)) * tip;
	shade = clamp(0.5 + 0.5 * p.y + vein * vein_strength, 0.0, 1.0);
	return clamp(body * tip, 0.0, 1.0);
}

void vertex() {
	float phase = INSTANCE_CUSTOM.y;
	v_fade = COLOR.a;
	float f = sin(TIME * card_flutter_speed + phase + UV.x * TAU) * card_flutter_strength;
	VERTEX.z += f * (UV.y - 0.5);
}

void fragment() {
	vec3 col;
	float mask;

	if (use_procedural_leaf) {
		float shade = 0.0;
		mask = procedural_leaf(UV, shade);
		col = mix(leaf_color_base.rgb, leaf_color_top.rgb, shade);
	} else {
		vec4 tex = texture(leaf_texture, UV);
		mask = tex.a;
		col = tex.rgb;
	}

	if (mask < alpha_clip) {
		discard;
	}

	if (sky_tint_enabled) {
		col = mix(col, col * sky_horizon_color.rgb, sky_tint_strength);
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		col = mix(col, vec3(lum), sky_night_strength * sky_night_desaturation);
	}

	ALBEDO = col;
	ALPHA = v_fade;
	ROUGHNESS = roughness_value;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}
