// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), Creatures/FishSchool/Shaders/fish_school_particles.gdshader
shader_type particles;
render_mode disable_force, disable_velocity;

group_uniforms Path;
uniform sampler2D path_positions : hint_default_black, filter_linear, repeat_disable;
uniform sampler2D path_tangents : hint_default_black, filter_linear, repeat_disable;
uniform float path_length = 1.0;
uniform int loop_mode : hint_range(0, 1) = 0;

group_uniforms Motion;
uniform float flow_speed = 0.03;
uniform float speed_variation : hint_range(0.0, 1.0) = 0.35;
uniform float path_coverage : hint_range(0.05, 1.0) = 1.0;

group_uniforms SchoolVolume;
uniform float school_radius = 3.0;
uniform float school_radius_vertical = 1.5;
uniform float volume_shimmer = 0.35;
uniform float volume_shimmer_speed = 0.6;

group_uniforms Swim;
uniform float swim_sway_amplitude = 0.18;
uniform float swim_sway_frequency = 3.0;
uniform float swim_yaw_amplitude = 0.35;
uniform float bank_strength = 0.6;

group_uniforms Appearance;
uniform vec3 model_forward = vec3(0.0, 1.0, 0.0);
uniform vec3 model_up = vec3(0.0, 0.0, 1.0);
uniform float fish_scale = 45.0;
uniform float fish_scale_variation : hint_range(0.0, 1.0) = 0.3;
uniform vec4 tint_a : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 tint_b : source_color = vec4(0.82, 0.9, 1.0, 1.0);

group_uniforms Dust;
uniform float dust_interval = 0.18;
uniform float dust_spawn_chance : hint_range(0.0, 1.0) = 0.5;
uniform float dust_inherit_velocity = 0.4;
uniform vec4 dust_color : source_color = vec4(0.82, 0.9, 1.0, 1.0);

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

vec3 sample_path_pos(float t) {
	return texture(path_positions, vec2(t, 0.5)).xyz;
}

vec3 sample_path_tan(float t) {
	return normalize(texture(path_tangents, vec2(t, 0.5)).xyz);
}

float wrap_t(float t) {
	if (loop_mode == 1) {
		return abs(fract(t * 0.5) * 2.0 - 1.0);
	}
	return fract(t);
}

float ping_dir(float t) {
	return fract(t * 0.5) < 0.5 ? 1.0 : -1.0;
}

void start() {
	float fi = float(INDEX);
	CUSTOM = vec4(0.0);
	COLOR = mix(tint_a, tint_b, hash11(fi * 4.19 + 0.3));
}

void process() {
	float fi = float(INDEX);

	float h_phase = hash11(fi * 1.17 + 3.1);
	float h_speed = hash11(fi * 2.31 + 7.7);
	float h_ang = hash11(fi * 0.71 + 11.3);
	float h_rad = hash11(fi * 3.53 + 1.9);
	float h_vert = hash11(fi * 1.93 + 5.5) * 2.0 - 1.0;
	float h_scale = hash11(fi * 4.19 + 0.3);
	float h_swim = hash11(fi * 0.29 + 8.8);

	float spd = 1.0 + (h_speed - 0.5) * 2.0 * speed_variation;
	float raw_t = h_phase * path_coverage + TIME * flow_speed * spd;
	float t = wrap_t(raw_t);

	vec3 pos = sample_path_pos(t);
	vec3 tan = sample_path_tan(t);

	float dirsign = 1.0;
	if (loop_mode == 1) {
		dirsign = ping_dir(raw_t);
	}
	tan *= dirsign;

	vec3 world_up = vec3(0.0, 1.0, 0.0);
	vec3 side = cross(world_up, tan);
	if (length(side) < 0.001) {
		side = vec3(1.0, 0.0, 0.0);
	}
	side = normalize(side);
	vec3 vup = normalize(cross(tan, side));

	float ang = h_ang * TAU;
	float rad = sqrt(h_rad);
	float shim = sin(TIME * volume_shimmer_speed + h_swim * TAU) * volume_shimmer;
	float radial = rad + shim * 0.15;
	vec3 disk = (side * cos(ang) + vup * sin(ang)) * (radial * school_radius);
	vec3 vert = vup * (h_vert * school_radius_vertical);

	float swimph = TIME * swim_sway_frequency + h_swim * TAU;
	vec3 sway = side * sin(swimph) * swim_sway_amplitude;

	pos += disk + vert + sway;

	vec3 f2 = normalize(tan + side * (sin(swimph) * swim_yaw_amplitude));
	vec3 s2 = cross(world_up, f2);
	if (length(s2) < 0.001) {
		s2 = side;
	}
	s2 = normalize(s2);
	vec3 u2 = normalize(cross(f2, s2));

	float bank = -sin(swimph) * swim_yaw_amplitude * bank_strength;
	float cb = cos(bank);
	float sb = sin(bank);
	vec3 s3 = s2 * cb + u2 * sb;
	vec3 u3 = -s2 * sb + u2 * cb;

	vec3 mf = normalize(model_forward);
	vec3 mu = normalize(model_up);
	vec3 ms = normalize(cross(mu, mf));
	mu = normalize(cross(mf, ms));
	mat3 model_basis = mat3(ms, mu, mf);
	mat3 world_basis = mat3(s3, u3, f2);
	mat3 orient = world_basis * transpose(model_basis);

	float sc = fish_scale * (1.0 + (h_scale - 0.5) * fish_scale_variation);
	mat3 b = orient * sc;

	TRANSFORM = mat4(vec4(b[0], 0.0), vec4(b[1], 0.0), vec4(b[2], 0.0), vec4(pos, 1.0));

	vec3 fish_vel = f2 * (flow_speed * spd * path_length);

	CUSTOM.w += DELTA;
	bool do_emit = false;
	if (CUSTOM.w >= dust_interval) {
		CUSTOM.w -= dust_interval;
		float g = hash11(fi + floor(TIME * 60.0) * 1.7);
		do_emit = g < dust_spawn_chance;
	}
	if (do_emit) {
		mat4 dxf = TRANSFORM;
		uint flags = uint(1 | 4 | 8);
		emit_subparticle(dxf, fish_vel * dust_inherit_velocity, dust_color, vec4(0.0), flags);
	}
}
