// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Water/Shaders/waterfall_caustics.gdshader
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, unshaded;

group_uniforms sky;
uniform vec4 sky_phase_weights = vec4(0.0, 1.0, 0.0, 0.0);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
group_uniforms;

group_uniforms color;
uniform vec4 caustics_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 base_color : source_color = vec4(0.62, 0.88, 0.98, 1.0);
uniform float brightness : hint_range(0.5, 4.0) = 1.6;
uniform float sky_tint_strength : hint_range(0.0, 1.0) = 0.4;
group_uniforms;

group_uniforms palettes;
uniform vec4 base_dawn : source_color = vec4(0.85, 0.72, 0.78, 1.0);
uniform vec4 base_noon : source_color = vec4(0.62, 0.88, 0.98, 1.0);
uniform vec4 base_dusk : source_color = vec4(0.78, 0.55, 0.72, 1.0);
uniform vec4 base_night : source_color = vec4(0.18, 0.28, 0.55, 1.0);
group_uniforms;

group_uniforms impact;
uniform vec2 impact_uv = vec2(0.5, 0.5);
uniform float max_radius : hint_range(0.1, 1.5) = 0.85;
uniform float expansion_speed : hint_range(0.0, 5.0) = 0.55;
uniform float edge_falloff : hint_range(0.5, 8.0) = 2.5;
group_uniforms;

group_uniforms rings;
uniform float rings_density : hint_range(2.0, 40.0) = 14.0;
uniform float rings_sharpness : hint_range(0.5, 8.0) = 3.5;
uniform float rings_quantize : hint_range(0.0, 1.0) = 0.4;
group_uniforms;

group_uniforms voronoi;
uniform float voronoi_scale : hint_range(1.0, 40.0) = 9.0;
uniform float voronoi_smoothness : hint_range(0.0, 2.0) = 0.5;
uniform float voronoi_strength : hint_range(0.0, 2.0) = 0.85;
uniform float voronoi_rotation_speed : hint_range(0.0, 3.0) = 0.4;
group_uniforms;

group_uniforms secondary;
uniform sampler2D movement_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 secondary_tiling = vec2(4.0, 4.0);
uniform float secondary_strength : hint_range(0.0, 2.0) = 0.7;
uniform vec2 secondary_speed = vec2(0.2, 0.3);
group_uniforms;

group_uniforms depth_fade;
uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform float fade_distance : hint_range(0.0, 5.0) = 0.5;
group_uniforms;

varying vec2 v_uv;
varying vec3 v_view_pos;

vec2 hash22(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float voronoi_smooth_f1(vec2 p, float smoothness, float anim_time) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float smin_dist = 1.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 neighbor = vec2(float(x), float(y));
			vec2 cell_hash = hash22(i + neighbor);
			vec2 point_offset = 0.5 + 0.5 * sin(anim_time + TAU * cell_hash);
			vec2 diff = neighbor + point_offset - f;
			float d = length(diff);
			float h = max(smoothness - abs(smin_dist - d), 0.0) / max(smoothness, 0.0001);
			smin_dist = min(smin_dist, d) - h * h * smoothness * 0.25;
		}
	}
	return smin_dist;
}

vec2 rotate2d(vec2 p, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return vec2(p.x * c - p.y * s, p.x * s + p.y * c);
}

void vertex() {
	v_uv = UV;
	v_view_pos = (VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME;
	vec2 uv = v_uv;

	vec2 to_impact = uv - impact_uv;
	float dist = length(to_impact);

	float radial_mask = 1.0 - smoothstep(0.0, max_radius, dist);
	radial_mask = pow(radial_mask, edge_falloff);

	float ring_phase = dist * rings_density - t * expansion_speed * rings_density;
	float ring_wave = sin(ring_phase) * 0.5 + 0.5;
	ring_wave = pow(ring_wave, rings_sharpness);
	if (rings_quantize > 0.001) {
		float steps = mix(1.0, 6.0, rings_quantize);
		float quantized = floor(ring_wave * steps) / steps;
		ring_wave = mix(ring_wave, quantized, rings_quantize);
	}

	vec2 voronoi_uv = rotate2d(to_impact, t * voronoi_rotation_speed * 0.3) * voronoi_scale;
	float vor = voronoi_smooth_f1(voronoi_uv, voronoi_smoothness, t * voronoi_rotation_speed);
	float vor_inv = 1.0 - vor;
	float vor_caustic = smoothstep(0.55, 0.95, vor_inv);

	float combined = ring_wave + vor_caustic * voronoi_strength * ring_wave;

	vec2 sec_uv = uv * secondary_tiling;
	sec_uv.x += t * secondary_speed.x;
	sec_uv.y -= t * secondary_speed.y;
	float sec = texture(movement_texture, sec_uv).r;
	combined = max(combined, sec * secondary_strength * ring_wave);

	float caustic_mask = combined * radial_mask;
	caustic_mask = clamp(caustic_mask, 0.0, 1.0);

	vec4 w = sky_phase_weights;
	vec4 ws = w * w * (3.0 - 2.0 * w);
	float sum = ws.x + ws.y + ws.z + ws.w;
	ws = (sum > 0.001) ? ws / sum : w;
	vec3 base_phase = base_dawn.rgb * ws.x + base_noon.rgb * ws.y + base_dusk.rgb * ws.z + base_night.rgb * ws.w;

	vec3 base = mix(base_phase, base_color.rgb, 0.0);

	vec3 sky_ambient = mix(sky_horizon_color.rgb, sky_top_color.rgb, 0.55);
	float day_mask = 1.0 - sky_night_strength;
	float effective_tint = sky_tint_strength * (0.5 + day_mask * 0.5);
	base = mix(base, base * (sky_ambient * 1.3 + 0.3), effective_tint);

	vec3 caustic_tinted = mix(caustics_color.rgb, caustics_color.rgb * sky_ambient * 1.2, effective_tint * 0.5);

	vec3 col = mix(base, caustic_tinted, caustic_mask) * brightness;

	float scene_depth_raw = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, scene_depth_raw);
	vec4 scene_view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	float scene_view_z = -scene_view.z / scene_view.w;
	float frag_view_z = -v_view_pos.z;
	float depth_diff = scene_view_z - frag_view_z;
	float depth_alpha = clamp(depth_diff / max(fade_distance, 0.001), 0.0, 1.0);

	float alpha = mix(0.0, 1.0, radial_mask);
	alpha = max(alpha * 0.4, caustic_mask);
	alpha *= depth_alpha;

	ALBEDO = col;
	ALPHA = alpha;
}
