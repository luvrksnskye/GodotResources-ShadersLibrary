// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Sky/Shaders/waterfall.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert, specular_schlick_ggx;

group_uniforms sky;
uniform vec4 sky_phase_weights = vec4(0.0, 1.0, 0.0, 0.0);
uniform float sky_night_strength = 0.0;
uniform float sky_deep_night_weight = 0.0;
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.00, 1.0);
uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
group_uniforms;

group_uniforms base_textures;
uniform sampler2D base_color_texture : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D water_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water_texture2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D brush_texture : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_scale2 = vec2(1.5, 1.5);
uniform vec2 uv_scale3 = vec2(0.6, 0.4);
uniform vec2 scroll = vec2(0.0, -0.6);
uniform vec2 scroll2 = vec2(0.0, -0.9);
uniform vec2 scroll3 = vec2(0.0, -0.35);
uniform float overlay_alpha : hint_range(0.0, 1.0) = 1.0;
uniform float macro_layer_strength : hint_range(0.0, 1.0) = 0.65;
group_uniforms;

group_uniforms brush_stroke;
uniform vec2 brush_uv_scale = vec2(2.0, 4.0);
uniform vec2 brush_scroll = vec2(0.0, -0.45);
uniform float brush_strength : hint_range(0.0, 1.0) = 0.55;
uniform float brush_contrast : hint_range(0.5, 6.0) = 2.6;
uniform float brush_threshold : hint_range(0.0, 1.0) = 0.42;
uniform float brush_hard_edge : hint_range(0.0, 0.5) = 0.08;
uniform vec4 brush_tint_light : source_color = vec4(1.00, 1.00, 1.00, 1.0);
uniform vec4 brush_tint_dark : source_color = vec4(0.55, 0.70, 0.92, 1.0);
group_uniforms;

group_uniforms displacement;
uniform sampler2D displacement_tut : filter_linear_mipmap, repeat_enable;
uniform vec2 uv_dis_scale = vec2(1.0, 1.0);
uniform vec2 dis_scroll = vec2(0.0, -0.4);
uniform float displace_parameter : hint_range(-2.0, 2.0) = 0.15;
group_uniforms;

group_uniforms flow;
uniform float flow_direction : hint_range(-1.0, 1.0) = 1.0;
uniform float flow_speed : hint_range(0.0, 4.0) = 1.0;
uniform bool uv_flip_v = false;
group_uniforms;

group_uniforms palette_dawn;
uniform vec4 dawn_shallow : source_color = vec4(0.98, 0.92, 0.95, 1.0);
uniform vec4 dawn_mid : source_color = vec4(0.85, 0.88, 0.96, 1.0);
uniform vec4 dawn_deep : source_color = vec4(0.55, 0.65, 0.88, 1.0);
group_uniforms;

group_uniforms palette_noon;
uniform vec4 noon_shallow : source_color = vec4(0.92, 0.98, 1.00, 1.0);
uniform vec4 noon_mid : source_color = vec4(0.62, 0.88, 0.96, 1.0);
uniform vec4 noon_deep : source_color = vec4(0.30, 0.55, 0.85, 1.0);
group_uniforms;

group_uniforms palette_dusk;
uniform vec4 dusk_shallow : source_color = vec4(1.00, 0.88, 0.92, 1.0);
uniform vec4 dusk_mid : source_color = vec4(0.92, 0.68, 0.85, 1.0);
uniform vec4 dusk_deep : source_color = vec4(0.55, 0.42, 0.72, 1.0);
group_uniforms;

group_uniforms palette_night;
uniform vec4 night_shallow : source_color = vec4(0.72, 0.85, 0.98, 1.0);
uniform vec4 night_mid : source_color = vec4(0.38, 0.48, 0.78, 1.0);
uniform vec4 night_deep : source_color = vec4(0.10, 0.15, 0.32, 1.0);
group_uniforms;

uniform float palette_strength : hint_range(0.0, 1.0) = 0.55;

group_uniforms quantize;
uniform bool quantize_enabled = false;
uniform float quantize_steps : hint_range(2.0, 32.0) = 8.0;
uniform float quantize_mix : hint_range(0.0, 1.0) = 0.65;
group_uniforms;

group_uniforms iridescence;
uniform vec4 irid_color_a : source_color = vec4(0.95, 0.78, 0.95, 1.0);
uniform vec4 irid_color_b : source_color = vec4(0.75, 0.85, 1.00, 1.0);
uniform vec4 irid_color_c : source_color = vec4(0.95, 0.95, 0.85, 1.0);
uniform float irid_strength : hint_range(0.0, 1.0) = 0.22;
uniform float irid_power : hint_range(1.0, 8.0) = 3.0;
group_uniforms;

group_uniforms sky_reflection;
uniform float sky_reflection_strength : hint_range(0.0, 1.0) = 0.35;
uniform float sky_reflection_fresnel_power : hint_range(0.5, 8.0) = 3.0;
uniform float sky_reflection_zenith_mix : hint_range(0.0, 1.0) = 0.55;
uniform float sky_reflection_distortion : hint_range(0.0, 0.3) = 0.05;
uniform vec4 sky_reflection_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
group_uniforms;

group_uniforms refraction;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform float refraction_strength : hint_range(0.0, 0.2) = 0.025;
uniform float refraction_mix : hint_range(0.0, 1.0) = 0.45;
uniform vec4 absorption_tint : source_color = vec4(0.85, 0.65, 0.55, 1.0);
uniform float absorption_strength : hint_range(0.0, 1.0) = 0.15;
group_uniforms;

group_uniforms surface;
uniform float normal_strength : hint_range(0.0, 2.0) = 0.45;
uniform float normal_depth : hint_range(0.0, 1.0) = 0.50;
uniform float roughness_uv : hint_range(0.0, 1.0) = 0.20;
uniform float metallic_uv : hint_range(0.0, 1.0) = 0.10;
uniform float specular_uv : hint_range(0.0, 1.0) = 0.55;
group_uniforms;

group_uniforms volumetric;
uniform vec4 volume_dark_color : source_color = vec4(0.06, 0.10, 0.22, 1.0);
uniform float volume_darkness : hint_range(0.0, 1.0) = 0.55;
uniform float volume_falloff : hint_range(0.5, 6.0) = 2.2;
uniform float volume_edge_softness: hint_range(0.0, 0.5) = 0.18;
uniform float volume_calm_boost : hint_range(0.0, 1.0) = 0.45;
group_uniforms;

group_uniforms inner_glows;
uniform vec4 inner_glow_color : source_color = vec4(0.75, 0.92, 1.00, 1.0);
uniform float inner_glow_intensity : hint_range(0.0, 4.0) = 1.2;
uniform float inner_glow_scale : hint_range(0.5, 12.0) = 3.5;
uniform float inner_glow_speed : hint_range(0.0, 3.0) = 0.8;
uniform float inner_glow_pulse_speed : hint_range(0.0, 5.0) = 1.5;
uniform float inner_glow_threshold : hint_range(0.0, 1.0) = 0.55;
uniform float inner_glow_sharpness : hint_range(1.0, 12.0) = 5.0;
uniform vec4 inner_glow_night_color : source_color = vec4(0.55, 0.78, 1.00, 1.0);
group_uniforms;

group_uniforms turbulence;
uniform float turbulence_strength : hint_range(0.0, 2.0) = 0.55;
uniform float turbulence_scale : hint_range(0.5, 12.0) = 3.0;
uniform float turbulence_speed : hint_range(0.0, 4.0) = 1.4;
uniform float turbulence_contrast : hint_range(0.5, 4.0) = 1.8;
group_uniforms;

group_uniforms mist;
uniform vec4 mist_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float mist_base_strength : hint_range(0.0, 2.0) = 0.85;
uniform float mist_base_height : hint_range(0.0, 0.5) = 0.22;
uniform float mist_base_softness : hint_range(0.05, 0.5) = 0.18;
uniform float mist_edge_strength : hint_range(0.0, 1.5) = 0.40;
uniform float mist_noise_scale : hint_range(0.5, 12.0) = 3.0;
uniform float mist_noise_speed : hint_range(0.0, 3.0) = 0.6;
group_uniforms;

group_uniforms foam;
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float foam_top_threshold : hint_range(0.0, 1.0) = 0.18;
uniform float foam_top_softness : hint_range(0.01, 0.5) = 0.12;
uniform float foam_top_intensity : hint_range(0.0, 3.0) = 1.0;
uniform float foam_edge_width : hint_range(0.0, 0.4) = 0.06;
uniform float foam_edge_intensity : hint_range(0.0, 3.0) = 0.6;
uniform float foam_base_threshold : hint_range(0.0, 1.0) = 0.78;
uniform float foam_base_softness : hint_range(0.01, 0.5) = 0.18;
uniform float foam_base_intensity : hint_range(0.0, 3.0) = 1.4;
uniform float foam_pattern_contrast : hint_range(0.5, 4.0) = 1.6;
uniform float foam_hard_strength : hint_range(0.0, 1.0) = 0.65;
uniform float foam_hard_step : hint_range(0.0, 1.0) = 0.55;
uniform float foam_hard_softness : hint_range(0.01, 0.4) = 0.10;
group_uniforms;

group_uniforms sparkles;
uniform vec4 sparkle_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float sparkle_scale : hint_range(0.1, 10.0) = 3.5;
uniform float sparkle_speed : hint_range(0.0, 5.0) = 1.2;
uniform float sparkle_threshold : hint_range(0.5, 1.0) = 0.88;
uniform float sparkle_intensity : hint_range(0.0, 5.0) = 1.2;
group_uniforms;

group_uniforms crest_highlights;
uniform bool crest_highlights_enabled = true;
uniform vec4 crest_highlight_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float crest_highlight_intensity : hint_range(0.0, 3.0) = 0.7;
uniform float crest_highlight_threshold : hint_range(0.0, 1.0) = 0.55;
uniform float crest_highlight_softness : hint_range(0.01, 0.5) = 0.18;
uniform float crest_highlight_fresnel_bias : hint_range(0.0, 1.0) = 0.5;
group_uniforms;

group_uniforms caustic_rim;
uniform bool caustic_rim_enabled = true;
uniform float caustic_rim_thickness : hint_range(0.0, 1.0) = 0.20;
uniform float caustic_rim_sharpness : hint_range(0.5, 10.0) = 3.5;
uniform float caustic_rim_intensity : hint_range(0.0, 3.0) = 1.4;
uniform vec4 caustic_rim_color : source_color = vec4(1.0, 0.98, 0.92, 1.0);
uniform float caustic_rim_pulse_speed : hint_range(0.0, 5.0) = 1.2;
uniform float caustic_rim_pulse_amount : hint_range(0.0, 1.0) = 0.25;
group_uniforms;

group_uniforms veining;
uniform sampler2D foam_noise : source_color, filter_linear_mipmap, repeat_enable;
uniform float veining_strength : hint_range(0.0, 4.0) = 1.2;
uniform vec4 veining_color : source_color = vec4(1.0, 0.95, 0.92, 1.0);
uniform float veining_scale : hint_range(0.5, 20.0) = 4.0;
uniform float veining_speed : hint_range(0.0, 1.0) = 0.18;
uniform float veining_sharpness : hint_range(1.0, 12.0) = 4.5;
uniform float veining_pulse_speed : hint_range(0.0, 5.0) = 1.3;
uniform float veining_pulse_amount : hint_range(0.0, 1.0) = 0.40;
group_uniforms;

group_uniforms bioluminescence;
uniform vec4 bio_color : source_color = vec4(0.45, 0.95, 1.00, 1.0);
uniform float bio_intensity : hint_range(0.0, 3.0) = 0.0;
uniform float bio_max_intensity : hint_range(0.0, 3.0) = 1.2;
uniform float bio_threshold : hint_range(0.0, 1.0) = 0.6;
group_uniforms;

group_uniforms ocean_response;
uniform float ocean_height = 0.0;
uniform float ocean_blend_strength : hint_range(0.0, 1.0) = 0.65;
uniform float ocean_blend_range : hint_range(0.0, 5.0) = 1.4;
uniform float ocean_impact_foam_boost : hint_range(0.0, 3.0) = 1.6;
uniform vec4 ocean_impact_glow_color : source_color = vec4(1.0, 0.95, 0.88, 1.0);
uniform float ocean_impact_glow_intensity : hint_range(0.0, 5.0) = 1.8;
group_uniforms;

varying vec2 v_uv;
varying vec3 v_world_pos;
varying vec3 v_world_normal;
varying float v_displace_amount;

vec2 scaled_uv(vec2 uv, vec2 scale) {
	vec2 c = vec2(0.5);
	return (uv - c) * scale + c;
}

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

float fbm3(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * pnoise2(p);
		p *= 2.0;
		a *= 0.5;
	}
	return v;
}

float compute_veining(vec2 wp_xz, float t) {
	vec2 uv_a = wp_xz * 0.05 * veining_scale + vec2(t * veining_speed, t * veining_speed * 0.3);
	vec2 uv_b = wp_xz * 0.05 * veining_scale * 1.7 - vec2(t * veining_speed * 0.6, t * veining_speed * 0.9);
	float a = texture(foam_noise, uv_a).r;
	float b = texture(foam_noise, uv_b).r;
	float raw = a * b;
	float veined = pow(raw, veining_sharpness);
	float pulse = sin(t * veining_pulse_speed + a * 6.28 + b * 4.71) * 0.5 + 0.5;
	float pfactor = mix(1.0 - veining_pulse_amount, 1.0 + veining_pulse_amount * 0.5, pulse);
	return clamp(veined * pfactor * 6.0, 0.0, 1.0);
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
	vec2 dis_uv = scaled_uv(UV, uv_dis_scale);
	dis_uv += TIME * dis_scroll * flow_speed;

	vec4 dis_sample = texture(displacement_tut, dis_uv);
	vec3 disp = (NORMAL + dis_sample.xyz) * displace_parameter;
	VERTEX += disp;

	v_uv = uv_flip_v ? vec2(UV.x, 1.0 - UV.y) : UV;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_displace_amount = length(disp);
}

void fragment() {
	float t = TIME * flow_speed;
	float flow_dir = flow_direction;

	vec4 base_col = texture(base_color_texture, v_uv);

	vec2 uv1 = scaled_uv(v_uv, uv_scale);
	uv1 += t * scroll * flow_dir;
	vec4 tex1 = texture(water_texture, uv1);

	vec2 uv2 = scaled_uv(v_uv, uv_scale2);
	uv2 += t * scroll2 * flow_dir;
	vec4 tex2 = texture(water_texture2, uv2);

	vec2 uv3 = scaled_uv(v_uv, uv_scale3);
	uv3 += t * scroll3 * flow_dir;
	vec4 tex3 = texture(water_texture, uv3);

	vec4 overlay = tex1 * tex2 * overlay_alpha;
	float macro = mix(1.0, tex3.r, macro_layer_strength);
	overlay.rgb *= macro;
	vec4 combined = base_col + overlay;

	float flow_energy = clamp(dot(overlay.rgb, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
	float pattern = clamp(dot(combined.rgb, vec3(0.333)), 0.0, 1.0);
	pattern = pow(pattern, 1.0 / max(foam_pattern_contrast, 0.1));

	vec2 turb_uv = v_uv * turbulence_scale + vec2(t * turbulence_speed * 0.3, t * turbulence_speed);
	float turb_a = fbm3(turb_uv);
	float turb_b = fbm3(turb_uv * 1.7 + vec2(t * turbulence_speed * 0.6, -t * turbulence_speed * 0.4));
	float turbulence_raw = turb_a * turb_b;
	float turbulence_field = pow(turbulence_raw, 1.0 / max(turbulence_contrast, 0.1));
	pattern = mix(pattern, pattern * (0.5 + turbulence_field * 1.5), turbulence_strength * 0.6);
	pattern = clamp(pattern, 0.0, 1.0);

	float epsilon = 0.005;
	float h_l = dot(texture(water_texture, uv1 - vec2(epsilon, 0.0)).rgb, vec3(0.333))
		* dot(texture(water_texture2, uv2 - vec2(epsilon, 0.0)).rgb, vec3(0.333));
	float h_r = dot(texture(water_texture, uv1 + vec2(epsilon, 0.0)).rgb, vec3(0.333))
		* dot(texture(water_texture2, uv2 + vec2(epsilon, 0.0)).rgb, vec3(0.333));
	float h_d = dot(texture(water_texture, uv1 - vec2(0.0, epsilon)).rgb, vec3(0.333))
		* dot(texture(water_texture2, uv2 - vec2(0.0, epsilon)).rgb, vec3(0.333));
	float h_u = dot(texture(water_texture, uv1 + vec2(0.0, epsilon)).rgb, vec3(0.333))
		* dot(texture(water_texture2, uv2 + vec2(0.0, epsilon)).rgb, vec3(0.333));
	vec3 n_perturb = normalize(vec3((h_l - h_r) * normal_strength, (h_d - h_u) * normal_strength, 1.0));
	NORMAL_MAP = n_perturb * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = normal_depth;

	vec3 shallow = blend_palette(dawn_shallow.rgb, noon_shallow.rgb, dusk_shallow.rgb, night_shallow.rgb);
	vec3 mid_c = blend_palette(dawn_mid.rgb, noon_mid.rgb, dusk_mid.rgb, night_mid.rgb);
	vec3 deep = blend_palette(dawn_deep.rgb, noon_deep.rgb, dusk_deep.rgb, night_deep.rgb);

	float vert_t = clamp(v_uv.y, 0.0, 1.0);
	vec3 palette_color;
	if (vert_t < 0.5) {
		palette_color = mix(shallow, mid_c, vert_t * 2.0);
	} else {
		palette_color = mix(mid_c, deep, (vert_t - 0.5) * 2.0);
	}

	vec3 water_color = mix(combined.rgb, combined.rgb * palette_color, palette_strength);

	float dist_x = 1.0 - 2.0 * abs(v_uv.x - 0.5);
	float center_mask = smoothstep(volume_edge_softness, 1.0 - volume_edge_softness, dist_x);
	float low_energy = 1.0 - smoothstep(0.0, 0.4, flow_energy);
	float volume_mask = center_mask * mix(1.0, low_energy + 0.5, volume_calm_boost);
	volume_mask = pow(volume_mask, volume_falloff);
	water_color = mix(water_color, volume_dark_color.rgb, volume_mask * volume_darkness);

	vec2 ref_uv = SCREEN_UV + n_perturb.xy * refraction_strength;
	vec3 refracted = texture(screen_texture, ref_uv).rgb;
	if (absorption_strength > 0.001) {
		vec3 absorbed = refracted * (1.0 - absorption_tint.rgb * absorption_strength);
		refracted = mix(refracted, absorbed, absorption_strength);
	}
	water_color = mix(refracted, water_color, refraction_mix);

	vec3 view_dir = normalize(CAMERA_POSITION_WORLD - v_world_pos);
	vec3 normal_world = normalize(v_world_normal + vec3(n_perturb.x, 0.0, n_perturb.y) * 0.3);
	float fresnel_base = 1.0 - max(dot(view_dir, normal_world), 0.0);
	float fresnel = pow(fresnel_base, irid_power);
	float day_mask = 1.0 - sky_night_strength;

	vec3 reflect_dir = reflect(-view_dir, normal_world);
	reflect_dir.xz += n_perturb.xy * sky_reflection_distortion;
	reflect_dir = normalize(reflect_dir);
	vec3 sky_col = compute_sky_reflection(reflect_dir.y);
	float fresnel_sky = pow(fresnel_base, sky_reflection_fresnel_power);
	float sky_factor = fresnel_sky * sky_reflection_strength * mix(0.4, 1.0, day_mask);
	water_color = mix(water_color, sky_col, sky_factor);

	float raw_depth = texture(depth_texture, SCREEN_UV).r;
	float scene_depth = linear_depth(raw_depth, INV_PROJECTION_MATRIX, SCREEN_UV);
	float surface_depth = -(VIEW_MATRIX * vec4(v_world_pos, 1.0)).z;
	float water_depth = max(scene_depth - surface_depth, 0.0);

	float rim_mask = 0.0;
	if (caustic_rim_enabled && caustic_rim_intensity > 0.001) {
		float rim_norm = clamp(water_depth / max(caustic_rim_thickness, 0.001), 0.0, 1.0);
		float rim_curve = pow(1.0 - rim_norm, caustic_rim_sharpness);
		float rim_pulse = mix(
			1.0 - caustic_rim_pulse_amount,
			1.0,
			sin(t * caustic_rim_pulse_speed) * 0.5 + 0.5
		);
		rim_mask = rim_curve * caustic_rim_intensity * rim_pulse;
		water_color = mix(water_color, caustic_rim_color.rgb, clamp(rim_mask, 0.0, 1.0));
	}

	float irid_t = fract(fresnel * 1.5 + t * 0.02);
	vec3 irid;
	if (irid_t < 0.333) {
		irid = mix(irid_color_a.rgb, irid_color_b.rgb, irid_t * 3.0);
	} else if (irid_t < 0.666) {
		irid = mix(irid_color_b.rgb, irid_color_c.rgb, (irid_t - 0.333) * 3.0);
	} else {
		irid = mix(irid_color_c.rgb, irid_color_a.rgb, (irid_t - 0.666) * 3.0);
	}
	water_color = mix(water_color, irid, fresnel * irid_strength);

	float vein_factor = compute_veining(v_world_pos.xz, t);
	vec3 vein_emit = veining_color.rgb * vein_factor * veining_strength * day_mask;
	water_color += vein_emit * 0.6;

	vec2 ig_uv_a = v_uv * inner_glow_scale + vec2(t * inner_glow_speed * 0.3, t * inner_glow_speed);
	vec2 ig_uv_b = v_uv * inner_glow_scale * 1.4 + vec2(-t * inner_glow_speed * 0.4, t * inner_glow_speed * 1.2);
	float ig_a = pnoise2(ig_uv_a);
	float ig_b = pnoise2(ig_uv_b);
	float ig_raw = ig_a * ig_b;
	float ig_pulse = sin(t * inner_glow_pulse_speed + ig_a * 6.28) * 0.5 + 0.5;
	float ig_mask = smoothstep(inner_glow_threshold, inner_glow_threshold + 0.08, ig_raw);
	ig_mask = pow(ig_mask, inner_glow_sharpness * 0.25);
	ig_mask *= ig_pulse * center_mask;
	vec3 ig_color = mix(inner_glow_color.rgb, inner_glow_night_color.rgb, sky_night_strength);
	vec3 inner_glow_emit = ig_color * ig_mask * inner_glow_intensity;

	float dist_to_ocean = abs(v_world_pos.y - ocean_height);
	float ocean_proximity = 1.0 - clamp(dist_to_ocean / max(ocean_blend_range, 0.001), 0.0, 1.0);
	float above_ocean = step(ocean_height, v_world_pos.y);
	float ocean_zone = ocean_proximity * above_ocean;

	vec3 ocean_mix_color = blend_palette(
		dawn_deep.rgb, noon_deep.rgb, dusk_deep.rgb, night_deep.rgb
	);
	water_color = mix(water_color, ocean_mix_color, ocean_zone * ocean_blend_strength);

	float impact_ring = pow(ocean_proximity, 3.0) * above_ocean;
	vec3 impact_glow_emit = ocean_impact_glow_color.rgb * impact_ring * ocean_impact_glow_intensity;

	vec2 brush_uv = scaled_uv(v_uv, brush_uv_scale) + t * brush_scroll * flow_dir;
	float brush_raw = texture(brush_texture, brush_uv).r;
	float brush_centered = (brush_raw - 0.5) * brush_contrast + 0.5;
	brush_centered = clamp(brush_centered, 0.0, 1.0);
	float brush_mask = smoothstep(brush_threshold - brush_hard_edge, brush_threshold + brush_hard_edge, brush_centered);
	vec3 brush_tint = mix(brush_tint_dark.rgb, brush_tint_light.rgb, brush_mask);
	water_color = mix(water_color, water_color * brush_tint, brush_strength);

	float top_v = mix(v_uv.y, 1.0 - v_uv.y, max(flow_dir, 0.0));
	float top_mask = 1.0 - smoothstep(foam_top_threshold, foam_top_threshold + foam_top_softness, top_v);
	float foam_top = top_mask * foam_top_intensity * mix(0.6, 1.0, pattern);

	float edge_l = 1.0 - smoothstep(0.0, foam_edge_width, v_uv.x);
	float edge_r = 1.0 - smoothstep(0.0, foam_edge_width, 1.0 - v_uv.x);
	float foam_edge = (edge_l + edge_r) * foam_edge_intensity * mix(0.7, 1.0, pattern);

	float base_v = mix(1.0 - v_uv.y, v_uv.y, max(flow_dir, 0.0));
	float base_mask = smoothstep(foam_base_threshold, foam_base_threshold + foam_base_softness, base_v);
	float pattern_hard = hard_smooth(pattern, foam_hard_step, foam_hard_softness);
	float foam_pattern_factor = mix(mix(0.5, 1.0, pattern), pattern_hard, foam_hard_strength);
	float foam_base = base_mask * foam_base_intensity * foam_pattern_factor;

	float foam_ocean = ocean_zone * ocean_impact_foam_boost * foam_pattern_factor;

	float foam_mask = clamp(foam_top + foam_edge + foam_base + foam_ocean, 0.0, 1.0);

	vec2 mist_uv_a = v_uv * mist_noise_scale + vec2(t * mist_noise_speed * 0.4, t * mist_noise_speed * 0.7);
	vec2 mist_uv_b = v_uv * mist_noise_scale * 1.5 - vec2(t * mist_noise_speed * 0.3, -t * mist_noise_speed * 0.5);
	float mist_n_a = fbm3(mist_uv_a);
	float mist_n_b = fbm3(mist_uv_b);
	float mist_noise = mist_n_a * mist_n_b * 2.0;
	float mist_base_v = mix(1.0 - v_uv.y, v_uv.y, max(flow_dir, 0.0));
	float mist_base_mask = smoothstep(1.0 - mist_base_height - mist_base_softness, 1.0 - mist_base_height, mist_base_v);
	float mist_edge_mask = (1.0 - smoothstep(0.0, 0.15, v_uv.x)) + (1.0 - smoothstep(0.0, 0.15, 1.0 - v_uv.x));
	mist_edge_mask = clamp(mist_edge_mask * 0.5, 0.0, 1.0);
	float mist_mask = mist_base_mask * mist_base_strength + mist_edge_mask * mist_edge_strength;
	mist_mask *= clamp(mist_noise + 0.3, 0.0, 1.4);
	mist_mask = clamp(mist_mask, 0.0, 1.0);

	vec2 sparkle_uv = v_uv * sparkle_scale + vec2(t * sparkle_speed * 0.3, t * sparkle_speed * flow_dir);
	float sparkle_n1 = pnoise2(sparkle_uv);
	float sparkle_n2 = pnoise2(sparkle_uv * 1.7 - vec2(t * sparkle_speed * 0.5, 0.0));
	float sparkle_raw = sparkle_n1 * sparkle_n2;
	float sparkle_mask = smoothstep(sparkle_threshold, sparkle_threshold + 0.05, sparkle_raw);
	float sparkle_visibility = fresnel * 0.5 + flow_energy * 0.5;
	vec3 sparkle_emit = sparkle_color.rgb * sparkle_mask * sparkle_intensity * sparkle_visibility * day_mask;

	vec3 crest_emit = vec3(0.0);
	if (crest_highlights_enabled && crest_highlight_intensity > 0.001) {
		float crest_mask = smoothstep(
			crest_highlight_threshold,
			crest_highlight_threshold + crest_highlight_softness,
			flow_energy
		);
		float crest_view_factor = mix(1.0, fresnel_base, crest_highlight_fresnel_bias);
		crest_emit = crest_highlight_color.rgb
			* crest_mask
			* crest_view_factor
			* crest_highlight_intensity
			* day_mask;
	}

	float bio_intensity_curr = max(
		bio_intensity,
		sky_deep_night_weight * bio_max_intensity + sky_night_strength * bio_max_intensity * 0.3
	);
	vec3 bio_emission = vec3(0.0);
	if (bio_intensity_curr > 0.001) {
		float bio_mask = smoothstep(bio_threshold, bio_threshold + 0.1, pattern);
		float pulse = 0.7 + 0.3 * sin(t * 1.4 + v_uv.x * 8.0 + v_uv.y * 6.0);
		bio_emission = bio_color.rgb * bio_mask * pulse * bio_intensity_curr;
	}

	vec3 final_color = water_color;
	final_color = mix(final_color, foam_color.rgb, foam_mask);
	final_color = mix(final_color, mist_color.rgb, mist_mask);

	if (quantize_enabled) {
		vec3 qc = quantize_color(final_color, quantize_steps);
		final_color = mix(final_color, qc, quantize_mix);
	}

	ALBEDO = final_color;
	EMISSION = sparkle_emit
		+ crest_emit
		+ bio_emission
		+ caustic_rim_color.rgb * rim_mask * 0.35
		+ vein_emit * 0.3
		+ inner_glow_emit
		+ impact_glow_emit;
	ROUGHNESS = mix(roughness_uv, 0.85, foam_mask);
	METALLIC = metallic_uv;
	SPECULAR = specular_uv;

	float alpha_base = clamp(base_col.a + overlay_alpha * pattern, 0.0, 1.0);
	float alpha_volume = volume_mask * volume_darkness * 0.6;
	ALPHA = clamp(alpha_base + foam_mask * 0.4 + mist_mask * 0.5 + alpha_volume, 0.0, 1.0);
}
