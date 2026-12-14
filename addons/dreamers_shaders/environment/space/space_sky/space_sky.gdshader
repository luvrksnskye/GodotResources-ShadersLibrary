// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Space/Shaders/space_sky.gdshader
shader_type sky;

uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_mid_color : source_color = vec4(0.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);
uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);
uniform vec3 sky_moon_dir = vec3(-0.4, -0.7, 0.6);
uniform float sky_meteor_intensity : hint_range(0.0, 1.0) = 0.0;

#include "res://addons/dreamers_shaders/core/includes/space_light.gdshaderinc"

group_uniforms Void;
uniform float grade_top = 4.55;
uniform float grade_span = 31.68;
uniform float px_per_rad = 1832.64;
uniform vec3 sun_glow_tint = vec3(0.0356, 0.0802, 0.4342);
uniform float sun_glow = 0.28;
uniform float sun_falloff = 1.43;
uniform float cloth_amount = 0.42;
uniform vec3 cloth_tint = vec3(0.0123, 0.0497, 0.3005);
uniform float cloth_glow = 0.35;

group_uniforms Galaxy;
uniform vec3 galaxy_normal = vec3(0.17514, -0.97644, -0.12608);
uniform vec3 galaxy_axis = vec3(-0.87213, -0.09444, -0.48008);
uniform float galaxy_amount = 1.0;
uniform vec3 galaxy_tint = vec3(0.1022, 0.1714, 0.6445);
uniform vec3 galaxy_core_tint = vec3(0.1946, 0.1329, 0.5647);
uniform float dust_amount = 0.55;

group_uniforms Stars;
uniform float star_amount = 1.0;
uniform vec3 star_tint = vec3(0.7379, 0.807, 1.0);
uniform vec3 star_lilac_tint = vec3(0.7913, 0.5776, 0.8714);
uniform vec3 star_bright_tint = vec3(0.807, 0.855, 1.0);
uniform vec3 glint_tint = vec3(0.855, 0.8879, 1.0);
uniform float glint_amount = 0.7;
uniform vec3 speck_pink = vec3(0.8714, 0.4793, 0.7454);
uniform vec3 speck_blue = vec3(0.5029, 0.6445, 1.0);
uniform float speck_amount = 1.0;

group_uniforms Meteors;
uniform float meteor_amount = 1.0;
uniform vec3 meteor_tint = vec3(0.6795, 0.6584, 1.0);

group_uniforms Orbit;
uniform mat3 orbit_turn = mat3(1.0);
uniform mat3 ground_turn = mat3(1.0);

group_uniforms Planet;
uniform vec3 planet_center = vec3(-12892.0, -67636.5, -16273.8);
uniform float planet_radius = 60000.0;
uniform float pattern_scale = 14.1;
uniform float light_curvature = 1.7;
uniform float terminator_drop = 0.21;
uniform vec3 ocean_dark = vec3(0.0056, 0.016, 0.0908);
uniform vec3 ocean_lit = vec3(0.016, 0.0513, 0.2705);
uniform vec3 land_dark = vec3(0.016, 0.0296, 0.1441);
uniform vec3 land_lit = vec3(0.0612, 0.0976, 0.2747);
uniform vec3 cloud_shade = vec3(0.2122, 0.2918, 0.5776);
uniform vec3 cloud_lit = vec3(0.937, 1.002, 1.15);
uniform vec3 night_tint = vec3(0.0018, 0.004, 0.016);
uniform vec3 night_cloud = vec3(0.004, 0.0103, 0.0545);
uniform vec3 city_tint = vec3(1.16, 1.185, 1.8);
uniform vec3 city_glow = vec3(0.0824, 0.0715, 0.3);
uniform vec3 twilight_tint = vec3(0.036, 0.0256, 0.1444);
uniform vec3 atm_lit = vec3(0.5952, 0.847, 1.5);
uniform vec3 atm_dark = vec3(0.028, 0.0298, 0.235);
uniform vec3 haze_tint = vec3(0.2747, 0.4452, 1.0);
uniform float land_amount = 0.75;
uniform float cloud_cover = 0.5;
uniform float cloud_speed = 0.0004;
uniform float city_amount = 1.0;
uniform float atmosphere = 0.95;
uniform float haze_height = 541.0;
uniform float haze_wide = 2914.0;

group_uniforms Moon;
uniform float moon_size = 0.026;
uniform vec3 moon_lit = vec3(0.4621, 0.5395, 0.7084);
uniform vec3 moon_dark = vec3(0.0103, 0.0152, 0.0545);
uniform float moon_amount = 1.0;

vec3 hash33(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.xxy + p.yxx) * p.zyx);
}

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = mix(hash13(i), hash13(i + vec3(1.0, 0.0, 0.0)), u.x);
	float b = mix(hash13(i + vec3(0.0, 1.0, 0.0)), hash13(i + vec3(1.0, 1.0, 0.0)), u.x);
	float c = mix(hash13(i + vec3(0.0, 0.0, 1.0)), hash13(i + vec3(1.0, 0.0, 1.0)), u.x);
	float d = mix(hash13(i + vec3(0.0, 1.0, 1.0)), hash13(i + vec3(1.0, 1.0, 1.0)), u.x);
	return mix(mix(a, b, u.y), mix(c, d, u.y), u.z);
}

float fbm(vec3 p, int octaves) {
	float a = 0.5;
	float s = 0.0;
	float norm = 0.0;
	for (int i = 0; i < octaves; i++) {
		s += a * vnoise(p);
		norm += a;
		p = p * 2.03 + vec3(1.7, 9.2, 3.1);
		a *= 0.5;
	}
	return s / norm;
}

vec3 cell_star(vec3 dir, float cells, vec3 salt, out vec3 h, out float dpx, out vec2 xy) {
	vec3 id = floor(dir * cells);
	h = hash33(id + salt);
	vec3 sd = normalize((id + 0.3 + 0.4 * hash33(id + salt + 19.7)) / cells);
	vec3 v = (dir - sd) * px_per_rad;
	vec3 t = normalize(cross(sd, vec3(0.0, 1.0, 0.0001)));
	vec3 b = cross(sd, t);
	xy = vec2(dot(v, t), dot(v, b));
	dpx = length(xy);
	return sd;
}

vec3 painted_stars(vec3 dir, float dens) {
	vec3 h;
	float d;
	vec2 xy;
	vec3 acc = vec3(0.0);
	cell_star(dir, 320.0, vec3(0.0), h, d, xy);
	if (h.x < 0.42 * dens) {
		float m = min(0.03 + 0.05 * (pow(max(1.0 - h.y, 0.001), -1.0 / 2.2) - 1.0), 3.0);
		acc += (h.z < 0.12 ? star_lilac_tint : star_tint) * m * 0.28 * exp(-d * d / 1.125);
	}
	cell_star(dir, 150.0, vec3(5.0), h, d, xy);
	if (h.x < 0.0265) {
		acc += star_bright_tint * (0.6 + 1.4 * h.y) * 0.116 * exp(-d * d / 2.88);
	}
	cell_star(dir, 200.0, vec3(9.0), h, d, xy);
	if (h.x < 0.058) {
		acc += (h.y < 0.5 ? speck_pink : speck_blue) * 0.031 * exp(-d * d / 1.62) * speck_amount;
	}
	cell_star(dir, 26.0, vec3(13.0), h, d, xy);
	if (h.x < 0.022) {
		float s = 0.35 + 0.55 * h.y;
		float ln = 6.0 + 14.0 * s;
		float ax = abs(xy.x);
		float ay = abs(xy.y);
		float arm = exp(-ay / 0.9) * exp(-ax / (ln * 0.35)) + exp(-ax / 0.9) * exp(-ay / (ln * 0.35));
		float core = exp(-(ax * ax + ay * ay) / 5.12) * 2.5;
		float halo = exp(-(ax * ax + ay * ay) / 72.0) * 0.25;
		acc += glint_tint * (arm * 0.9 + core + halo) * s * glint_amount;
	}
	return acc;
}

vec3 meteor_layer(vec3 dir) {
	vec3 acc = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		float period = 6.0 + float(i) * 2.7;
		float tt = TIME / period + float(i) * 0.37;
		float slot = floor(tt);
		float k = fract(tt) / 0.14;
		vec3 h = hash33(vec3(slot, float(i) * 3.7, 11.0));
		if (k > 1.0 || h.x > sky_meteor_intensity * meteor_amount) {
			continue;
		}
		vec3 start = normalize(vec3(h.y * 2.0 - 1.0, 0.15 + h.z * 0.65, hash13(vec3(slot, 5.0, float(i))) * 2.0 - 1.0));
		vec3 axis = normalize(cross(start, normalize(vec3(h.z - 0.5, -0.6, h.x - 0.5))));
		vec3 side = cross(axis, start);
		float dist = abs(dot(dir, axis));
		float ang = atan(dot(dir, side), dot(dir, start));
		float head = k * 0.32;
		float along = smoothstep(head - 0.09, head, ang) * step(ang, head);
		float width = 0.0006 + fwidth(dist);
		float fade = smoothstep(0.0, 0.12, k) * smoothstep(1.0, 0.65, k);
		acc += meteor_tint * smoothstep(width, 0.0, dist) * along * fade * (1.0 + 3.0 * smoothstep(head - 0.012, head, ang));
	}
	return acc * 2.5;
}

vec3 rotate_y(vec3 v, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(c * v.x + s * v.z, v.y, -s * v.x + c * v.z);
}

vec3 planet_color(vec3 n, vec3 n0, vec3 dir, vec3 sdir) {
	vec3 ldir = normalize(sdir - n0 * terminator_drop);
	float lam = dot(normalize(n0 + (n - n0) * light_curvature), ldir);
	float day = smoothstep(-0.04, 0.22, lam);
	vec3 g = ground_turn * n;
	vec3 p = g * pattern_scale;
	vec3 pc = rotate_y(g, TIME * cloud_speed) * pattern_scale;
	vec3 qc = pc + (fbm(pc * 0.6 + 2.0, 4) - 0.5) * 2.2;
	float fine = fbm(qc * 4.0, 4);
	float clouds = smoothstep(0.97 - cloud_cover, 1.07 - cloud_cover, fbm(qc * 1.1, 6) * 0.85 + fine * 0.25);
	float shade = smoothstep(0.97 - cloud_cover, 1.07 - cloud_cover, fbm(qc * 1.1 + vec3(-0.05, 0.06, 0.0), 6) * 0.85 + fine * 0.25);
	float land = smoothstep(0.5, 0.56, fbm(p * 0.35 + 3.0, 5));
	float lk = smoothstep(0.0, 0.6, lam);
	vec3 surf = mix(mix(ocean_dark, ocean_lit, lk), mix(land_dark, land_lit, lk), land * land_amount);
	surf *= 1.0 - shade * (1.0 - clouds) * 0.5;
	vec3 ccol = mix(cloud_shade, cloud_lit, smoothstep(0.0, 0.45, lam));
	vec3 lit = mix(surf, ccol, clouds);
	vec3 night = mix(night_tint, night_cloud, clouds * 0.55);
	float city = smoothstep(0.7, 0.8, fbm(p * 6.0, 4)) * land * (1.0 - clouds * 0.9) * (1.0 - day) * city_amount;
	night += city_tint * city * step(0.8, hash13(floor(p * 130.0))) + city_glow * city;
	float tw = exp(-pow((lam - 0.03) / 0.07, 2.0));
	vec3 col = mix(night, lit, day) + twilight_tint * tw * (1.0 - clouds * 0.3);
	float fres = pow(1.0 - clamp(dot(n, -dir), 0.0, 1.0), 7.0);
	float side = smoothstep(-0.15, 0.3, lam);
	return mix(col, mix(atm_dark, atm_lit, side), clamp(fres * atmosphere, 0.0, 0.9));
}

vec3 moon_color(vec3 dir, vec3 sdir, vec3 sun, inout float cover) {
	vec3 md = normalize(sky_moon_dir);
	float cosang = dot(dir, md);
	float ang = acos(clamp(cosang, -1.0, 1.0));
	cover = smoothstep(moon_size, moon_size * 0.985, ang) * moon_amount;
	if (cover <= 0.0) {
		return vec3(0.0);
	}
	float x = clamp(ang / moon_size, 0.0, 1.0);
	vec3 t = normalize(dir - md * cosang + vec3(0.00001));
	vec3 n = normalize(-md * sqrt(1.0 - x * x) + t * x);
	float lam = dot(n, sdir);
	float craters = smoothstep(0.45, 0.7, fbm(n * 9.0, 4)) * 0.35 + (fbm(n * 26.0, 3) - 0.5) * 0.25;
	vec3 lit = moon_lit * mix(vec3(1.0), sun, 0.4) * (1.0 - craters * 0.6);
	return mix(moon_dark, lit, smoothstep(-0.05, 0.25, lam));
}

void sky() {
	vec3 dir = EYEDIR;
	vec3 sdir = normalize(sky_sun_dir);
	vec3 top = space_linear(sky_top_color.rgb);
	vec3 mid = space_linear(sky_mid_color.rgb);
	vec3 low = space_linear(sky_horizon_color.rgb);
	vec3 sun = space_linear(sky_sun_color.rgb);
	vec3 oc = POSITION - planet_center;
	float reach = asin(clamp(planet_radius / length(oc), 0.0, 1.0));
	float sun_up = smoothstep(reach - 0.02, reach + 0.06, acos(clamp(dot(sdir, -normalize(oc)), -1.0, 1.0)));
	vec3 fixed_dir = orbit_turn * dir;
	float g = clamp(0.9 * (grade_top - degrees(asin(clamp(dir.y, -1.0, 1.0)))) / grade_span, 0.0, 1.0);
	vec3 col = mix(top, mid, smoothstep(0.0, 0.7, g));
	col = mix(col, low, smoothstep(0.5, 1.0, g) * 0.7);
	float sang = acos(clamp(dot(dir, sdir), -1.0, 1.0));
	col += sun_glow_tint * exp(-sang * sun_falloff) * sun_glow * sun_up;
	float cloth = (fbm(fixed_dir * 3.52 + vec3(0.0, 0.0, 3.1), 5) - 0.5) * 1.15 + (fbm(fixed_dir * 8.73 + vec3(40.0, 0.0, 7.7), 4) - 0.5) * 0.45;
	col *= 1.0 + cloth * cloth_amount;
	col += cloth_tint * cloth_glow * smoothstep(0.05, 0.35, cloth);
	vec3 gn = normalize(galaxy_normal);
	vec3 b1 = normalize(galaxy_axis);
	vec3 b2 = cross(gn, b1);
	float across = asin(clamp(dot(fixed_dir, gn), -1.0, 1.0)) * px_per_rad;
	float along = atan(dot(fixed_dir, b2), dot(fixed_dir, b1)) * px_per_rad;
	float acr = across + (fbm(vec3(along / 380.0, across / 380.0, 1.7), 4) - 0.5) * 260.0;
	float band = exp(-pow(acr / 220.0, 2.0));
	float core = exp(-pow(acr / 100.0, 2.0));
	float glowmod = fbm(vec3(along / 300.0, acr / 160.0, 9.3), 5);
	float lanes = smoothstep(0.52, 0.68, fbm(vec3(along / 260.0, acr / 70.0, 2.2), 5)) * exp(-pow((acr + 20.0) / 120.0, 2.0));
	col += galaxy_tint * (band * (0.45 + 0.9 * glowmod) + core * 0.35 * glowmod) * 0.17 * galaxy_amount;
	col += galaxy_core_tint * core * smoothstep(0.45, 0.75, glowmod) * 0.14 * galaxy_amount;
	col *= 1.0 - lanes * dust_amount;
	float sd = max(dot(dir, sdir), 0.0);
	col += sun * (smoothstep(0.99985, 0.99995, sd) * 30.0 + pow(sd, 400.0) * 2.0) * sun_up;
	if (!AT_CUBEMAP_PASS) {
		col += painted_stars(fixed_dir, 0.25 + 0.75 * band * (0.4 + glowmod)) * star_amount;
		col += meteor_layer(dir);
	}
	float mcover = 0.0;
	vec3 mcol = moon_color(dir, sdir, sun, mcover);
	col = mix(col, mcol, mcover);
	float b = dot(oc, dir);
	float h = length(oc) - planet_radius;
	float disc = b * b - h * (2.0 * planet_radius + h);
	float disc_px = fwidth(disc);
	if (b < 0.0 && disc <= disc_px * 1.5) {
		vec3 cp = normalize(oc - dir * b);
		float above = max(sqrt(max(dot(oc, oc) - b * b, 0.0)) - planet_radius, 0.0);
		float limb = smoothstep(-0.08, 0.42, dot(cp, sdir) + 0.02);
		col += haze_tint * (exp(-above / haze_height) * 1.1 + exp(-above / haze_wide) * 0.3) * (0.04 + 0.96 * limb);
	}
	if (disc > 0.0 && b < 0.0) {
		float t = -b - sqrt(disc);
		vec3 n = normalize(oc + dir * t);
		float edge = clamp(disc / max(disc_px * 1.5, 0.0001), 0.0, 1.0);
		col = mix(col, planet_color(n, normalize(oc), dir, sdir), edge);
	}
	COLOR = col;
}
