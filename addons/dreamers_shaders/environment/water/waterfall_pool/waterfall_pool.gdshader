// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Water/Shaders/waterfall_pool.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_schlick_ggx;

group_uniforms sky;
uniform vec4 sky_phase_weights = vec4(0.0, 1.0, 0.0, 0.0);
uniform float sky_night_strength = 0.0;
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.00, 1.0);
uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
group_uniforms;

group_uniforms textures;
uniform sampler2D water_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water_texture2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D caustics_texture : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D brush_texture : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D foam_noise : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec2 uv_scale_a = vec2(2.0, 2.0);
uniform vec2 uv_scale_b = vec2(3.5, 3.5);
uniform vec2 scroll_a = vec2(0.04, 0.02);
uniform vec2 scroll_b = vec2(-0.03, 0.05);
uniform float texture_strength : hint_range(0.0, 1.0) = 0.45;
group_uniforms;

group_uniforms flow;
uniform float flow_speed : hint_range(0.0, 4.0) = 1.0;
group_uniforms;

group_uniforms palette_dawn;
uniform vec4 dawn_shallow : source_color = vec4(0.95, 0.88, 0.92, 1.0);
uniform vec4 dawn_mid : source_color = vec4(0.78, 0.78, 0.92, 1.0);
uniform vec4 dawn_deep : source_color = vec4(0.42, 0.50, 0.78, 1.0);
group_uniforms;

group_uniforms palette_noon;
uniform vec4 noon_shallow : source_color = vec4(0.78, 0.95, 1.00, 1.0);
uniform vec4 noon_mid : source_color = vec4(0.42, 0.78, 0.92, 1.0);
uniform vec4 noon_deep : source_color = vec4(0.10, 0.35, 0.72, 1.0);
group_uniforms;

group_uniforms palette_dusk;
uniform vec4 dusk_shallow : source_color = vec4(1.00, 0.78, 0.82, 1.0);
uniform vec4 dusk_mid : source_color = vec4(0.78, 0.52, 0.78, 1.0);
uniform vec4 dusk_deep : source_color = vec4(0.35, 0.22, 0.55, 1.0);
group_uniforms;

group_uniforms palette_night;
uniform vec4 night_shallow : source_color = vec4(0.42, 0.62, 0.85, 1.0);
uniform vec4 night_mid : source_color = vec4(0.18, 0.28, 0.55, 1.0);
uniform vec4 night_deep : source_color = vec4(0.04, 0.08, 0.20, 1.0);
group_uniforms;

uniform float palette_strength : hint_range(0.0, 1.0) = 0.85;

group_uniforms depth;
uniform float depth_distance : hint_range(0.1, 20.0) = 4.5;
uniform float depth_falloff : hint_range(0.5, 6.0) = 1.8;
uniform float radial_depth_mix : hint_range(0.0, 1.0) = 0.45;
uniform vec2 impact_uv = vec2(0.5, 0.5);
uniform float impact_falloff : hint_range(0.5, 6.0) = 2.0;
group_uniforms;

group_uniforms refraction;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform float refraction_strength : hint_range(0.0, 0.2) = 0.035;
uniform float refraction_mix : hint_range(0.0, 1.0) = 0.55;
uniform vec4 absorption_tint : source_color = vec4(0.85, 0.65, 0.55, 1.0);
uniform float absorption_strength : hint_range(0.0, 1.0) = 0.25;
group_uniforms;

group_uniforms surface;
uniform float normal_strength : hint_range(0.0, 2.0) = 0.50;
uniform float normal_depth : hint_range(0.0, 1.0) = 0.45;
uniform float roughness_uv : hint_range(0.0, 1.0) = 0.15;
uniform float metallic_uv : hint_range(0.0, 1.0) = 0.05;
uniform float specular_uv : hint_range(0.0, 1.0) = 0.55;
group_uniforms;

group_uniforms sky_reflection;
uniform float sky_reflection_strength : hint_range(0.0, 1.0) = 0.45;
uniform float sky_reflection_fresnel_power : hint_range(0.5, 8.0) = 3.5;
uniform float sky_reflection_zenith_mix : hint_range(0.0, 1.0) = 0.55;
uniform float sky_reflection_distortion : hint_range(0.0, 0.3) = 0.06;
uniform vec4 sky_reflection_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
group_uniforms;

group_uniforms caustics;
uniform vec4 caustics_color : source_color = vec4(1.0, 0.96, 0.85, 1.0);
uniform float caustics_intensity : hint_range(0.0, 4.0) = 1.4;
uniform float caustics_scale : hint_range(0.5, 12.0) = 3.5;
uniform float caustics_speed : hint_range(0.0, 3.0) = 0.4;
uniform float caustics_sharpness : hint_range(0.5, 6.0) = 2.2;
uniform float caustics_shallow_bias : hint_range(0.0, 1.0) = 0.6;
group_uniforms;

group_uniforms brush_stroke;
uniform vec2 brush_uv_scale = vec2(1.8, 1.8);
uniform vec2 brush_scroll = vec2(0.02, -0.015);
uniform float brush_strength : hint_range(0.0, 1.0) = 0.40;
uniform float brush_contrast : hint_range(0.5, 6.0) = 2.4;
uniform float brush_threshold : hint_range(0.0, 1.0) = 0.45;
uniform float brush_hard_edge : hint_range(0.0, 0.5) = 0.08;
uniform vec4 brush_tint_light : source_color = vec4(1.00, 1.00, 1.00, 1.0);
uniform vec4 brush_tint_dark : source_color = vec4(0.55, 0.72, 0.95, 1.0);
group_uniforms;

group_uniforms impact_foam;
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float foam_radius : hint_range(0.0, 1.0) = 0.30;
uniform float foam_intensity : hint_range(0.0, 3.0) = 1.4;
uniform float foam_hard_step : hint_range(0.0, 1.0) = 0.55;
uniform float foam_hard_soft : hint_range(0.01, 0.4) = 0.12;
uniform float foam_pattern_scale : hint_range(0.5, 12.0) = 4.0;
uniform float foam_pulse_speed : hint_range(0.0, 5.0) = 1.0;
uniform float foam_pulse_amount : hint_range(0.0, 1.0) = 0.30;
group_uniforms;

group_uniforms sparkles;
uniform vec4 sparkle_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float sparkle_scale : hint_range(0.1, 10.0) = 4.0;
uniform float sparkle_speed : hint_range(0.0, 5.0) = 0.8;
uniform float sparkle_threshold : hint_range(0.5, 1.0) = 0.90;
uniform float sparkle_intensity : hint_range(0.0, 5.0) = 1.0;
group_uniforms;

group_uniforms quantize;
uniform bool quantize_enabled = false;
uniform float quantize_steps : hint_range(2.0, 32.0) = 8.0;
uniform float quantize_mix : hint_range(0.0, 1.0) = 0.55;
group_uniforms;

varying vec2 v_uv;
varying vec3 v_world_pos;
varying vec3 v_world_normal;

vec3 blend_palette(vec3 c_dawn, vec3 c_noon, vec3 c_dusk, vec3 c_night) {
	vec4 w = sky_phase_weights;
	vec4 ws = w * w * (3.0 - 2.0 * w);
	float sum = ws.x + ws.y + ws.z + ws.w;
	ws = (sum > 0.001) ? ws / sum : w;
	vec3 base = c_dawn * ws.x + c_noon * ws.y + c_dusk * ws.z + c_night * ws.w;
	vec3 sky_tint = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.5);
	float sky_absorb = 0.20 * (1.0 - sky_night_strength * 0.6);
	base = mix(base, base * (sky_tint * 1.6 + 0.4), sky_absorb);
	return base;
}

vec3 compute_sky_reflection(float look_dir_y) {
	float t = clamp(look_dir_y, 0.0, 1.0);
	vec3 sc = mix(sky_horizon_color.rgb, sky_top_color.rgb, t * sky_reflection_zenith_mix);
	return sc * sky_reflection_tint.rgb;
}

float linear_depth(float raw, mat4 inv_proj, vec2 uv) {
	vec3 ndc = vec3(uv * 2.0 - 1.0, raw);
	vec4 view = inv_proj * vec4(ndc, 1.0);
	return -view.z / view.w;
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float pnoise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float hard_smooth(float v, float step_v, float soft) {
	float a = smoothstep(step_v - soft, step_v + soft, v);
	float b = smoothstep(step_v - soft * 0.25, step_v + soft * 0.25, v);
	return mix(a, b, 0.65);
}

vec3 quantize_color(vec3 c, float steps) {
	return floor(c * steps + 0.5) / steps;
}

void vertex() {
	v_uv = UV;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float t = TIME * flow_speed;

	vec2 uv_a = v_uv * uv_scale_a + scroll_a * t;
	vec2 uv_b = v_uv * uv_scale_b + scroll_b * t;
	vec4 tex_a = texture(water_texture, uv_a);
	vec4 tex_b = texture(water_texture2, uv_b);
	vec3 tex_blend = mix(tex_a.rgb, tex_b.rgb, 0.5);

	float eps = 0.005;
	float h_l = dot(texture(water_texture, uv_a - vec2(eps, 0.0)).rgb, vec3(0.333))
		* dot(texture(water_texture2, uv_b - vec2(eps, 0.0)).rgb, vec3(0.333));
	float h_r = dot(texture(water_texture, uv_a + vec2(eps, 0.0)).rgb, vec3(0.333))
		* dot(texture(water_texture2, uv_b + vec2(eps, 0.0)).rgb, vec3(0.333));
	float h_d = dot(texture(water_texture, uv_a - vec2(0.0, eps)).rgb, vec3(0.333))
		* dot(texture(water_texture2, uv_b - vec2(0.0, eps)).rgb, vec3(0.333));
	float h_u = dot(texture(water_texture, uv_a + vec2(0.0, eps)).rgb, vec3(0.333))
		* dot(texture(water_texture2, uv_b + vec2(0.0, eps)).rgb, vec3(0.333));
	vec3 n_perturb = normalize(vec3((h_l - h_r) * normal_strength, (h_d - h_u) * normal_strength, 1.0));
	NORMAL_MAP = n_perturb * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = normal_depth;

	vec3 shallow = blend_palette(dawn_shallow.rgb, noon_shallow.rgb, dusk_shallow.rgb, night_shallow.rgb);
	vec3 mid_c = blend_palette(dawn_mid.rgb, noon_mid.rgb, dusk_mid.rgb, night_mid.rgb);
	vec3 deep = blend_palette(dawn_deep.rgb, noon_deep.rgb, dusk_deep.rgb, night_deep.rgb);

	float raw_d = texture(depth_texture, SCREEN_UV).r;
	float scene_d= linear_depth(raw_d, INV_PROJECTION_MATRIX, SCREEN_UV);
	float surf_d = -(VIEW_MATRIX * vec4(v_world_pos, 1.0)).z;
	float water_depth = max(scene_d - surf_d, 0.0);
	float screen_depth_t = 1.0 - exp(-pow(water_depth / max(depth_distance, 0.001), depth_falloff));

	vec2 d_uv = v_uv - impact_uv;
	float radial = clamp(length(d_uv) * 2.0, 0.0, 1.0);
	float radial_depth_t = pow(radial, impact_falloff);

	float depth_t = mix(screen_depth_t, radial_depth_t, radial_depth_mix);
	depth_t = clamp(depth_t, 0.0, 1.0);

	vec3 palette_color;
	if (depth_t < 0.5) {
		palette_color = mix(shallow, mid_c, depth_t * 2.0);
	} else {
		palette_color = mix(mid_c, deep, (depth_t - 0.5) * 2.0);
	}

	vec3 base_water = mix(vec3(1.0), tex_blend, texture_strength);
	vec3 water_color = mix(base_water, palette_color, palette_strength);

	vec2 ref_uv = SCREEN_UV + n_perturb.xy * refraction_strength;
	vec3 refracted = texture(screen_texture, ref_uv).rgb;
	if (absorption_strength > 0.001) {
		vec3 absorbed = refracted * (1.0 - absorption_tint.rgb * absorption_strength * depth_t);
		refracted = mix(refracted, absorbed, absorption_strength * depth_t);
	}
	water_color = mix(refracted, water_color, refraction_mix);

	vec3 view_dir = normalize(CAMERA_POSITION_WORLD - v_world_pos);
	vec3 normal_world = normalize(v_world_normal + vec3(n_perturb.x, 0.0, n_perturb.y) * 0.3);
	float fresnel_base = 1.0 - max(dot(view_dir, normal_world), 0.0);
	float day_mask = 1.0 - sky_night_strength;

	vec3 reflect_dir = reflect(-view_dir, normal_world);
	reflect_dir.xz += n_perturb.xy * sky_reflection_distortion;
	reflect_dir = normalize(reflect_dir);
	vec3 sky_col = compute_sky_reflection(reflect_dir.y);
	float fresnel_sky = pow(fresnel_base, sky_reflection_fresnel_power);
	water_color = mix(water_color, sky_col, fresnel_sky * sky_reflection_strength * mix(0.4, 1.0, day_mask));

	vec2 c_uv_a = v_uv * caustics_scale + vec2(t * caustics_speed * 0.7, t * caustics_speed * 0.3);
	vec2 c_uv_b = v_uv * caustics_scale * 1.4 - vec2(t * caustics_speed * 0.4, t * caustics_speed * 0.6);
	float c_a = texture(caustics_texture, c_uv_a).r;
	float c_b = texture(caustics_texture, c_uv_b).r;
	float caustics_raw = pow(c_a * c_b, caustics_sharpness);
	float shallow_factor = 1.0 - depth_t * caustics_shallow_bias;
	vec3 caustic_emit = caustics_color.rgb * caustics_raw * caustics_intensity * shallow_factor * day_mask;

	vec2 brush_uv = v_uv * brush_uv_scale + brush_scroll * t;
	float brush_raw = texture(brush_texture, brush_uv).r;
	float brush_c = clamp((brush_raw - 0.5) * brush_contrast + 0.5, 0.0, 1.0);
	float brush_mask = smoothstep(brush_threshold - brush_hard_edge, brush_threshold + brush_hard_edge, brush_c);
	vec3 brush_tint = mix(brush_tint_dark.rgb, brush_tint_light.rgb, brush_mask);
	water_color = mix(water_color, water_color * brush_tint, brush_strength);

	float r_norm = length(d_uv) / max(foam_radius, 0.001);
	float r_clamp = clamp(r_norm, 0.0, 1.0);
	float ring_curve = pow(1.0 - r_clamp, 1.5);
	vec2 foam_uv = v_uv * foam_pattern_scale + vec2(t * 0.15, -t * 0.10);
	float foam_pattern = texture(foam_noise, foam_uv).r;
	foam_pattern = hard_smooth(foam_pattern, foam_hard_step, foam_hard_soft);
	float foam_pulse = mix(1.0 - foam_pulse_amount, 1.0,
		sin(t * foam_pulse_speed + length(d_uv) * 10.0) * 0.5 + 0.5);
	float foam_mask = ring_curve * foam_pattern * foam_pulse * foam_intensity;
	foam_mask = clamp(foam_mask, 0.0, 1.0);

	vec2 sp_uv = v_uv * sparkle_scale + vec2(t * sparkle_speed * 0.3, t * sparkle_speed * 0.5);
	float sp_a = pnoise2(sp_uv);
	float sp_b = pnoise2(sp_uv * 1.7 - vec2(t * sparkle_speed * 0.4, 0.0));
	float sp_raw = sp_a * sp_b;
	float sparkle_mask = smoothstep(sparkle_threshold, sparkle_threshold + 0.04, sp_raw);
	vec3 sparkle_emit = sparkle_color.rgb * sparkle_mask * sparkle_intensity * fresnel_base * day_mask;

	vec3 final_color = water_color;
	final_color = mix(final_color, foam_color.rgb, foam_mask);

	if (quantize_enabled) {
		vec3 qc = quantize_color(final_color, quantize_steps);
		final_color = mix(final_color, qc, quantize_mix);
	}

	ALBEDO = final_color;
	EMISSION = caustic_emit + sparkle_emit;
	ROUGHNESS = mix(roughness_uv, 0.75, foam_mask);
	METALLIC = metallic_uv;
	SPECULAR = specular_uv;
	ALPHA = 1.0;
}
