// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Space/Shaders/space_rock.gdshader
shader_type spatial;
render_mode ambient_light_disabled;

uniform vec4 sky_mid_color : source_color = vec4(0.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform float detail : hint_range(0.0, 1.0) = 1.0;
uniform float body_dark = 0.45;
uniform float body_light = 1.0;
uniform float lift : hint_range(0.0, 1.0) = 0.3;
uniform float wrap = 0.35;
uniform float band_lo = 0.0;
uniform float band_hi = 1.0;
uniform float sun_gain = 1.6;
uniform float rim_gain = 1.2;
uniform float rim_power = 3.0;
uniform vec3 hemi_axis = vec3(0.0, -1.0, 0.0);
uniform float sky_ambient = 0.35;
uniform float planet_ambient = 0.6;
uniform float accent_gain = 1.0;
uniform float gain = 1.0;
uniform float fade_start = 2500.0;
uniform float fade_end = 9000.0;
uniform bool tumble = false;
uniform float tumble_speed = 0.05;
uniform float drift = 0.0;
uniform float variety : hint_range(0.0, 1.0) = 0.0;
uniform vec3 tone_mid = vec3(0.4475, 0.4275, 0.6425);
uniform vec3 tone_low = vec3(0.56, 0.555, 0.75);
uniform vec3 tone_sun = vec3(0.7, 0.66, 0.815);
uniform vec3 hero_mid = vec3(0.0941, 0.1608, 0.3725);
uniform vec3 hero_low = vec3(0.1412, 0.2235, 0.498);
uniform vec3 hero_sun = vec3(0.9098, 0.9333, 1.0);

varying float v_shade;

const float R_MIN = 0.05;
const float R_MAX = 256.0;

vec3 rotate_axis(vec3 v, vec3 k, float a) {
	float c = cos(a);
	float s = sin(a);
	return v * c + cross(k, v) * s + k * dot(k, v) * (1.0 - c);
}

vec3 follow(vec3 tone, vec3 now, vec3 hero) {
	return tone * now / max(hero, vec3(0.001));
}

void vertex() {
	v_shade = 1.0;
	if (tumble) {
		float r = R_MIN * pow(R_MAX / R_MIN, COLOR.a);
		vec3 off = (COLOR.rgb * 2.0 - 1.0) * r;
		vec3 c = VERTEX - off;
		vec3 k = normalize(vec3(sin(c.x * 0.013 + c.z * 0.007), sin(c.y * 0.011 + 1.7), cos(c.z * 0.017 + c.x * 0.005)) + vec3(0.0001));
		float pace = 0.7 + 0.3 * sin(c.x * 0.021 + c.y * 0.017 + c.z * 0.019);
		float a = TIME * tumble_speed * pace / (0.5 + sqrt(r) * 0.25);
		vec3 sway = vec3(sin(c.y * 0.009 + 0.4), sin(c.z * 0.008 + 2.1), sin(c.x * 0.007 + 4.3));
		VERTEX = c + rotate_axis(off, k, a) + sway * drift * sin(TIME * 0.05 + pace * 6.28);
		NORMAL = rotate_axis(NORMAL, k, a);
		v_shade = 1.0 + variety * (sin(c.x * 0.047 + c.z * 0.031) * 0.6 + sin(c.y * 0.053 + c.x * 0.023) * 0.4);
	}
}

void fragment() {
	float val = dot(texture(albedo_tex, UV).rgb, vec3(0.299, 0.587, 0.114));
	float t = mix(0.55, val, detail);
	vec3 top = follow(tone_mid, sky_mid_color.rgb, hero_mid);
	vec3 low = follow(tone_low, sky_horizon_color.rgb, hero_low);
	vec3 lit_tone = mix(low, vec3(1.0), lift) * body_light;
	vec3 body = mix(top * body_dark, lit_tone, t) * v_shade;
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float h = dot(wn, normalize(hemi_axis)) * 0.5 + 0.5;
	vec3 hemi = mix(top * sky_ambient, low * planet_ambient, h);
	float fade = smoothstep(fade_start, fade_end, length(VERTEX));
	ALBEDO = body * (1.0 - fade) * gain;
	EMISSION = mix(body * hemi, top * 0.6, fade) * gain;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float k = SPECULAR_AMOUNT >= 0.75 ? 1.0 : accent_gain;
		float ndl = dot(NORMAL, LIGHT);
		float w = smoothstep(band_lo, band_hi, (ndl + wrap) / (1.0 + wrap));
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power) * smoothstep(-0.1, 0.6, ndl);
		DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * w * sun_gain * k / PI;
		SPECULAR_LIGHT += LIGHT_COLOR * follow(tone_sun, sky_sun_color.rgb, hero_sun) * ATTENUATION * rim * rim_gain * k * gain / PI;
	} else {
		DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * max(dot(NORMAL, LIGHT), 0.0) / PI;
	}
}
