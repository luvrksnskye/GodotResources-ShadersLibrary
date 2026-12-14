// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), VFX/Combat/Shaders/vfx_uber.gdshaderinc
#ifndef UBER_VFX_INC
#define UBER_VFX_INC
group_uniforms shape;
uniform int billboard : hint_range(0, 2) = 0;
uniform bool swap_uv = false;
uniform bool polar = false;
uniform ivec2 flipbook = ivec2(1, 1);

group_uniforms base;
uniform sampler2D base_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform int base_channel : hint_range(0, 3) = 0;
uniform vec2 base_tiling = vec2(1.0);
uniform vec2 base_offset = vec2(0.0);
uniform vec2 base_scroll = vec2(0.0);
uniform vec2 base_scroll_over_life = vec2(0.0);
uniform float black_point : hint_range(0.0, 0.9) = 0.0;
uniform float contrast : hint_range(0.1, 8.0) = 1.0;

group_uniforms color;
uniform bool use_base_color = false;
uniform sampler2D ramp_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform float ramp_shift : hint_range(-1.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float emission : hint_range(0.0, 16.0) = 2.0;

group_uniforms alpha;
uniform float alpha : hint_range(0.0, 4.0) = 1.0;
uniform float alpha_contrast : hint_range(0.1, 8.0) = 1.0;
uniform sampler2D mask_tex : hint_default_white, filter_linear, repeat_disable;
uniform float edge_fade : hint_range(-1.0, 0.5) = -1.0;
uniform vec2 vertical_fade = vec2(0.0);
uniform float soft_distance : hint_range(0.0, 4.0) = 0.3;
uniform float fresnel_power : hint_range(0.0, 8.0) = 0.0;
uniform bool fresnel_invert = false;

group_uniforms dissolve;
uniform sampler2D dissolve_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform int dissolve_channel : hint_range(0, 3) = 1;
uniform vec2 dissolve_tiling = vec2(1.0);
uniform vec2 dissolve_scroll = vec2(0.0);
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
uniform float dissolve_over_life : hint_range(0.0, 1.0) = 0.0;
uniform float dissolve_life_start : hint_range(0.0, 1.0) = 0.3;
uniform float dissolve_hardness : hint_range(1.0, 64.0) = 8.0;
uniform float edge_width : hint_range(0.0, 0.5) = 0.06;
uniform vec4 edge_color : source_color = vec4(1.0, 0.7, 0.9, 1.0);

group_uniforms distortion;
uniform sampler2D distort_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec2 distort_tiling = vec2(1.0);
uniform vec2 distort_scroll = vec2(0.0);
uniform float distort : hint_range(-0.5, 0.5) = 0.0;

group_uniforms reveal;
uniform int reveal_axis : hint_range(0, 2) = 0;
uniform bool reveal_flip = false;
uniform float reveal_end : hint_range(0.01, 1.0) = 0.4;
uniform float erase_start : hint_range(0.0, 1.0) = 0.35;
uniform float reveal_softness : hint_range(0.0, 0.5) = 0.12;
group_uniforms;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

instance uniform float progress : hint_range(-1.0, 1.0) = -1.0;

varying float v_life;
varying vec2 v_quad_uv;
varying vec3 v_view_pos;

void vertex() {
	v_life = progress >= 0.0 ? progress : INSTANCE_CUSTOM.y;
	v_quad_uv = UV;
	if (flipbook.x * flipbook.y > 1) {
		vec2 grid = vec2(max(flipbook, ivec2(1)));
		float frames = grid.x * grid.y;
		float frame = min(floor(v_life * frames), frames - 1.0);
		UV = (UV + vec2(mod(frame, grid.x), floor(frame / grid.x))) / grid;
	}
	vec3 scale = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	if (billboard == 1) {
		float a = INSTANCE_CUSTOM.x;
		vec3 x = INV_VIEW_MATRIX[0].xyz * cos(a) - INV_VIEW_MATRIX[1].xyz * sin(a);
		vec3 y = INV_VIEW_MATRIX[0].xyz * sin(a) + INV_VIEW_MATRIX[1].xyz * cos(a);
		mat4 m = mat4(vec4(x * scale.x, 0.0), vec4(y * scale.y, 0.0), vec4(INV_VIEW_MATRIX[2].xyz * scale.z, 0.0), MODEL_MATRIX[3]);
		MODELVIEW_MATRIX = VIEW_MATRIX * m;
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	} else if (billboard == 2) {
		vec3 y = normalize(MODEL_MATRIX[1].xyz);
		vec3 x = normalize(cross(y, CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz));
		vec3 z = cross(x, y);
		mat4 m = mat4(vec4(x * scale.x, 0.0), vec4(y * scale.y, 0.0), vec4(z * scale.z, 0.0), MODEL_MATRIX[3]);
		MODELVIEW_MATRIX = VIEW_MATRIX * m;
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	}
	v_view_pos = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float uber_channel(vec4 c, int channel) {
	return dot(c, vec4(equal(ivec4(clamp(channel, 0, 3)), ivec4(0, 1, 2, 3))));
}

float uber_life01(float start) {
	return clamp((v_life - start) / max(1.0 - start, 0.001), 0.0, 1.0);
}

void vfx_shade(vec2 uv_in, vec4 vcolor, vec3 normal, vec3 view, vec2 screen_uv, mat4 inv_proj, out vec3 color, out float out_alpha) {
	vec2 uv = swap_uv ? uv_in.yx : uv_in;
	vec2 mask_uv = uv;
	if (polar) {
		vec2 c = uv - 0.5;
		uv = vec2(atan(c.y, c.x) / TAU + 0.5, length(c) * 2.0);
	}
	vec2 offset = vec2(0.0);
	if (abs(distort) > 0.0) {
		offset = (texture(distort_tex, uv * distort_tiling + TIME * distort_scroll).xy * 2.0 - 1.0) * distort;
	}
	vec4 bc = texture(base_tex, uv * base_tiling + base_offset + TIME * base_scroll + base_scroll_over_life * v_life + offset);
	float v = uber_channel(bc, base_channel);
	if (base_channel != 3) {
		v *= bc.a;
	}
	v = pow(clamp((v - black_point) / max(1.0 - black_point, 0.001), 0.0, 1.0), contrast);

	float dis = clamp(dissolve + dissolve_over_life * uber_life01(dissolve_life_start), 0.0, 1.0);
	float cut = 1.0;
	float edge = 0.0;
	if (dis > 0.0) {
		float n = uber_channel(texture(dissolve_tex, uv * dissolve_tiling + TIME * dissolve_scroll + offset), dissolve_channel);
		float d = n - dis * (1.0 + edge_width);
		cut = clamp(d * dissolve_hardness, 0.0, 1.0);
		edge = clamp((d + edge_width) * dissolve_hardness, 0.0, 1.0) - cut;
	}

	vec3 ramp = use_base_color ? bc.rgb : texture(ramp_tex, vec2(clamp(v + ramp_shift, 0.0, 1.0), 0.5)).rgb;
	color = (ramp * tint.rgb * vcolor.rgb + edge_color.rgb * edge) * emission;

	float a = pow(v, alpha_contrast) * alpha * tint.a * vcolor.a * texture(mask_tex, mask_uv).r * max(cut, edge);
	float ef = edge_fade >= 0.0 ? edge_fade : (billboard > 0 ? 0.06 : 0.0);
	if (ef > 0.0) {
		vec2 q = min(v_quad_uv, 1.0 - v_quad_uv);
		a *= smoothstep(0.0, ef, q.x) * smoothstep(0.0, ef, q.y);
	}
	if (vertical_fade.x > 0.0) {
		a *= smoothstep(0.0, vertical_fade.x, v_quad_uv.y);
	}
	if (vertical_fade.y > 0.0) {
		a *= smoothstep(0.0, vertical_fade.y, 1.0 - v_quad_uv.y);
	}
	if (reveal_axis > 0) {
		float axis = reveal_axis == 1 ? mask_uv.x : mask_uv.y;
		axis = reveal_flip ? 1.0 - axis : axis;
		float head = clamp(v_life / reveal_end, 0.0, 1.0) * (1.0 + reveal_softness);
		float tail = uber_life01(erase_start) * (1.0 + reveal_softness);
		a *= smoothstep(head, head - reveal_softness, axis) * smoothstep(tail - reveal_softness, tail, axis);
	}
	if (soft_distance > 0.0) {
		vec4 scene = inv_proj * vec4(screen_uv * 2.0 - 1.0, texture(depth_tex, screen_uv).r, 1.0);
		a *= clamp((v_view_pos.z - scene.z / scene.w) / soft_distance, 0.0, 1.0);
	}
	if (fresnel_power > 0.0) {
		float f = pow(1.0 - clamp(abs(dot(normal, view)), 0.0, 1.0), fresnel_power);
		a *= fresnel_invert ? 1.0 - f : f;
	}
	out_alpha = clamp(a, 0.0, 1.0);
}
#endif
