// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Sky/Shaders/cloudsborders.gdshader
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, shadows_disabled, unshaded, fog_disabled;

uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);
uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);
uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;

group_uniforms Shape;
uniform float noise_scale : hint_range(0.002, 1.0) = 0.035;
uniform float inflation_amount : hint_range(0.0, 60.0) = 8.0;
uniform float puffiness : hint_range(0.0, 3.0) = 1.0;
uniform vec3 wind_direction = vec3(1.0, 0.0, 0.35);
uniform float wind_speed : hint_range(0.0, 3.0) = 0.05;
uniform float shape_evolution_speed : hint_range(0.0, 1.0) = 0.02;

group_uniforms Wave;
uniform float wave_amplitude : hint_range(0.0, 20.0) = 1.6;
uniform float wave_scale : hint_range(0.001, 0.5) = 0.03;
uniform float wave_speed : hint_range(0.0, 3.0) = 0.4;
uniform vec2 wave_direction = vec2(1.0, 0.6);
uniform float breathing_amount : hint_range(0.0, 10.0) = 0.5;
uniform float breathing_speed : hint_range(0.0, 2.0) = 0.25;

group_uniforms Silhouette;
uniform float coverage : hint_range(0.0, 1.0) = 0.55;
uniform float edge_softness : hint_range(0.005, 0.6) = 0.14;
uniform float softness : hint_range(0.0, 1.0) = 0.35;
uniform float density_contrast : hint_range(0.5, 8.0) = 1.8;
uniform float detail_strength : hint_range(0.0, 2.0) = 0.6;

group_uniforms ToonColor;
uniform vec4 light_color : source_color = vec4(1.0, 0.985, 0.945, 1.0);
uniform vec4 mid_color : source_color = vec4(0.86, 0.9, 0.985, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.62, 0.66, 0.86, 1.0);
uniform float shadow_threshold : hint_range(0.0, 1.0) = 0.42;
uniform float light_threshold : hint_range(0.0, 1.0) = 0.72;
uniform float band_smoothness : hint_range(0.001, 0.35) = 0.06;
uniform float sky_tint_amount : hint_range(0.0, 1.0) = 0.55;

group_uniforms Lighting;
uniform float light_wrap : hint_range(0.0, 1.0) = 0.45;
uniform float vertical_gradient : hint_range(0.0, 1.0) = 0.45;
uniform float silver_lining_power : hint_range(1.0, 48.0) = 10.0;
uniform float silver_lining_strength : hint_range(0.0, 6.0) = 1.8;
uniform float rim_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float rim_power : hint_range(0.5, 8.0) = 2.6;
uniform float rim_strength : hint_range(0.0, 2.0) = 0.55;

group_uniforms Night;
uniform vec4 moon_tint : source_color = vec4(0.46, 0.56, 0.86, 1.0);
uniform float night_darkening : hint_range(0.0, 1.0) = 0.55;

group_uniforms Fade;
uniform float fade_near : hint_range(0.0, 200.0) = 8.0;
uniform float fade_near_range : hint_range(0.1, 400.0) = 30.0;
uniform float fade_far_start : hint_range(0.0, 20000.0) = 900.0;
uniform float fade_far_end : hint_range(0.0, 20000.0) = 2600.0;

group_uniforms Blend;
uniform float global_alpha : hint_range(0.0, 1.0) = 1.0;
uniform float proximity_fade_distance : hint_range(0.0, 40.0) = 4.0;

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash13(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash13(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash13(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash13(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash13(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash13(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash13(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash13(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);
	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);
	return mix(nxy0, nxy1, f.z);
}

float fbm(vec3 p, int octaves) {
	float value = 0.0;
	float amplitude = 0.5;
	float frequency = 1.0;
	float total = 0.0;
	for (int i = 0; i < octaves; i++) {
		value += value_noise(p * frequency) * amplitude;
		total += amplitude;
		amplitude *= 0.5;
		frequency *= 2.0;
	}
	return value / total;
}

vec3 warped_domain(vec3 world_pos, float t) {
	vec3 flow = normalize(wind_direction + vec3(0.0, 0.0001, 0.0)) * wind_speed * t;
	vec3 evo = vec3(0.0, t * shape_evolution_speed, 0.0);
	vec3 p = world_pos * noise_scale + flow + evo;
	vec3 w = vec3(
		value_noise(p * 0.5),
		value_noise(p * 0.5 + vec3(19.1, 7.3, 3.2)),
		value_noise(p * 0.5 + vec3(4.7, 11.9, 23.4))
	);
	return p + (w - 0.5) * puffiness;
}

float wavy_offset(vec3 world_pos, float t) {
	vec2 wdir = normalize(wave_direction + vec2(0.0001, 0.0));
	float phase = dot(world_pos.xz, wdir) * wave_scale;
	float wave = sin(phase + t * wave_speed) + 0.5 * sin(phase * 1.9 - t * wave_speed * 0.7);
	float wmod = 0.6 + 0.4 * value_noise(world_pos * wave_scale * 0.5 + vec3(0.0, t * 0.05, 0.0));
	float breath = sin(t * breathing_speed) * breathing_amount;
	return wave * wmod * wave_amplitude + breath;
}

void vertex() {
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 dom = warped_domain(world_pos, TIME);
	float shape = fbm(dom, 3);
	float disp = (shape - 0.5) * 2.0 * inflation_amount;
	float wavy = wavy_offset(world_pos, TIME);
	VERTEX += NORMAL * (disp + wavy);
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 world_pos = v_world_pos;
	vec3 dom = warped_domain(world_pos, TIME);

	float blur_radius = softness * 0.6;
	float c = fbm(dom, 4);
	float na = fbm(dom + vec3(blur_radius, blur_radius * 0.5, blur_radius), 3);
	float nb = fbm(dom + vec3(-blur_radius, blur_radius * 0.5, blur_radius), 3);
	float nd = fbm(dom + vec3(blur_radius, -blur_radius * 0.5, -blur_radius), 3);
	float ne = fbm(dom + vec3(-blur_radius, -blur_radius * 0.5, -blur_radius), 3);
	float density = (c * 2.0 + na + nb + nd + ne) / 6.0;

	vec3 n = normalize(v_world_normal);
	vec3 dpdx = dFdx(world_pos);
	vec3 dpdy = dFdy(world_pos);
	float ddx = dFdx(density);
	float ddy = dFdy(density);
	vec3 r1 = cross(dpdy, n);
	vec3 r2 = cross(n, dpdx);
	float det = dot(dpdx, r1);
	vec3 surf_grad = sign(det) * (ddx * r1 + ddy * r2) / (abs(det) + 0.00000001);
	float detail_fade = 1.0 - softness * 0.6;
	vec3 shading_n = normalize(n - surf_grad * detail_strength * detail_fade);

	vec3 L = normalize(sky_sun_dir);
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 view_ray = normalize(world_pos - cam);
	float cam_dist = length(world_pos - cam);

	float ndl = dot(shading_n, L);
	float sun_t = clamp((ndl + light_wrap) / (1.0 + light_wrap), 0.0, 1.0);
	float up_t = clamp(shading_n.y * 0.5 + 0.5, 0.0, 1.0);
	float lum = mix(sun_t, up_t, vertical_gradient);

	float s = band_smoothness + softness * 0.22;
	vec3 ramp = mix(shadow_color.rgb, mid_color.rgb, smoothstep(shadow_threshold - s, shadow_threshold + s, lum));
	ramp = mix(ramp, light_color.rgb, smoothstep(light_threshold - s, light_threshold + s, lum));

	vec3 sun_col = sky_sun_color.rgb;
	vec3 sky_amb = mix(sky_horizon_color.rgb, sky_top_color.rgb, up_t);
	vec3 tint = mix(sky_amb, sun_col, lum);
	vec3 col = ramp * mix(vec3(1.0), tint, sky_tint_amount);

	float forward = pow(clamp(dot(view_ray, L), 0.0, 1.0), silver_lining_power);
	float thin = 1.0 - smoothstep(0.25, 0.65, density);
	col += sun_col * forward * silver_lining_strength * thin;

	float rim_raw = pow(1.0 - clamp(dot(shading_n, -view_ray), 0.0, 1.0), rim_power);
	float rim = smoothstep(rim_threshold - s, rim_threshold + s, rim_raw);
	col += light_color.rgb * rim * rim_strength;

	float night = clamp(sky_night_strength, 0.0, 1.0);
	vec3 night_col = col * moon_tint.rgb;
	col = mix(col, night_col * (1.0 - night_darkening), night);

	float eff_edge = edge_softness + softness * 0.3;
	float threshold = 1.0 - coverage;
	float shaped = smoothstep(threshold - eff_edge, threshold + eff_edge, density);
	shaped = pow(shaped, mix(1.0, density_contrast, 0.5 - softness * 0.4));

	float near_fade = smoothstep(fade_near, fade_near + fade_near_range, cam_dist);
	float far_fade = 1.0;
	if (fade_far_end > fade_far_start) {
		far_fade = 1.0 - smoothstep(fade_far_start, fade_far_end, cam_dist);
	}

	float prox = 1.0;
	if (proximity_fade_distance > 0.0) {
		float depth_raw = texture(depth_texture, SCREEN_UV).r;
		vec4 depth_view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
		depth_view.xyz /= depth_view.w;
		prox = clamp(1.0 - smoothstep(depth_view.z + proximity_fade_distance, depth_view.z, VERTEX.z), 0.0, 1.0);
	}

	float alpha = shaped * global_alpha * prox * near_fade * far_fade;

	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
