// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Weapons/UKKO04/Shaders/dj_toon_pojo.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

const vec3 BL_LUMA = vec3(0.2126, 0.7152, 0.0722);

uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);
uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);

group_uniforms Light_Rig;
uniform float irr_scale = 1.0;
uniform vec3 sh_a0 = vec3(0.29424, 0.35721, 0.51568);
uniform vec3 sh_a1x = vec3(-0.01552, -0.02004, -0.02992);
uniform vec3 sh_a1y = vec3(0.43453, 0.52802, 0.76311);
uniform vec3 sh_a1z = vec3(-0.04453, -0.05429, -0.07744);
uniform vec3 key_dir = vec3(-0.286, 0.648, -0.706);
uniform vec3 key_color = vec3(1.0, 0.8546, 0.7);
uniform float key_irr = 0.335;
uniform vec3 fill_dir = vec3(0.900, 0.410, -0.148);
uniform vec3 fill_color = vec3(0.0, 0.0972, 1.0);
uniform float fill_irr = 0.382;
uniform bool light_follows_model = true;
uniform vec3 toon_key_dir = vec3(-0.4, 0.75, 0.55);
uniform vec4 toon_key_color : source_color = vec4(1.0, 0.96, 0.92, 1.0);
uniform bool use_scene_key = false;
uniform float scene_key_irr = 0.45;
uniform bool use_sky_sun = false;
uniform bool sun_dir_points_to_light = false;
uniform float sky_sun_irr = 1.0;
group_uniforms;

float bl_lum(vec3 c) {
	return dot(c, BL_LUMA);
}

float bl_sat(float x) {
	return clamp(x, 0.0, 1.0);
}

vec3 bl_rgb_to_hsv(vec3 c) {
	vec4 k = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, k.wz), vec4(c.gb, k.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1.0e-10)), d / (q.x + 1.0e-10), q.x);
}

vec3 bl_hsv_to_rgb(vec3 c) {
	vec3 p = abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
	return c.z * mix(vec3(1.0), clamp(p - 1.0, 0.0, 1.0), c.y);
}

vec3 bl_color(vec3 a, vec3 b, float f) {
	f = bl_sat(f);
	vec3 hb = bl_rgb_to_hsv(b);
	if (hb.y <= 0.00001) {
		return a;
	}
	vec3 ha = bl_rgb_to_hsv(a);
	ha.x = hb.x;
	ha.y = hb.y;
	return mix(a, bl_hsv_to_rgb(ha), f);
}

float bl_fresnel_dielectric_cos(float cosi, float eta) {
	float c = abs(cosi);
	float g = eta * eta - 1.0 + c * c;
	if (g > 0.0) {
		g = sqrt(g);
		float a = (g - c) / (g + c);
		float b = (c * (g + c) - 1.0) / (c * (g - c) + 1.0);
		return 0.5 * a * a * (1.0 + b * b);
	}
	return 1.0;
}

float bl_layer_fresnel(vec3 n, vec3 v, float blend, bool front) {
	float eta = max(1.0 - blend, 0.00001);
	return bl_fresnel_dielectric_cos(dot(v, n), front ? 1.0 / eta : eta);
}

vec3 toon_to_world(vec3 v_view, mat4 inv_view) {
	return normalize((inv_view * vec4(v_view, 0.0)).xyz);
}

vec3 toon_to_model(vec3 v_world, mat4 model) {
	return normalize(transpose(mat3(model)) * v_world);
}

vec3 toon_light_normal(vec3 n_world, mat4 model) {
	return light_follows_model ? toon_to_model(n_world, model) : n_world;
}

vec3 toon_irr(vec3 n, mat4 model) {
	vec3 kd = normalize(key_dir);
	vec3 kc = key_color * key_irr;
	if (use_sky_sun) {
		vec3 d = normalize(sky_sun_dir);
		if (!sun_dir_points_to_light) {
			d = -d;
		}
		kd = light_follows_model ? toon_to_model(d, model) : d;
		kc = sky_sun_color.rgb * sky_sun_irr;
	}
	if (use_scene_key) {
		vec3 d = normalize(toon_key_dir);
		kd = light_follows_model ? toon_to_model(d, model) : d;
		kc = toon_key_color.rgb * scene_key_irr;
	}
	vec3 e = max(sh_a0 + sh_a1x * n.x + sh_a1y * n.y + sh_a1z * n.z, vec3(0.0));
	e += kc * max(dot(n, kd), 0.0);
	e += fill_color * fill_irr * max(dot(n, normalize(fill_dir)), 0.0);
	return e * irr_scale;
}

vec3 toon_pojo(vec3 base, float levels, float hl_threshold, vec3 hl_color, vec3 shadow, vec3 tint, float tint_k,
		float ao, bool use_ao, float ao_opacity, float ao_threshold, float glossy_k, float hl_cut,
		vec3 n, vec3 r, vec3 nv, vec3 vv, bool front, mat4 model) {
	float d = 0.8 * bl_lum(toon_irr(n, model));
	float inc = 1.0 / (1.04 * levels);
	float q = floor((1.0 - d) / inc) * inc;
	float aot = (use_ao && ao < ao_threshold) ? ao_opacity : 0.0;
	float sh = bl_sat(q + aot);
	vec3 t = bl_color(base, tint, tint_k);
	vec3 c = t * (1.0 - sh + sh * shadow);
	float fr = bl_layer_fresnel(nv, vv, hl_threshold, front);
	float gl = bl_lum(toon_irr(r, model)) * glossy_k;
	return c + (fr * gl > hl_cut ? hl_color : vec3(0.0));
}

group_uniforms Base;
uniform bool use_base_tex = true;
uniform sampler2D base_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec3 base_color = vec3(1.0);

group_uniforms Toon;
uniform float levels = 62.0;
uniform float highlight_threshold = 0.51;
uniform vec3 highlight_color = vec3(0.0556, 0.03, 0.1853);
uniform vec3 shadow_color = vec3(0.3525, 0.106, 0.2308);
uniform vec3 tint_color = vec3(0.6651, 0.3755, 0.6893);
uniform float tint_intensity = 0.11;
uniform float glossy_k = 1.0;
uniform float highlight_cut = 0.18;

group_uniforms AO;

uniform bool use_ao = true;
uniform sampler2D ao_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float ao_opacity = 0.6467;
uniform float ao_threshold = 0.75;
group_uniforms;

void fragment() {
	vec3 nw = toon_to_world(NORMAL, INV_VIEW_MATRIX);
	vec3 vw = toon_to_world(VIEW, INV_VIEW_MATRIX);
	vec3 n = toon_light_normal(nw, MODEL_MATRIX);
	vec3 v = toon_light_normal(vw, MODEL_MATRIX);
	vec3 base = use_base_tex ? texture(base_tex, UV).rgb : base_color;
	float ao = texture(ao_tex, UV).r;
	ALBEDO = toon_pojo(base, levels, highlight_threshold, highlight_color, shadow_color, tint_color, tint_intensity,
			ao, use_ao, ao_opacity, ao_threshold, glossy_k, highlight_cut,
			n, reflect(-v, n), NORMAL, VIEW, FRONT_FACING, MODEL_MATRIX);
}
