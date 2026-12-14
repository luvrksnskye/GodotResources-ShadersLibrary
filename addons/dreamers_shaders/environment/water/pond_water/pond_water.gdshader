// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Water/Shaders/pond_water.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, diffuse_toon, specular_toon;

const int MAX_RIPPLES = 16;

uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_mid_color : source_color = vec4(0.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);
uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);
uniform vec3 sky_moon_dir = vec3(-0.4, -0.7, 0.6);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 sky_phase_weights = vec4(0.0, 1.0, 0.0, 0.0);
group_uniforms Interaction;
uniform sampler2D ripple_map : hint_default_black, filter_linear, repeat_disable;
uniform vec4 ripple_rect = vec4(0.0);
uniform sampler2D interaction_map : hint_default_black, filter_linear, repeat_disable;
uniform vec4 interaction_rect = vec4(0.0);
group_uniforms;
#include "res://addons/dreamers_shaders/environment/water/pond_water/anime_water.gdshaderinc"

group_uniforms color;
uniform vec3 absorption_color : source_color = vec3(0.12, 0.36, 0.52);
uniform vec3 shallow_color : source_color = vec3(0.62, 0.86, 0.88);
uniform vec3 deep_color : source_color = vec3(0.06, 0.20, 0.36);
uniform float depth_distance : hint_range(0.0, 50.0) = 6.0;
uniform float beers_law : hint_range(0.0, 20.0) = 3.0;
uniform float sky_reactivity : hint_range(0.0, 1.0) = 0.55;
uniform float night_darken : hint_range(0.0, 1.0) = 0.55;
uniform vec3 hotspring_tint : source_color = vec3(0.92, 0.70, 0.62);
uniform float warmth : hint_range(0.0, 1.0) = 0.0;
uniform float ethereal_glow : hint_range(0.0, 0.5) = 0.07;
uniform float shore_alpha : hint_range(0.0, 1.0) = 0.18;
uniform float body_alpha : hint_range(0.0, 1.0) = 0.85;

group_uniforms fresnel;
uniform float fresnel_radius : hint_range(0.0, 8.0) = 3.5;
uniform vec3 fresnel_color : source_color = vec3(0.70, 0.90, 1.0);
uniform float fresnel_tint : hint_range(0.0, 1.0) = 0.4;
uniform float reflection_strength : hint_range(0.0, 1.0) = 0.5;

group_uniforms pbr;
uniform float roughness : hint_range(0.0, 1.0) = 0.08;
uniform float specular : hint_range(0.0, 1.0) = 0.5;
uniform float specular_sharpness : hint_range(8.0, 512.0) = 200.0;
uniform float specular_strength : hint_range(0.0, 4.0) = 1.1;

group_uniforms normal_map;
uniform sampler2D normal_map : filter_linear_mipmap, repeat_enable, hint_default_black;
uniform vec2 normal_map_scale = vec2(0.25);
uniform float scale_offset : hint_range(0.1, 2.0) = 0.5;
uniform float scroll_speed : hint_range(0.0, 1.0) = 0.06;
uniform vec2 scroll_offset = vec2(0.1, -0.3);
uniform vec2 flow_dir = vec2(1.0, 0.6);
uniform float normal_map_strength : hint_range(0.0, 6.0) = 2.0;
uniform float refraction_strength : hint_range(0.0, 0.2) = 0.03;

group_uniforms edge;
uniform vec3 edge_color : source_color = vec3(1.0);
uniform float edge_thickness : hint_range(0.0, 2.0) = 0.4;
uniform float edge_speed : hint_range(0.0, 1.0) = 0.3;
uniform vec2 edge_noise_scale = vec2(0.4);
uniform sampler2D edge_noise : repeat_enable, hint_default_black;
uniform sampler2D edge_ramp : repeat_disable, hint_default_white;
uniform float edge_strength : hint_range(0.0, 2.0) = 1.0;

group_uniforms ripples;
uniform int ripple_count = 0;
uniform vec4 ripple_a[MAX_RIPPLES];
uniform vec4 ripple_b[MAX_RIPPLES];
uniform vec3 foam_color : source_color = vec3(1.0);
uniform float wave_frequency : hint_range(0.5, 12.0) = 4.0;
uniform float ring_band : hint_range(0.1, 3.0) = 0.7;
uniform float ring_softness : hint_range(0.0, 0.6) = 0.18;
uniform float distortion_strength : hint_range(0.0, 2.0) = 0.5;
uniform float breakup_strength : hint_range(0.0, 1.5) = 0.8;
uniform float foam_threshold : hint_range(0.0, 1.0) = 0.55;

group_uniforms player_waves;
uniform float sim_wave_height : hint_range(0.0, 2.0) = 0.0;
uniform float sim_normal_strength : hint_range(0.0, 20.0) = 0.0;
uniform float sim_foam : hint_range(0.0, 2.0) = 0.0;
uniform float sim_wake_foam : hint_range(0.0, 2.0) = 0.0;
uniform float moon_glint : hint_range(0.0, 2.0) = 0.0;
uniform float anime_splash : hint_range(0.0, 1.0) = 0.0;
uniform float night_glow_touch : hint_range(0.0, 4.0) = 0.0;

group_uniforms surface_noise;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable, hint_default_black;
uniform float noise_scale : hint_range(0.05, 4.0) = 0.6;
uniform float noise_speed : hint_range(0.0, 0.5) = 0.08;

group_uniforms displacement;
uniform float displacement_strength : hint_range(0.0, 0.4) = 0.05;
uniform float displacement_scale : hint_range(0.05, 2.0) = 0.35;
uniform float displacement_speed : hint_range(0.0, 0.5) = 0.1;

group_uniforms caustics;
uniform sampler2D caustics_tex : filter_linear_mipmap, repeat_enable, hint_default_black;
uniform vec3 caustics_color : source_color = vec3(0.80, 0.95, 1.0);
uniform float caustic_size : hint_range(0.05, 4.0) = 0.5;
uniform float caustic_range : hint_range(1.0, 256.0) = 60.0;
uniform float caustic_speed : hint_range(0.0, 0.5) = 0.05;
uniform float caustic_strength : hint_range(0.0, 1.0) = 0.14;
uniform float caustic_softness : hint_range(1.0, 6.0) = 2.5;
uniform float surface_caustic_strength : hint_range(0.0, 1.0) = 0.22;
uniform float surface_caustic_scale : hint_range(0.05, 4.0) = 0.7;
uniform float surface_caustic_speed : hint_range(0.0, 0.5) = 0.07;
uniform float surface_caustic_fresnel : hint_range(0.0, 1.0) = 0.5;

group_uniforms iridescence;
uniform vec3 irid_a : source_color = vec3(0.95, 0.78, 0.95);
uniform vec3 irid_b : source_color = vec3(0.75, 0.85, 1.0);
uniform vec3 irid_c : source_color = vec3(0.95, 0.95, 0.82);
uniform float irid_strength : hint_range(0.0, 1.0) = 0.28;
uniform float irid_speed : hint_range(0.0, 0.5) = 0.02;

group_uniforms ssr;
uniform bool ssr_enabled = false;
uniform float ssr_mix_strength : hint_range(0.0, 1.0) = 0.65;
uniform float ssr_travel : hint_range(0.0, 200.0) = 60.0;
uniform float ssr_resolution_near : hint_range(0.1, 10.0) = 1.0;
uniform float ssr_resolution_far : hint_range(2.0, 20.0) = 5.0;
uniform float ssr_tolerance : hint_range(0.0, 2.0) = 1.0;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap, repeat_disable;

varying vec3 world_pos;

vec3 sample_sky(vec3 rdir) {
	vec3 hor = sky_horizon_color.rgb;
	vec3 mid = sky_mid_color.rgb;
	vec3 top = sky_top_color.rgb;
	if (length(top) < 0.01) { top = vec3(0.32, 0.58, 0.88); }
	if (length(hor) < 0.01) { hor = vec3(0.82, 0.90, 0.97); }
	if (length(mid) < 0.01) { mid = mix(hor, top, 0.5); }
	float t = clamp(rdir.y * 0.5 + 0.5, 0.0, 1.0);
	return (t < 0.5) ? mix(hor, mid, t * 2.0) : mix(mid, top, (t - 0.5) * 2.0);
}

vec3 iridescence(float t01) {
	float it = fract(t01);
	if (it < 0.3333) { return mix(irid_a, irid_b, it * 3.0); }
	if (it < 0.6666) { return mix(irid_b, irid_c, (it - 0.3333) * 3.0); }
	return mix(irid_c, irid_a, (it - 0.6666) * 3.0);
}

float ripple_foam(vec2 p, float nval, float nsigned) {
	float foam = 0.0;
	for (int i = 0; i < MAX_RIPPLES; i++) {
		if (i >= ripple_count) { break; }
		vec4 a = ripple_a[i];
		float strength = a.w;
		if (strength <= 0.0001) { continue; }
		vec4 b = ripple_b[i];
		vec2 c = a.xy;
		float age = a.z;
		float speed = b.x;
		float kind = b.z;
		float lr = max(b.w, 0.01);
		float d = distance(p, c);
		float thr = foam_threshold + nval * breakup_strength;
		if (kind < 0.5) {
			float front = age * speed;
			float dd = d - front;
			float rings = sin((dd + nsigned * distortion_strength) * wave_frequency);
			float line = smoothstep(thr, thr + ring_softness, rings);
			float band = exp(-(dd * dd) / (2.0 * ring_band * ring_band));
			float life = 1.0 - clamp(age / lr, 0.0, 1.0);
			foam += line * band * life * strength;
		} else {
			float wob = d + nsigned * distortion_strength;
			float rings = sin(wob * wave_frequency - age * speed);
			float line = smoothstep(thr, thr + ring_softness, rings);
			float reach = 1.0 - smoothstep(lr * 0.4, lr, d);
			foam += line * reach * strength;
		}
	}
	return clamp(foam, 0.0, 1.0);
}

vec3 surface_normal(vec2 base) {
	vec2 dir = normalize(flow_dir);
	float t = TIME * scroll_speed;
	vec2 uv1 = base * normal_map_scale + t * dir;
	vec2 uv2 = base * normal_map_scale * scale_offset + t * 0.8 * (dir + scroll_offset);
	float e = 0.01;
	float hc = mix(texture(normal_map, uv1).r, texture(normal_map, uv2).r, 0.5);
	float hx = mix(texture(normal_map, uv1 + vec2(e, 0.0)).r, texture(normal_map, uv2 + vec2(e, 0.0)).r, 0.5);
	float hz = mix(texture(normal_map, uv1 + vec2(0.0, e)).r, texture(normal_map, uv2 + vec2(0.0, e)).r, 0.5);
	vec2 g = vec2(hc - hx, hc - hz) / e * normal_map_strength;
	return normalize(vec3(g.x, 1.0, g.y));
}

float sim_height(vec2 p) {
	vec2 uv = (p - ripple_rect.xy) / ripple_rect.z;
	if (ripple_rect.w < 0.5 || uv.x <= 0.0 || uv.y <= 0.0 || uv.x >= 1.0 || uv.y >= 1.0) {
		return 0.0;
	}
	vec2 edge = smoothstep(vec2(0.0), vec2(0.06), uv) * smoothstep(vec2(1.0), vec2(0.94), uv);
	return textureLod(ripple_map, uv, 0.0).r * edge.x * edge.y;
}

float sim_wake(vec2 p) {
	vec2 uv = (p - interaction_rect.xy) / interaction_rect.z;
	if (interaction_rect.w < 0.5 || uv.x <= 0.0 || uv.y <= 0.0 || uv.x >= 1.0 || uv.y >= 1.0) {
		return 0.0;
	}
	return texture(interaction_map, uv).a;
}

vec2 view_to_uv(vec3 vpos, mat4 proj) {
	vec4 clip = proj * vec4(vpos, 1.0);
	vec2 ndc = clip.xy / clip.w;
	return ndc * 0.5 + 0.5;
}

vec3 uv_to_view(vec2 uv, float depth, mat4 inv_proj) {
	vec4 ndc = vec4(uv * 2.0 - 1.0, depth, 1.0);
	vec4 vpos = inv_proj * ndc;
	return vpos.xyz / vpos.w;
}

bool in_bounds(vec2 uv) {
	vec2 a = abs(floor(uv));
	return a.x + a.y < 0.1;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 duv = world_pos.xz * displacement_scale + TIME * displacement_speed;
	float dA = textureLod(noise_tex, duv, 0.0).r;
	float dB = textureLod(noise_tex, world_pos.xz * displacement_scale * 0.6 - TIME * displacement_speed * 0.7, 0.0).r;
	float disp = (mix(dA, dB, 0.5) - 0.5) * 2.0 * displacement_strength;
	if (sim_wave_height > 0.0) {
		disp += sim_height(world_pos.xz) * sim_wave_height;
	}
	VERTEX.y += disp;
	world_pos.y += disp;
}

void fragment() {
	vec2 wuv = world_pos.xz;
	float day = 1.0 - sky_night_strength;
	float nval = texture(noise_tex, wuv * noise_scale + TIME * noise_speed).r;
	float nsigned = nval - 0.5;

	vec3 world_n = surface_normal(wuv);
	float sim_slope = 0.0;
	if (sim_normal_strength > 0.0) {
		float e = 0.3;
		vec2 g = vec2(sim_height(wuv + vec2(e, 0.0)) - sim_height(wuv - vec2(e, 0.0)), sim_height(wuv + vec2(0.0, e)) - sim_height(wuv - vec2(0.0, e))) / (2.0 * e);
		sim_slope = length(g);
		world_n = normalize(world_n + vec3(-g.x, 0.0, -g.y) * sim_normal_strength);
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	float depth_raw = texture(depth_tex, SCREEN_UV).r;
	vec4 upos = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
	float scene_depth = -(upos.z / upos.w);
	float surface_depth = -VERTEX.z;
	float thickness = max(scene_depth - surface_depth, 0.0);

	float depth_blend = clamp(thickness / depth_distance, 0.0, 1.0);
	depth_blend = 1.0 - exp(-depth_blend * beers_law);

	vec3 sky_amb = sample_sky(vec3(0.0, 1.0, 0.0));
	vec3 deep = mix(deep_color, deep_color * sky_amb * 1.4, sky_reactivity);
	deep = mix(deep, deep * night_darken, sky_night_strength);
	vec3 shallow = mix(shallow_color, shallow_color * sky_amb * 1.6, sky_reactivity);
	shallow = mix(shallow, shallow * hotspring_tint * 1.4, warmth);

	vec2 refr_uv = SCREEN_UV + world_n.xz * refraction_strength * depth_blend;
	vec3 refr = texture(screen_tex, refr_uv).rgb;
	vec3 body = clamp(refr - absorption_color * depth_blend, vec3(0.0), vec3(1.0));
	body = mix(body, shallow, (1.0 - depth_blend) * 0.25);
	body = mix(body, deep, depth_blend * depth_blend);

	vec3 view_dir = normalize(world_pos - CAMERA_POSITION_WORLD);
	float fresnel = pow(1.0 - clamp(dot(world_n, -view_dir), 0.0, 1.0), fresnel_radius);

	vec3 fres_col = mix(fresnel_color, sky_horizon_color.rgb, sky_reactivity);
	vec3 refl = sample_sky(reflect(view_dir, world_n));

	if (ssr_enabled) {
		vec3 view_n = NORMAL;
		vec3 ray = reflect(-VIEW, view_n);
		vec3 vpos = VERTEX;
		vec3 hit_color = vec3(0.0);
		float hit_alpha = 0.0;
		for (float i = 1.0; i < ssr_travel; i += 1.0) {
			float stepd = mix(ssr_resolution_near, ssr_resolution_far, i / ssr_travel);
			vpos += ray * stepd;
			vec2 suv = view_to_uv(vpos, PROJECTION_MATRIX);
			if (!in_bounds(suv)) { break; }
			float sd = uv_to_view(suv, texture(depth_tex, suv).r, INV_PROJECTION_MATRIX).z - vpos.z;
			if (sd > -0.0001 && sd <= ssr_tolerance * stepd) {
				hit_color = textureLod(screen_tex, suv, 0.5).rgb;
				vec2 ruv = pow(1.0 - abs(suv * 2.0 - 1.0), vec2(0.5));
				hit_alpha = clamp(min(ruv.x, ruv.y), 0.0, 1.0);
				break;
			}
			i += stepd;
		}
		refl = mix(refl, hit_color, hit_alpha * (1.0 - roughness) * ssr_mix_strength);
	}

	vec3 color = mix(body, refl, fresnel * reflection_strength);
	color = mix(color, fres_col, fresnel * fresnel_tint);

	vec3 irid = iridescence(fresnel * 1.5 + TIME * irid_speed);
	color = mix(color, irid, fresnel * irid_strength);

	float dist_cam = length(world_pos - CAMERA_POSITION_WORLD);
	float range_mod = clamp(1.0 - dist_cam / caustic_range, 0.0, 1.0);

	vec2 cuv = wuv * caustic_size;
	float c1 = texture(caustics_tex, cuv + TIME * caustic_speed).r;
	float c2 = texture(caustics_tex, cuv * 1.3 - TIME * caustic_speed * 0.8).r;
	float caustic = pow(min(c1, c2), caustic_softness);
	vec3 caustic_emit = caustics_color * caustic * caustic_strength * (1.0 - depth_blend) * range_mod * day;

	vec2 scuv = wuv * surface_caustic_scale;
	float s1 = texture(caustics_tex, scuv + TIME * surface_caustic_speed + nsigned * 0.12).r;
	float s2 = texture(caustics_tex, scuv * 1.4 - TIME * surface_caustic_speed * 0.7 + world_n.xz * 0.15).r;
	float surf_caustic = pow(min(s1, s2), caustic_softness);
	float surf_mask = mix(1.0, 1.0 + fresnel, surface_caustic_fresnel) * range_mod * day;
	vec3 surface_caustic_emit = caustics_color * surf_caustic * surface_caustic_strength * surf_mask;

	vec3 light_dir = normalize(mix(sky_moon_dir, sky_sun_dir, day) + vec3(0.0001));
	vec3 light_col = mix(vec3(0.55, 0.68, 1.0), sky_sun_color.rgb, day);
	vec3 half_v = normalize(light_dir - view_dir);
	float spec = pow(max(dot(world_n, half_v), 0.0), specular_sharpness);

	float rel = clamp(1.0 - thickness / max(edge_thickness, 0.001), 0.0, 1.0);
	vec2 euv = wuv * edge_noise_scale + TIME * edge_speed * vec2(1.0, 0.7);
	float en = texture(edge_noise, euv).r;
	float ramp_x = clamp(en * (1.0 - rel), 0.0, 1.0);
	float edge_mask = texture(edge_ramp, vec2(ramp_x, 0.5)).r * rel * edge_strength;

	float foam = ripple_foam(wuv, nval, nsigned);
	vec3 anime_glow = vec3(0.0);
	if (sim_foam > 0.0 || sim_wake_foam > 0.0) {
		float crest = smoothstep(0.35, 1.2, sim_slope + nsigned * 0.3) * sim_foam;
		float wake = smoothstep(0.05, 0.6, sim_wake(wuv) + nsigned * 0.25) * sim_wake_foam;
		foam = clamp(foam + crest + wake * 0.6, 0.0, 1.0);
	}
	color = mix(color, edge_color, clamp(edge_mask, 0.0, 1.0));
	color = mix(color, foam_color, foam);
	if (anime_splash > 0.0 && splash_count > 0) {
		float burst = aw_splashes(wuv) * anime_splash;
		vec4 ht = aw_hour_tint(sky_phase_weights, sky_sun_color.rgb, wuv);
		color = mix(color, ht.rgb, burst);
		foam = max(foam, burst);
		anime_glow = ht.rgb * burst * ht.a;
	}
	if (night_glow_touch > 0.0) {
		float nw = smoothstep(0.4, 1.0, sky_phase_weights.w);
		float touch = clamp(sim_wake(wuv) * 1.5 + sim_slope * 0.6, 0.0, 1.0);
		vec4 ht2 = aw_hour_tint(sky_phase_weights, sky_sun_color.rgb, wuv);
		anime_glow += ht2.rgb * touch * nw * night_glow_touch;
	}

	float foam_all = clamp(foam + edge_mask, 0.0, 1.0);

	ALBEDO = color;
	EMISSION = caustic_emit + surface_caustic_emit
		+ light_col * spec * specular_strength * day
		+ light_col * spec * specular_strength * moon_glint * sky_night_strength
		+ color * ethereal_glow
		+ foam_color * foam * 0.12
		+ anime_glow;
	METALLIC = 0.0;
	ROUGHNESS = mix(roughness, 0.35, warmth);
	SPECULAR = specular;
	ALPHA = max(mix(shore_alpha, body_alpha, depth_blend), foam_all);
}
