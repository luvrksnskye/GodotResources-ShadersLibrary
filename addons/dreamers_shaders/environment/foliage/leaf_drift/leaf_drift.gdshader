// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Foliage/Shaders/leaf_drift_process.gdshader
shader_type particles;

group_uniforms Spawn;
uniform vec3 spawn_extents = vec3(3.0, 2.0, 3.0);
uniform vec3 spawn_offset = vec3(0.0, 2.0, 0.0);

group_uniforms Motion;
uniform vec3 wind_direction = vec3(1.0, -0.12, 0.4);
uniform float wind_strength : hint_range(0.0, 6.0) = 0.8;
uniform float fall_speed : hint_range(0.0, 6.0) = 0.6;
uniform float air_drag : hint_range(0.1, 12.0) = 2.2;

group_uniforms Sway;
uniform float sway_frequency : hint_range(0.0, 8.0) = 1.6;
uniform float sway_amplitude : hint_range(0.0, 4.0) = 1.1;
uniform float turbulence_scale : hint_range(0.01, 2.0) = 0.35;
uniform float turbulence_strength : hint_range(0.0, 4.0) = 0.9;

group_uniforms Tumble;
uniform float tumble_speed_min : hint_range(0.0, 12.0) = 1.5;
uniform float tumble_speed_max : hint_range(0.0, 12.0) = 5.0;

group_uniforms Size;
uniform float size_min : hint_range(0.01, 4.0) = 0.12;
uniform float size_max : hint_range(0.01, 4.0) = 0.24;

group_uniforms Fade;
uniform float fade_in : hint_range(0.001, 1.0) = 0.12;
uniform float fade_out : hint_range(0.001, 1.0) = 0.35;

float hash11(uint n) {
	n = (n << 13U) ^ n;
	n = n * (n * n * 15731U + 789221U) + 1376312589U;
	return float(n & 0x7fffffffU) / float(0x7fffffff);
}

vec3 flow_field(vec3 p, float t) {
	float s = turbulence_scale;
	return vec3(
		sin(p.z * s + t) - cos(p.y * s * 0.7 - t * 0.6),
		sin(p.x * s * 0.8 - t * 0.5) * 0.5,
		cos(p.x * s + t * 0.8) + sin(p.y * s * 0.6 + t)
	);
}

mat3 axis_angle(vec3 axis, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	float omc = 1.0 - c;
	vec3 a = normalize(axis);
	return mat3(
		vec3(c + a.x * a.x * omc, a.y * a.x * omc + a.z * s, a.z * a.x * omc - a.y * s),
		vec3(a.x * a.y * omc - a.z * s, c + a.y * a.y * omc, a.z * a.y * omc + a.x * s),
		vec3(a.x * a.z * omc + a.y * s, a.y * a.z * omc - a.x * s, c + a.z * a.z * omc)
	);
}

void start() {
	uint seed = NUMBER;
	float rx = hash11(seed * 3u + 1u);
	float ry = hash11(seed * 3u + 2u);
	float rz = hash11(seed * 3u + 3u);
	float rsz = hash11(seed * 7u + 11u);
	float rtb = hash11(seed * 7u + 23u);
	float rph = hash11(seed * 7u + 41u);

	vec3 local_pos = (vec3(rx, ry, rz) * 2.0 - 1.0) * spawn_extents + spawn_offset;
	vec4 world_pos = EMISSION_TRANSFORM * vec4(local_pos, 1.0);

	float sz = mix(size_min, size_max, rsz);
	float tumble_dir = rph < 0.5 ? -1.0 : 1.0;
	float tumble_speed = mix(tumble_speed_min, tumble_speed_max, rtb) * tumble_dir;

	TRANSFORM[0].xyz = vec3(sz, 0.0, 0.0);
	TRANSFORM[1].xyz = vec3(0.0, sz, 0.0);
	TRANSFORM[2].xyz = vec3(0.0, 0.0, sz);
	TRANSFORM[3].xyz = world_pos.xyz;

	VELOCITY = normalize(wind_direction) * wind_strength * 0.3;
	CUSTOM = vec4(0.0, rph * TAU, tumble_speed, sz);
	COLOR = vec4(1.0, 1.0, 1.0, 0.0);
}

void process() {
	float age = CUSTOM.x + DELTA;
	float phase = CUSTOM.y;
	float tumble_speed = CUSTOM.z;
	float sz = CUSTOM.w;
	CUSTOM.x = age;

	float life = max(LIFETIME, 0.0001);
	float t = clamp(age / life, 0.0, 1.0);

	vec3 pos = TRANSFORM[3].xyz;

	vec3 wind = normalize(wind_direction) * wind_strength;
	vec3 turb = flow_field(pos, TIME * 0.6 + phase) * turbulence_strength;

	vec2 wperp = normalize(vec2(-wind_direction.z, wind_direction.x) + vec2(0.0001, 0.0));
	float swing = sin(TIME * sway_frequency + phase) * sway_amplitude;
	vec3 sway = vec3(wperp.x, 0.0, wperp.y) * swing;

	vec3 target_vel = wind + turb + sway;
	target_vel.y -= fall_speed;

	VELOCITY = mix(VELOCITY, target_vel, clamp(air_drag * DELTA, 0.0, 1.0));
	pos += VELOCITY * DELTA;

	float angle = age * tumble_speed;
	vec3 axis = normalize(vec3(cos(phase), 0.65, sin(phase)));
	mat3 rot = axis_angle(axis, angle);
	mat3 scaled = rot * mat3(vec3(sz, 0.0, 0.0), vec3(0.0, sz, 0.0), vec3(0.0, 0.0, sz));

	TRANSFORM[0].xyz = scaled[0];
	TRANSFORM[1].xyz = scaled[1];
	TRANSFORM[2].xyz = scaled[2];
	TRANSFORM[3].xyz = pos;

	float alpha_in = smoothstep(0.0, fade_in, t);
	float alpha_out = 1.0 - smoothstep(1.0 - fade_out, 1.0, t);
	COLOR.a = alpha_in * alpha_out;
}
