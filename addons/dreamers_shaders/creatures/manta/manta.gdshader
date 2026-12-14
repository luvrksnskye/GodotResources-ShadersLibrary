// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Creatures/Manta/Shaders/npr_manta_body.gdshader
shader_type spatial;
render_mode cull_back, depth_prepass_alpha, diffuse_burley, specular_disabled;

group_uniforms Color;
uniform sampler2D albedo_tex : source_color, hint_default_white;
uniform vec4 base_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform bool alpha_from_albedo = false;

group_uniforms Normals;
uniform sampler2D normal_tex : hint_normal;
uniform float normal_strength : hint_range(0.0, 2.0) = 0.0;

group_uniforms Lighting;
uniform float light_tint_strength : hint_range(0.0, 1.0) = 0.5;

group_uniforms Terminator;
uniform float terminator_position : hint_range(0.0, 1.0) = 0.555;
uniform float terminator_hardness : hint_range(0.0, 1.0) = 0.7;
uniform bool terminator_gradient_enabled = true;
uniform vec4 terminator_start_color : source_color = vec4(1.0, 0.956, 0.658, 1.0);
uniform vec4 terminator_end_color : source_color = vec4(1.0, 0.896, 0.665, 1.0);
uniform float terminator_width : hint_range(0.0, 0.5) = 0.1;

group_uniforms Subsurface_Shadow;
uniform vec4 sss_color : source_color = vec4(0.745, 0.509, 0.509, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.546, 0.597, 0.768, 1.0);
uniform float shadow_transition : hint_range(0.0, 1.0) = 0.3;

group_uniforms Shadow_Maps;
uniform sampler2D occlusion_tex : hint_default_white;
uniform sampler2D unshaded_tex : hint_default_black;

group_uniforms Metal_Specular;
uniform sampler2D matcap_tex : source_color, hint_default_white;
uniform sampler2D metallic_tex : hint_default_black;
uniform vec4 metal_matcap_color : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform float metal_matcap_boost : hint_range(0.0, 4.0) = 2.0;
uniform vec4 specular_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float specular_intensity : hint_range(0.0, 5.0) = 0.0;
uniform float specular_size : hint_range(0.0, 1.0) = 0.25;

group_uniforms Emission;
uniform sampler2D emission_tex : hint_default_black;
uniform vec4 emission_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float emission_strength : hint_range(0.0, 50.0) = 0.0;

group_uniforms Rim;
uniform bool rim_enabled = false;
uniform vec4 rim_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float rim_strength : hint_range(0.0, 4.0) = 0.6;
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;

group_uniforms Opacity;
uniform sampler2D opacity_tex : hint_default_white;
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.5;

group_uniforms Night_Glow;
uniform bool glow_enabled = true;
uniform vec4 glow_color : source_color = vec4(0.58, 0.82, 1.0, 1.0);
uniform float glow_strength : hint_range(0.0, 50.0) = 6.0;
uniform float glow_threshold : hint_range(0.0, 1.0) = 0.6;
uniform float glow_softness : hint_range(0.001, 0.5) = 0.14;
uniform float glow_saturation_gate : hint_range(0.0, 1.0) = 0.55;
uniform bool glow_use_sky_night = true;
uniform float glow_night_manual : hint_range(0.0, 1.0) = 1.0;
uniform float glow_pulse_amount : hint_range(0.0, 1.0) = 0.15;
uniform float glow_pulse_speed : hint_range(0.0, 8.0) = 1.2;

uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

varying float v_occlusion;
varying float v_unshaded;

vec3 npr_tint(float lit) {
	float p = terminator_position;
	float w = max(terminator_width, 0.0001);
	float soft = mix(0.06, 0.0008, terminator_hardness);
	float light_amt = smoothstep(p - soft, p + soft, lit);
	float depth = clamp((p - lit) / max(shadow_transition, 0.0001), 0.0, 1.0);
	vec3 shadow_tint = mix(sss_color.rgb, shadow_color.rgb, depth);
	vec3 tint = mix(shadow_tint, vec3(1.0), light_amt);
	if (terminator_gradient_enabled) {
		float band = smoothstep(w, 0.0, abs(lit - p));
		float g = clamp((lit - p) / w * 0.5 + 0.5, 0.0, 1.0);
		vec3 band_col = mix(terminator_end_color.rgb, terminator_start_color.rgb, g);
		tint = mix(tint, band_col, band * (1.0 - light_amt));
	}
	return tint;
}

float whiteness_mask(vec3 col) {
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	float mx = max(col.r, max(col.g, col.b));
	float mn = min(col.r, min(col.g, col.b));
	float sat = (mx - mn) / max(mx, 0.0001);
	float whiteness = lum * (1.0 - sat * glow_saturation_gate);
	return smoothstep(glow_threshold - glow_softness, glow_threshold + glow_softness, whiteness);
}

void fragment() {
	vec4 alb = texture(albedo_tex, UV) * base_color;
	float op = texture(opacity_tex, UV).r;
	float a = alpha_from_albedo ? alb.a : 1.0;
	ALPHA = a * op;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;
	if (normal_strength > 0.0) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_strength;
	}
	v_occlusion = texture(occlusion_tex, UV).r;
	v_unshaded = texture(unshaded_tex, UV).r;
	vec2 muv = NORMAL.xy * 0.5 + 0.5;
	vec3 matcap = texture(matcap_tex, muv).rgb * metal_matcap_color.rgb * metal_matcap_boost;
	float metal_mask = texture(metallic_tex, UV).r;
	ALBEDO = mix(alb.rgb, alb.rgb * matcap, metal_mask);
	METALLIC = 0.0;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	float em = texture(emission_tex, UV).r;
	EMISSION = alb.rgb * emission_color.rgb * em * emission_strength;
	if (rim_enabled) {
		float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
		EMISSION += rim_color.rgb * pow(1.0 - ndv, rim_power) * rim_strength;
	}
	if (glow_enabled) {
		float mask = whiteness_mask(alb.rgb);
		float night = glow_use_sky_night ? sky_night_strength : glow_night_manual;
		float pulse = 1.0 - glow_pulse_amount + glow_pulse_amount * (0.5 + 0.5 * sin(TIME * glow_pulse_speed));
		EMISSION += glow_color.rgb * mask * glow_strength * night * pulse;
	}
}

void light() {
	float ndl = dot(normalize(NORMAL), normalize(LIGHT));
	float half_l = ndl * 0.5 + 0.5;
	float lit = half_l * ATTENUATION;
	lit = min(lit, v_occlusion);
	lit = max(lit, v_unshaded);
	vec3 tint = npr_tint(lit);
	float lum = dot(LIGHT_COLOR.rgb, vec3(0.299, 0.587, 0.114));
	vec3 light_influence = mix(vec3(lum), LIGHT_COLOR.rgb, light_tint_strength);
	DIFFUSE_LIGHT += tint * light_influence;
	if (specular_intensity > 0.0) {
		vec3 H = normalize(VIEW + LIGHT);
		float ndh = max(dot(normalize(NORMAL), H), 0.0);
		float thr = 1.0 - specular_size;
		float spec = smoothstep(thr - 0.01, thr + 0.01, ndh);
		SPECULAR_LIGHT += spec * specular_intensity * specular_color.rgb * light_influence * ATTENUATION;
	}
}
