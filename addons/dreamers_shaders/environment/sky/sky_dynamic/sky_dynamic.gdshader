// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Skye (@luvrksnskye)
// Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
// Origin: Dreamers Journey (Godot edition), World/Sky/Shaders/sky_dynamic.gdshader
shader_type sky;
render_mode use_half_res_pass;

uniform vec4 sky_phase_weights = vec4(0.0, 1.0, 0.0, 0.0);
uniform vec4 sky_top_color : source_color = vec4(0.32, 0.62, 0.92, 1.0);
uniform vec4 sky_mid_color : source_color = vec4(0.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform vec4 sky_sun_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);
uniform vec3 sky_sun_dir = vec3(0.4, 0.7, -0.6);
uniform vec3 sky_moon_dir = vec3(-0.4, -0.7, 0.6);
uniform float sky_night_strength : hint_range(0.0, 1.0) = 0.0;
uniform float sky_deep_night_weight : hint_range(0.0, 1.0) = 0.0;
uniform float sky_star_trail_angle = 0.0;
uniform float sky_star_trail_active : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sky_star_axis = vec3(0.0, 0.53, 0.85);
uniform float sky_star_trail_arc : hint_range(0.0, 1.0) = 0.0;
uniform float sky_meteor_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float landscape_star_shower : hint_range(0.0, 1.0) = 0.0;

group_uniforms Gradient;
uniform float horizon_softness : hint_range(0.0, 1.0) = 0.55;
uniform float gradient_smoothness : hint_range(0.5, 3.0) = 1.4;
uniform float zenith_boost : hint_range(0.0, 2.0) = 1.0;

uniform float painterly_amount : hint_range(0.0, 1.0) = 0.55;
uniform float painterly_bands : hint_range(2.0, 24.0) = 12.0;
uniform float painterly_softness : hint_range(0.05, 1.0) = 0.6;
uniform float painterly_warp : hint_range(0.0, 0.3) = 0.08;
uniform float painterly_warp_scale: hint_range(0.5, 8.0) = 2.0;
uniform float painterly_grain : hint_range(0.0, 0.15) = 0.04;
uniform float painterly_grain_scale: hint_range(20.0, 200.0) = 80.0;

uniform sampler2D brush_texture : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform bool brush_texture_enabled = false;
uniform float brush_texture_strength : hint_range(0.0, 1.0) = 0.35;
uniform float brush_texture_scale : hint_range(0.5, 16.0) = 4.0;
uniform float brush_texture_mode : hint_range(0.0, 1.0) = 0.5;
uniform float brush_texture_contrast : hint_range(0.5, 3.0) = 1.4;

uniform vec3 dawn_zenith : source_color = vec3(0.20, 0.28, 0.55);
uniform vec3 dawn_upper : source_color = vec3(0.45, 0.45, 0.78);
uniform vec3 dawn_mid : source_color = vec3(0.78, 0.62, 0.85);
uniform vec3 dawn_lower : source_color = vec3(1.00, 0.70, 0.72);
uniform vec3 dawn_horizon : source_color = vec3(1.00, 0.82, 0.78);
uniform vec3 dawn_below_near : source_color = vec3(0.60, 0.50, 0.65);
uniform vec3 dawn_below_far : source_color = vec3(0.20, 0.18, 0.35);

uniform vec3 noon_zenith : source_color = vec3(0.22, 0.45, 0.85);
uniform vec3 noon_upper : source_color = vec3(0.45, 0.62, 0.92);
uniform vec3 noon_mid : source_color = vec3(0.70, 0.78, 0.98);
uniform vec3 noon_lower : source_color = vec3(0.92, 0.85, 0.95);
uniform vec3 noon_horizon : source_color = vec3(1.00, 0.90, 0.90);
uniform vec3 noon_below_near : source_color = vec3(0.55, 0.65, 0.85);
uniform vec3 noon_below_far : source_color = vec3(0.15, 0.25, 0.45);

uniform vec3 dusk_zenith : source_color = vec3(0.18, 0.18, 0.45);
uniform vec3 dusk_upper : source_color = vec3(0.42, 0.30, 0.65);
uniform vec3 dusk_mid : source_color = vec3(0.80, 0.40, 0.70);
uniform vec3 dusk_lower : source_color = vec3(1.00, 0.45, 0.55);
uniform vec3 dusk_horizon : source_color = vec3(1.00, 0.62, 0.55);
uniform vec3 dusk_below_near : source_color = vec3(0.55, 0.30, 0.50);
uniform vec3 dusk_below_far : source_color = vec3(0.12, 0.08, 0.22);

uniform vec3 night_zenith : source_color = vec3(0.04, 0.04, 0.12);
uniform vec3 night_upper : source_color = vec3(0.10, 0.06, 0.28);
uniform vec3 night_mid : source_color = vec3(0.32, 0.14, 0.55);
uniform vec3 night_lower : source_color = vec3(0.65, 0.30, 0.72);
uniform vec3 night_horizon : source_color = vec3(0.85, 0.45, 0.78);
uniform vec3 night_below_near : source_color = vec3(0.20, 0.10, 0.30);
uniform vec3 night_below_far : source_color = vec3(0.02, 0.02, 0.08);

uniform vec3 deep_night_zenith : source_color = vec3(0.01, 0.02, 0.06);
uniform vec3 deep_night_upper : source_color = vec3(0.02, 0.04, 0.14);
uniform vec3 deep_night_mid : source_color = vec3(0.08, 0.18, 0.40);
uniform vec3 deep_night_lower : source_color = vec3(0.20, 0.40, 0.70);
uniform vec3 deep_night_horizon : source_color = vec3(0.45, 0.55, 0.85);
uniform vec3 deep_night_below_near : source_color = vec3(0.10, 0.15, 0.30);
uniform vec3 deep_night_below_far : source_color = vec3(0.01, 0.01, 0.05);

uniform float below_horizon_depth : hint_range(0.1, 1.0) = 0.6;

group_uniforms Brushwork;
uniform bool brushwork_enabled = true;
uniform float brushwork_strength : hint_range(0.0, 0.5) = 0.08;
uniform float brushwork_scale_a : hint_range(0.5, 8.0) = 2.5;
uniform float brushwork_scale_b : hint_range(2.0, 20.0) = 7.0;
uniform float brushwork_drift : hint_range(0.0, 0.1) = 0.01;

group_uniforms Sun;
uniform float sun_size : hint_range(0.0005, 0.05) = 0.004;
uniform float sun_halo_size : hint_range(0.01, 0.6) = 0.18;
uniform vec3 sun_color_core : source_color = vec3(2.50, 2.30, 1.80);
uniform vec3 sun_color_inner : source_color = vec3(1.80, 1.30, 0.70);
uniform vec3 sun_color_mid : source_color = vec3(1.40, 0.70, 0.45);
uniform vec3 sun_color_outer : source_color = vec3(1.00, 0.45, 0.55);
uniform float sun_bloom_size : hint_range(0.0, 1.0) = 0.45;
uniform float sun_bloom_strength: hint_range(0.0, 2.0) = 0.7;
uniform float sun_pulse_amount : hint_range(0.0, 0.3) = 0.08;
uniform float sun_pulse_speed : hint_range(0.0, 4.0) = 1.2;

uniform bool light_reflection_enabled = true;
uniform float light_reflection_strength : hint_range(0.0, 1.5) = 0.55;
uniform float light_reflection_radius : hint_range(0.5, 4.0) = 1.8;
uniform vec3 sun_reflection_color : source_color = vec3(1.00, 0.85, 0.70);
uniform vec3 moon_reflection_color : source_color = vec3(0.55, 0.65, 1.00);
uniform float moon_reflection_strength : hint_range(0.0, 1.5) = 0.14;
uniform float moon_reflection_power : hint_range(0.5, 32.0) = 9.0;
uniform float night_darkness : hint_range(0.1, 1.0) = 0.5;

group_uniforms GodRays;
uniform bool god_rays_enabled = true;
uniform float god_rays_strength : hint_range(0.0, 2.0) = 0.4;
uniform float god_rays_density : hint_range(10.0, 200.0) = 35.0;
uniform float god_rays_falloff : hint_range(1.0, 16.0) = 2.5;
uniform float god_rays_speed : hint_range(0.0, 1.0) = 0.03;
uniform float god_rays_softness : hint_range(0.0, 1.0) = 0.7;
uniform vec3 god_rays_color_near : source_color = vec3(1.50, 1.20, 0.80);
uniform vec3 god_rays_color_mid : source_color = vec3(1.20, 0.70, 0.60);
uniform vec3 god_rays_color_far : source_color = vec3(0.85, 0.50, 0.85);
uniform float god_rays_variation : hint_range(0.0, 1.0) = 0.5;

group_uniforms HorizonBands;
uniform bool horizon_bands_enabled = true;
uniform float horizon_bands_strength : hint_range(0.0, 2.0) = 1.2;
uniform vec3 band_color_1 : source_color = vec3(1.00, 0.50, 0.45);
uniform vec3 band_color_2 : source_color = vec3(1.00, 0.70, 0.60);
uniform vec3 band_color_3 : source_color = vec3(0.85, 0.55, 0.95);
uniform vec3 band_color_4 : source_color = vec3(0.45, 0.55, 1.00);
uniform float horizon_bands_height : hint_range(0.05, 0.6) = 0.30;

group_uniforms Sparkle;
uniform bool sparkle_enabled = true;
uniform float sparkle_density : hint_range(50.0, 600.0) = 280.0;
uniform float sparkle_brightness: hint_range(0.0, 3.0) = 1.0;
uniform float sparkle_size : hint_range(0.001, 0.02) = 0.005;
uniform float sparkle_speed : hint_range(0.5, 6.0) = 2.0;
uniform float sparkle_day_amount : hint_range(0.0, 2.0) = 0.6;
uniform float sparkle_dusk_amount : hint_range(0.0, 2.0) = 1.2;
uniform float sparkle_night_amount: hint_range(0.0, 2.0) = 0.0;

group_uniforms Moon;
uniform sampler2D moon_tex : filter_linear_mipmap, hint_default_white;
uniform bool moon_use_texture = false;
uniform float moon_size : hint_range(0.005, 0.08) = 0.025;
uniform float moon_brightness: hint_range(0.0, 4.0) = 1.6;
uniform vec3 moon_color : source_color = vec3(0.95, 0.95, 1.05);
uniform float moon_glow : hint_range(0.0, 1.0) = 0.35;
uniform float moon_phase : hint_range(0.0, 1.0) = 0.5;
uniform bool moon_phase_random = true;
uniform vec3 moon_halo_inner : source_color = vec3(0.80, 0.90, 1.10);
uniform vec3 moon_halo_mid : source_color = vec3(0.55, 0.70, 1.10);
uniform vec3 moon_halo_outer : source_color = vec3(0.40, 0.45, 0.95);
uniform float moon_bloom_size : hint_range(0.0, 1.0) = 0.35;
uniform float moon_bloom_strength : hint_range(0.0, 2.0) = 0.6;
uniform float moon_pulse_amount : hint_range(0.0, 0.3) = 0.06;
uniform float moon_pulse_speed : hint_range(0.0, 4.0) = 0.8;

group_uniforms MilkyWay;
uniform bool milky_way_enabled = true;
uniform float milky_way_strength : hint_range(0.0, 3.0) = 1.4;
uniform vec3 milky_way_color_a : source_color = vec3(0.20, 0.15, 0.55);
uniform vec3 milky_way_color_b : source_color = vec3(0.65, 0.30, 0.95);
uniform vec3 milky_way_color_c : source_color = vec3(1.00, 0.55, 0.85);
uniform vec3 milky_way_core_color : source_color = vec3(1.20, 1.10, 1.00);
uniform float milky_way_band_width : hint_range(0.05, 0.8) = 0.40;
uniform float milky_way_density : hint_range(0.5, 4.0) = 1.8;
uniform float milky_way_drift_speed : hint_range(0.0, 0.2) = 0.015;
uniform vec3 milky_way_axis = vec3(0.4, 0.7, 0.6);

group_uniforms Stars;
uniform float star_density : hint_range(20.0, 400.0) = 220.0;
uniform float star_brightness : hint_range(0.0, 4.0) = 2.2;
uniform float star_size : hint_range(0.001, 0.05) = 0.014;
uniform float star_twinkle_speed : hint_range(0.0, 8.0) = 2.5;
uniform float star_color_variety : hint_range(0.0, 1.0) = 0.7;
uniform float star_milky_boost : hint_range(1.0, 4.0) = 2.2;
uniform float star_cross_chance : hint_range(0.0, 1.0) = 0.35;
uniform float star_big_chance : hint_range(0.0, 0.5) = 0.08;
uniform float star_cross_thickness : hint_range(0.05, 0.5) = 0.18;
uniform float star_cross_length : hint_range(1.0, 8.0) = 3.5;
uniform float star_sparks_amount : hint_range(0.0, 1.0) = 0.6;
uniform float star_scintillation : hint_range(0.0, 2.0) = 1.0;

group_uniforms StarTrails;
uniform bool star_trails_enabled = true;
uniform vec3 star_trail_axis = vec3(0.15, 0.95, 0.25);
uniform bool star_clock_driven = true;
uniform float star_trail_pick : hint_range(0.0, 0.95) = 0.6;
uniform int star_trail_max_cells : hint_range(8, 128) = 64;
uniform float star_trail_speed : hint_range(0.0, 2.0) = 0.08;
uniform float star_trail_length : hint_range(0.5, 6.0) = 2.2;
uniform float star_trail_width : hint_range(0.3, 4.0) = 0.9;
uniform float star_trail_brightness : hint_range(0.0, 6.0) = 2.4;
uniform float star_trail_blend : hint_range(0.0, 1.0) = 0.65;
uniform float star_trail_threshold : hint_range(0.0, 1.0) = 0.92;
uniform float star_trail_saturation : hint_range(0.0, 1.0) = 0.15;
uniform vec3 star_trail_glow_color : source_color = vec3(0.45, 0.70, 1.20);
uniform vec3 star_trail_glow_color_b : source_color = vec3(0.85, 0.55, 1.20);
uniform float star_trail_glow : hint_range(0.0, 3.0) = 1.0;
uniform float star_trail_glow_width : hint_range(1.0, 8.0) = 2.5;
uniform float star_trail_speed_var : hint_range(0.0, 1.0) = 0.6;
uniform float star_trail_self_speed : hint_range(0.0, 4.0) = 1.4;

uniform bool star_trails_preview = false;
uniform float star_trails_preview_active : hint_range(0.0, 1.0) = 1.0;

group_uniforms ShootingStars;
uniform int shooting_count : hint_range(1, 12) = 5;
uniform float shooting_period : hint_range(2.0, 60.0) = 11.0;
uniform float shooting_duration : hint_range(0.2, 4.0) = 1.8;
uniform float shooting_brightness : hint_range(0.0, 6.0) = 3.0;

uniform float comet_length : hint_range(0.2, 2.0) = 0.85;
uniform float comet_travel : hint_range(0.3, 3.0) = 1.40;
uniform float comet_width : hint_range(0.005, 0.1) = 0.025;
uniform float comet_core_width : hint_range(0.001, 0.05) = 0.006;
uniform float comet_halo_width : hint_range(0.01, 0.2) = 0.06;
uniform float comet_head_glow : hint_range(0.0, 4.0) = 2.5;
uniform float comet_tail_taper : hint_range(0.5, 4.0) = 1.6;

uniform float comet_diagonal : hint_range(0.0, 1.0) = 0.30;
uniform float comet_diagonal_var : hint_range(0.0, 0.5) = 0.10;

uniform float comet_global_azimuth : hint_range(0.0, 360.0) = 200.0;
uniform float comet_azimuth_variation : hint_range(0.0, 90.0) = 20.0;
uniform float comet_spawn_spread : hint_range(0.0, 180.0) = 60.0;

uniform vec3 comet_core_color : source_color = vec3(2.50, 2.80, 3.00);
uniform vec3 comet_body_color : source_color = vec3(0.55, 0.95, 1.30);
uniform vec3 comet_body_deep : source_color = vec3(0.20, 0.45, 0.95);

uniform vec3 comet_halo_inner : source_color = vec3(1.10, 0.70, 0.85);
uniform vec3 comet_halo_mid : source_color = vec3(0.85, 0.55, 1.05);
uniform vec3 comet_halo_outer : source_color = vec3(0.50, 0.40, 1.00);
uniform float comet_halo_strength : hint_range(0.0, 3.0) = 1.4;

uniform int spark_count : hint_range(0, 24) = 10;
uniform float spark_strength : hint_range(0.0, 2.0) = 0.7;
uniform float spark_lifetime : hint_range(0.1, 2.0) = 0.8;
uniform float spark_size : hint_range(0.0005, 0.02) = 0.003;

group_uniforms MeteorShower;
uniform float meteor_radiant_azimuth : hint_range(0.0, 360.0) = 60.0;
uniform float meteor_radiant_elevation : hint_range(10.0, 90.0) = 58.0;
uniform float meteor_lanes : hint_range(40.0, 400.0) = 150.0;
uniform float meteor_sporadic : hint_range(0.0, 0.2) = 0.012;
uniform float meteor_density : hint_range(0.0, 1.0) = 0.32;
uniform float meteor_slot : hint_range(1.0, 10.0) = 3.0;
uniform float meteor_life : hint_range(0.2, 2.0) = 0.65;
uniform float meteor_speed : hint_range(0.2, 4.0) = 1.15;
uniform float meteor_length : hint_range(0.02, 0.6) = 0.2;
uniform float meteor_width : hint_range(0.001, 0.02) = 0.0032;
uniform vec3 meteor_head_color : source_color = vec3(1.75, 1.8, 2.1);
uniform vec3 meteor_tail_color : source_color = vec3(0.7, 0.55, 1.15);
uniform float meteor_brightness : hint_range(0.0, 4.0) = 1.3;

group_uniforms Atmosphere;
uniform bool atmosphere_enabled = true;
uniform vec3 earth_shadow_color : source_color = vec3(0.55, 0.58, 0.85);
uniform float earth_shadow_strength : hint_range(0.0, 1.0) = 0.7;
uniform vec3 belt_of_venus_color : source_color = vec3(1.00, 0.62, 0.78);
uniform float belt_of_venus_strength : hint_range(0.0, 1.5) = 0.55;
uniform vec3 sun_haze_color : source_color = vec3(1.00, 0.85, 0.70);
uniform float sun_haze_strength : hint_range(0.0, 1.5) = 0.35;
uniform float sun_halo22_strength : hint_range(0.0, 0.5) = 0.08;
uniform float cirrus_strength : hint_range(0.0, 1.0) = 0.45;
uniform float cirrus_scale : hint_range(0.1, 3.0) = 0.7;
uniform float cirrus_speed : hint_range(0.0, 0.05) = 0.004;
uniform float cirrus_wind_degrees : hint_range(-180.0, 180.0) = 25.0;
uniform vec3 cirrus_night_color : source_color = vec3(0.30, 0.32, 0.55);
uniform float breathing_strength : hint_range(0.0, 0.3) = 0.08;

group_uniforms NightVeils;
uniform bool night_veils_enabled = true;
uniform vec3 airglow_color_a : source_color = vec3(0.30, 0.70, 0.45);
uniform vec3 airglow_color_b : source_color = vec3(0.60, 0.35, 0.90);
uniform float airglow_strength : hint_range(0.0, 1.0) = 0.18;
uniform vec3 zodiacal_color : source_color = vec3(0.95, 0.85, 1.00);
uniform float zodiacal_strength : hint_range(0.0, 1.0) = 0.22;
uniform vec3 nebula_color_a : source_color = vec3(1.00, 0.45, 0.75);
uniform vec3 nebula_color_b : source_color = vec3(0.35, 0.75, 1.10);
uniform float nebula_strength : hint_range(0.0, 1.5) = 0.45;
uniform float dust_lane_strength : hint_range(0.0, 2.0) = 0.8;
uniform vec3 moon_halo22_color : source_color = vec3(0.70, 0.80, 1.10);
uniform float moon_halo22_strength : hint_range(0.0, 0.5) = 0.10;
uniform float aurora_strength : hint_range(0.0, 2.0) = 0.6;
uniform float aurora_speed : hint_range(0.0, 0.5) = 0.05;
uniform vec3 aurora_color_low : source_color = vec3(0.35, 1.00, 0.80);
uniform vec3 aurora_color_high : source_color = vec3(0.85, 0.45, 1.05);

group_uniforms Gouache;
uniform float haze_strength : hint_range(0.0, 1.0) = 0.3;
uniform float noon_glow_scale : hint_range(0.0, 1.0) = 0.35;
uniform float manager_influence : hint_range(0.0, 1.0) = 0.25;
uniform float haze_height : hint_range(0.02, 0.5) = 0.07;
uniform vec3 haze_color_day : source_color = vec3(0.96, 0.97, 1.00);
uniform vec3 haze_color_twilight : source_color = vec3(1.00, 0.86, 0.86);
uniform vec3 haze_color_night : source_color = vec3(0.72, 0.52, 0.86);
uniform float cloud_bank_strength : hint_range(0.0, 1.0) = 0.9;
uniform float cloud_bank_top : hint_range(0.05, 0.6) = 0.26;
uniform float cloud_bank_cells : hint_range(8.0, 96.0) = 22.0;
uniform float cloud_bank_gaps : hint_range(0.0, 0.9) = 0.35;
uniform float cloud_bank_softness : hint_range(0.001, 0.05) = 0.006;
uniform float cloud_bank_speed : hint_range(0.0, 0.05) = 0.002;
uniform vec3 cloud_lit_day : source_color = vec3(1.00, 1.00, 1.02);
uniform vec3 cloud_shade_day : source_color = vec3(0.78, 0.80, 0.98);
uniform vec3 cloud_lit_twilight : source_color = vec3(1.00, 0.82, 0.78);
uniform vec3 cloud_shade_twilight : source_color = vec3(0.60, 0.46, 0.78);
uniform vec3 cloud_lit_night : source_color = vec3(0.95, 0.68, 0.95);
uniform vec3 cloud_shade_night : source_color = vec3(0.30, 0.24, 0.58);
uniform vec3 cloud_night_glow : source_color = vec3(1.00, 0.70, 0.95);
uniform vec3 cloud_rim_night : source_color = vec3(0.50, 0.85, 1.00);
uniform float cloud_rim_night_strength : hint_range(0.0, 2.0) = 1.0;
uniform float cloud_cel : hint_range(0.0, 1.0) = 0.65;
uniform float npr_mottle_strength : hint_range(0.0, 1.0) = 0.4;
uniform float npr_mottle_scale : hint_range(0.5, 8.0) = 2.6;
uniform vec3 npr_mottle_dark : source_color = vec3(0.55, 0.62, 0.85);
uniform vec3 npr_mottle_light : source_color = vec3(1.15, 1.25, 1.35);
uniform vec3 star_dust_tint_a : source_color = vec3(1.00, 0.78, 0.95);
uniform vec3 star_dust_tint_b : source_color = vec3(0.82, 0.90, 1.00);

group_uniforms Cumulus;
uniform bool cumulus_enabled = true;
uniform float cumulus_strength : hint_range(0.0, 1.0) = 1.0;
uniform float cumulus_coverage : hint_range(0.0, 1.0) = 0.62;
uniform float cumulus_scale : hint_range(0.2, 12.0) = 1.3;
uniform vec2 cumulus_seed = vec2(13.7, 5.1);
uniform float cumulus_curve : hint_range(0.02, 1.0) = 0.4;
uniform float cumulus_softness : hint_range(0.005, 0.3) = 0.05;
uniform float cumulus_detail : hint_range(0.0, 1.0) = 0.8;
uniform float cumulus_shade : hint_range(0.0, 1.0) = 0.7;
uniform float cumulus_speed : hint_range(0.0, 0.1) = 0.006;
uniform vec2 cumulus_wind = vec2(1.0, 0.35);
uniform vec3 cumulus_lit_day : source_color = vec3(1.00, 1.00, 1.00);
uniform vec3 cumulus_shade_day : source_color = vec3(0.66, 0.74, 0.92);
uniform float cumulus_silver : hint_range(0.0, 3.0) = 1.2;
uniform float cumulus_cel : hint_range(0.0, 1.0) = 0.3;
uniform float cumulus_top_rim : hint_range(0.0, 1.0) = 0.35;
uniform float brush_strokes_strength : hint_range(0.0, 0.2) = 0.045;
uniform float brush_strokes_scale : hint_range(1.0, 60.0) = 14.0;
uniform float star_dust_strength : hint_range(0.0, 2.0) = 0.9;
uniform float star_dust_density : hint_range(1.0, 4.0) = 2.2;

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

vec2 hash22(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)),
				dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float value_noise_3d(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);

	float n000 = hash31(i + vec3(0, 0, 0));
	float n100 = hash31(i + vec3(1, 0, 0));
	float n010 = hash31(i + vec3(0, 1, 0));
	float n110 = hash31(i + vec3(1, 1, 0));
	float n001 = hash31(i + vec3(0, 0, 1));
	float n101 = hash31(i + vec3(1, 0, 1));
	float n011 = hash31(i + vec3(0, 1, 1));
	float n111 = hash31(i + vec3(1, 1, 1));

	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);

	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);

	return mix(nxy0, nxy1, f.z);
}

float fbm3(vec3 p, int octaves) {
	float a = 0.5;
	float v = 0.0;
	for (int i = 0; i < 6; i++) {
		if (i >= octaves) {
			break;
		}
		v += a * value_noise_3d(p);
		p *= 2.07;
		a *= 0.5;
	}
	return v;
}

vec3 mix5_palette(float y_norm,
					vec3 c0, vec3 c1, vec3 c2, vec3 c3, vec3 c4) {
	float curve = pow(y_norm, mix(2.0, 0.4, horizon_softness));

	vec3 result;
	if (curve < 0.25) {
		float t = pow(curve / 0.25, 1.0 / gradient_smoothness);
		result = mix(c0, c1, t);
	} else if (curve < 0.5) {
		float t = pow((curve - 0.25) / 0.25, 1.0 / gradient_smoothness);
		result = mix(c1, c2, t);
	} else if (curve < 0.75) {
		float t = pow((curve - 0.5) / 0.25, 1.0 / gradient_smoothness);
		result = mix(c2, c3, t);
	} else {
		float t = pow((curve - 0.75) / 0.25, 1.0 / gradient_smoothness);
		result = mix(c3, c4, t);
	}
	return result;
}

vec3 sky_gradient_phased(float y_signed) {
	vec4 w = sky_phase_weights;
	float dn = clamp(sky_deep_night_weight, 0.0, 1.0);

	if (y_signed >= 0.0) {
		float y_norm = clamp(y_signed, 0.0, 1.0);

		vec3 dawn = mix5_palette(y_norm,
			dawn_horizon, dawn_lower, dawn_mid, dawn_upper, dawn_zenith);
		vec3 noon = mix5_palette(y_norm,
			noon_horizon, noon_lower, noon_mid, noon_upper, noon_zenith);
		vec3 dusk = mix5_palette(y_norm,
			dusk_horizon, dusk_lower, dusk_mid, dusk_upper, dusk_zenith);
		vec3 night = mix5_palette(y_norm,
			night_horizon, night_lower, night_mid, night_upper, night_zenith);

		if (dn > 0.0001) {
			vec3 deep = mix5_palette(y_norm,
				deep_night_horizon, deep_night_lower, deep_night_mid,
				deep_night_upper, deep_night_zenith);
			night = mix(night, deep, dn);
		}

		return dawn * w.x + noon * w.y + dusk * w.z + night * w.w;
	} else {
		float y_below = clamp(-y_signed / max(below_horizon_depth, 0.05), 0.0, 1.0);
		float curve = pow(y_below, mix(1.5, 0.6, horizon_softness));

		vec3 dawn = (curve < 0.5)
			? mix(dawn_horizon, dawn_below_near, curve * 2.0)
			: mix(dawn_below_near, dawn_below_far, (curve - 0.5) * 2.0);
		vec3 noon = (curve < 0.5)
			? mix(noon_horizon, noon_below_near, curve * 2.0)
			: mix(noon_below_near, noon_below_far, (curve - 0.5) * 2.0);
		vec3 dusk = (curve < 0.5)
			? mix(dusk_horizon, dusk_below_near, curve * 2.0)
			: mix(dusk_below_near, dusk_below_far, (curve - 0.5) * 2.0);
		vec3 night = (curve < 0.5)
			? mix(night_horizon, night_below_near, curve * 2.0)
			: mix(night_below_near, night_below_far, (curve - 0.5) * 2.0);

		if (dn > 0.0001) {
			vec3 deep = (curve < 0.5)
				? mix(deep_night_horizon, deep_night_below_near, curve * 2.0)
				: mix(deep_night_below_near, deep_night_below_far, (curve - 0.5) * 2.0);
			night = mix(night, deep, dn);
		}

		return dawn * w.x + noon * w.y + dusk * w.z + night * w.w;
	}
}

vec3 painterly_sky(vec3 dir, float y_signed) {
	if (painterly_amount < 0.001) {
		return sky_gradient_phased(y_signed);
	}

	float warp_n1 = value_noise_3d(dir * painterly_warp_scale + vec3(0.0, 0.0, 13.0));
	float warp_n2 = value_noise_3d(dir * painterly_warp_scale * 2.3 + vec3(31.0));
	float warp = (warp_n1 - 0.5) * 0.7 + (warp_n2 - 0.5) * 0.3;
	float y_warped = y_signed + warp * painterly_warp;

	float bands = max(painterly_bands, 2.0);
	float scaled = y_warped * bands;
	float band_idx = floor(scaled);
	float band_frac = fract(scaled);

	float soft_step = smoothstep(0.5 - painterly_softness * 0.5,
									0.5 + painterly_softness * 0.5,
									band_frac);

	float y_quantized = (band_idx + soft_step) / bands;

	vec3 col_continuous = sky_gradient_phased(y_warped);
	vec3 col_painterly = sky_gradient_phased(y_quantized);
	vec3 col = mix(col_continuous, col_painterly, painterly_amount);

	return col;
}

vec3 painterly_detail(vec3 dir, vec3 col) {
	if (brush_texture_enabled) {
		vec2 brush_uv = vec2(
			atan(dir.z, dir.x) / (2.0 * PI),
			asin(clamp(dir.y, -1.0, 1.0)) / PI
		) * brush_texture_scale;

		vec3 sample_col = texture(brush_texture, brush_uv).rgb;
		float lum = dot(sample_col, vec3(0.299, 0.587, 0.114));
		float t = (lum - 0.5) * brush_texture_contrast + 0.5;
		t = clamp(t, 0.0, 1.0);

		vec3 chalk_col = col * mix(vec3(1.0), vec3(t * 1.4 + 0.3),
									brush_texture_strength);
		vec3 oil_col = col + col * ((t - 0.5) * brush_texture_strength * 1.5);
		col = mix(chalk_col, oil_col, brush_texture_mode);
	} else if (painterly_grain > 0.001) {
		float grain = value_noise_3d(dir * painterly_grain_scale);
		grain = (grain - 0.5) * 2.0;
		col *= 1.0 + grain * painterly_grain;
	}

	return col;
}

vec3 brushwork(vec3 dir, vec3 base_color) {
	if (!brushwork_enabled) {
		return base_color;
	}

	float t = TIME * brushwork_drift;
	float n_low = fbm3(dir * brushwork_scale_a + vec3(t, t * 0.6, 0.0), 3);
	float n_high = fbm3(dir * brushwork_scale_b + vec3(-t * 0.5, t, 7.0), 4);

	float brush = n_low * 0.7 + n_high * 0.5;
	brush = (brush - 0.6) * brushwork_strength;

	vec3 warm = vec3(1.05, 1.00, 0.95);
	vec3 cool = vec3(0.95, 0.98, 1.05);
	vec3 tint = mix(cool, warm, n_high);
	return base_color * (1.0 + brush) * mix(vec3(1.0), tint, abs(brush) * 2.0);
}

vec3 god_rays(vec3 dir, vec3 sun_n) {
	if (!god_rays_enabled) {
		return vec3(0.0);
	}

	vec3 up = abs(sun_n.y) > 0.95 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
	vec3 sx = normalize(cross(up, sun_n));
	vec3 sy = normalize(cross(sun_n, sx));

	float angle = atan(dot(dir, sy), dot(dir, sx));

	float t = TIME * god_rays_speed;
	float n1 = value_noise_3d(vec3(angle * god_rays_density * 0.05, t, 0.0));
	float n2 = value_noise_3d(vec3(angle * god_rays_density * 0.12, t * 1.2, 3.0));
	float n3 = value_noise_3d(vec3(angle * god_rays_density * 0.20, t * 0.8, 7.0));
	float rays = n1 * 0.5 + n2 * 0.3 + n3 * 0.2;

	float lo = mix(0.55, 0.30, god_rays_softness);
	float hi = mix(0.75, 0.95, god_rays_softness);
	rays = smoothstep(lo, hi, rays);
	rays = rays * rays * (3.0 - 2.0 * rays);

	float var_n = value_noise_3d(vec3(angle * god_rays_density * 0.015,
										t * 0.4 + 11.0, 0.0));
	float intensity_mod = mix(1.0, 0.5 + var_n * 1.0, god_rays_variation);
	rays *= intensity_mod;

	float sun_dot = max(dot(dir, sun_n), 0.0);
	float falloff = pow(sun_dot, god_rays_falloff);
	float core_fade = smoothstep(0.92, 0.985, sun_dot);
	falloff *= 1.0 - core_fade * 0.5;

	float intensity = rays * falloff * god_rays_strength;
	if (intensity < 0.001) {
		return vec3(0.0);
	}

	float ramp_t = 1.0 - sun_dot;
	ramp_t += (var_n - 0.5) * 0.15;
	ramp_t = clamp(ramp_t, 0.0, 1.0);

	vec3 ray_col;
	if (ramp_t < 0.5) {
		ray_col = mix(god_rays_color_near, god_rays_color_mid, ramp_t * 2.0);
	} else {
		ray_col = mix(god_rays_color_mid, god_rays_color_far, (ramp_t - 0.5) * 2.0);
	}

	return ray_col * intensity;
}

vec3 horizon_bands(vec3 dir) {
	if (!horizon_bands_enabled) {
		return vec3(0.0);
	}

	vec4 w = sky_phase_weights;
	float twilight = w.x + w.z;
	if (twilight < 0.001) {
		return vec3(0.0);
	}

	float y = clamp(dir.y, 0.0, 1.0);
	float h_mask = exp(-y / max(horizon_bands_height, 0.01));
	if (h_mask < 0.001) {
		return vec3(0.0);
	}

	float az = atan(dir.z, dir.x);
	float n = value_noise_3d(vec3(az * 1.5, y * 8.0, TIME * 0.02));
	float n2 = value_noise_3d(vec3(az * 0.7, y * 3.0, TIME * 0.01 + 5.0));
	float wobble = (n - 0.5) * 0.05 + (n2 - 0.5) * 0.03;
	float yw = y + wobble;

	float h = horizon_bands_height;
	float b1 = exp(-pow((yw - 0.00) / (h * 0.30), 2.0));
	float b2 = exp(-pow((yw - h * 0.40) / (h * 0.45), 2.0));
	float b3 = exp(-pow((yw - h * 0.85) / (h * 0.55), 2.0));
	float b4 = exp(-pow((yw - h * 1.40) / (h * 0.65), 2.0));

	vec3 col = band_color_1 * b1
				+ band_color_2 * b2
				+ band_color_3 * b3
				+ band_color_4 * b4;

	return col * h_mask * twilight * horizon_bands_strength;
}

vec3 sparkle_layer(vec3 dir) {
	if (!sparkle_enabled) {
		return vec3(0.0);
	}

	vec4 w = sky_phase_weights;
	float amount = sparkle_day_amount * w.y
					+ sparkle_dusk_amount * (w.x + w.z) * 0.5
					+ sparkle_night_amount* w.w;
	if (amount < 0.001) {
		return vec3(0.0);
	}

	vec2 uv = vec2(atan(dir.z, dir.x) / (2.0 * PI) + 0.5,
					asin(clamp(dir.y, -1.0, 1.0)) / PI + 0.5);

	vec2 grid = uv * sparkle_density;
	vec2 cell = floor(grid);
	vec2 frac = fract(grid);

	vec2 rnd = hash22(cell);
	float br = hash21(cell + 31.0);
	if (br < 0.92) {
		return vec3(0.0);
	}

	float d = length(frac - rnd);
	float disc = smoothstep(sparkle_size, 0.0, d);

	float phase = rnd.x * TAU;
	float blink = 0.5 + 0.5 * sin(TIME * sparkle_speed + phase);
	blink = pow(blink, 4.0);

	vec3 tint = mix(vec3(1.0, 0.95, 0.85), vec3(0.85, 0.95, 1.1), rnd.y);

	return disc * blink * tint * sparkle_brightness * amount;
}

struct MilkyResult {
	float mask;
	vec3 color;
};

MilkyResult milky_way_proc(vec3 dir) {
	MilkyResult res;
	res.mask = 0.0;
	res.color = vec3(0.0);
	if (!milky_way_enabled) {
		return res;
	}

	vec3 axis = normalize(milky_way_axis);
	float band = abs(dot(dir, axis));
	float band_falloff = exp(-band * band / (milky_way_band_width * milky_way_band_width));

	float t = TIME * milky_way_drift_speed;
	vec3 np = dir * milky_way_density + vec3(t, t * 0.7, -t * 0.5);

	float n_large = fbm3(np * 1.0, 4);
	float n_fine = fbm3(np * 3.5 + 17.0, 5);

	float clouds = n_large * 0.7 + n_fine * 0.5;
	clouds = smoothstep(0.40, 0.85, clouds);

	float mask = clouds * band_falloff;

	float core_density = smoothstep(0.55, 0.95, clouds) * (1.0 - band * 1.5);
	core_density = clamp(core_density, 0.0, 1.0);
	float core_pulse = 0.85 + 0.15 * sin(TIME * 0.4 + n_large * 6.28);

	float ramp = clamp(n_fine * 1.2 + (1.0 - band) * 0.3, 0.0, 1.0);
	vec3 col;
	if (ramp < 0.5) {
		col = mix(milky_way_color_a, milky_way_color_b, ramp * 2.0);
	} else {
		col = mix(milky_way_color_b, milky_way_color_c, (ramp - 0.5) * 2.0);
	}

	col = mix(col, milky_way_core_color, core_density * core_pulse * 0.7);

	res.mask = mask;
	res.color = col;
	return res;
}

float star_cross_shape(vec2 p, float thickness, float length_, float core) {
	float arm_h = exp(-abs(p.y) / thickness) * exp(-abs(p.x) / (length_ * 1.5));
	float arm_v = exp(-abs(p.x) / thickness) * exp(-abs(p.y) / (length_ * 1.5));
	float arms = max(arm_h, arm_v);
	float r = length(p);
	float center = exp(-r * r * 12.0) * core;
	return clamp(arms + center, 0.0, 2.0);
}

vec3 rotate_around_axis(vec3 v, vec3 k, float a) {
	float c = cos(a);
	float s = sin(a);
	return v * c + cross(k, v) * s + k * dot(k, v) * (1.0 - c);
}

float current_trail_angle() {
	if (star_trails_preview) {
		return TIME * star_trail_speed;
	}
	return sky_star_trail_angle;
}

vec3 star_axis() {
	if (star_clock_driven && !star_trails_preview && length(sky_star_axis) > 0.01) {
		return normalize(sky_star_axis);
	}
	return normalize(star_trail_axis);
}

float clock_trail_arc() {
	if (star_trails_preview) {
		return star_trail_length * 0.45 * star_trails_preview_active;
	}
	return sky_star_trail_arc;
}

float current_trail_active() {
	if (star_trails_preview) {
		return star_trails_preview_active;
	}
	return clamp(sky_star_trail_active, 0.0, 1.0);
}

vec3 star_trail_layer(vec3 dir, vec3 star_orig, float bright,
						vec2 rnd, float intensity_factor) {
	if (bright < star_trail_threshold) {
		return vec3(0.0);
	}

	float select_hash = hash11(rnd.x * 31.7 + rnd.y * 17.3 + 91.5);
	if (select_hash < star_trail_pick) {
		return vec3(0.0);
	}
	float chosen_intensity = star_clock_driven ? 0.6 + 0.4 * (select_hash - star_trail_pick) / (1.0 - star_trail_pick)
		: (select_hash - star_trail_pick) / (1.0 - star_trail_pick);

	float trail_var = hash11(rnd.x * 7.31 + rnd.y * 13.7);
	float per_star_intensity = pow(trail_var, 0.9) * 0.5 + 0.5;
	float width_var = 0.85 + hash11(rnd.x * 11.0) * 0.3;

	vec3 axis = star_axis();

	float dir_axis_dot = clamp(dot(dir, axis), -1.0, 1.0);
	float star_axis_dot = clamp(dot(star_orig, axis), -1.0, 1.0);
	float dir_lat = acos(dir_axis_dot);
	float star_lat = acos(star_axis_dot);

	float lat_diff = abs(dir_lat - star_lat);

	float radius_factor = sin(star_lat);
	if (radius_factor < 0.02) {
		return vec3(0.0);
	}

	float trail_w = star_trail_width * 0.0035 * width_var;
	float halo_w = trail_w * star_trail_glow_width;
	if (lat_diff > halo_w) {
		return vec3(0.0);
	}

	float lat_falloff_core = exp(-(lat_diff * lat_diff)
		/ (trail_w * trail_w * 0.4));
	float lat_falloff_halo = exp(-(lat_diff * lat_diff)
		/ (halo_w * halo_w * 0.35));

	vec3 star_perp = star_orig - axis * star_axis_dot;
	vec3 dir_perp = dir - axis * dir_axis_dot;
	float star_perp_len = length(star_perp);
	float dir_perp_len = length(dir_perp);
	if (star_perp_len < 1e-5 || dir_perp_len < 1e-5) {
		return vec3(0.0);
	}
	star_perp /= star_perp_len;
	dir_perp /= dir_perp_len;

	vec3 mov_dir = normalize(cross(axis, star_perp));
	float lon_x = dot(dir_perp, star_perp);
	float lon_y = dot(dir_perp, mov_dir);
	float lon_offset = atan(lon_y, lon_x);

	float angle_now = current_trail_angle();

	float speed_h = hash11(rnd.x * 53.7 + rnd.y * 29.1 + 3.7);
	float speed_factor = 1.0 + (speed_h * 2.0 - 1.0) * star_trail_speed_var;
	float own_speed = star_trail_self_speed * speed_factor;
	float phase_offset = hash11(rnd.x * 71.3 + rnd.y * 17.9) * 2.0 * PI;
	float head_pos = star_clock_driven ? angle_now : angle_now * own_speed + phase_offset;

	float arc_var = 0.7 + hash11(rnd.x * 23.1 + rnd.y * 5.7) * 0.6;
	float speed_norm = current_trail_active();
	float visual_arc_target = star_trail_length * 0.45 * arc_var
		* mix(0.55, 1.0, speed_norm);
	float arc_span = visual_arc_target / max(radius_factor, 0.10);
	arc_span = min(arc_span, 3.0 * PI);
	if (star_clock_driven) {
		arc_span = clock_trail_arc();
		if (arc_span < 0.0005) {
			return vec3(0.0);
		}
	}

	float behind = head_pos - lon_offset;
	behind = mod(behind + PI, 2.0 * PI) - PI;

	float v;
	if (arc_span <= 2.0 * PI) {
		if (behind < 0.0 || behind > arc_span) {
			return vec3(0.0);
		}
		v = 1.0 - behind / arc_span;
	} else {
		float behind_pos = mod(behind + 2.0 * PI, 2.0 * PI);
		float wraps = arc_span / (2.0 * PI);
		v = 1.0 - behind_pos / (2.0 * PI);
		v *= 1.0 / wraps;
		v = clamp(v, 0.0, 1.0);
	}

	float head_bias = 0.65;
	float dist_from_peak = abs(v - head_bias);
	float length_falloff = exp(-dist_from_peak * dist_from_peak / 0.10);
	float head_glint = pow(max(v - 0.85, 0.0) / 0.15, 3.0) * 0.5;
	if (star_clock_driven) {
		length_falloff = smoothstep(0.0, 0.3, v) * (0.75 + 0.25 * v);
		head_glint = 0.0;
	}

	float color_pick = rnd.y;
	vec3 tint;
	if (color_pick < 0.55) {
		tint = vec3(0.95, 0.97, 1.00);
	} else if (color_pick < 0.78) {
		tint = vec3(0.85, 0.92, 1.05);
	} else if (color_pick < 0.95) {
		tint = vec3(1.02, 0.96, 0.88);
	} else {
		tint = vec3(1.02, 0.90, 0.98);
	}
	tint = mix(vec3(0.97, 0.98, 1.00), tint, star_trail_saturation);

	float color_mix = hash11(rnd.x * 41.7 + rnd.y * 19.3);
	vec3 halo_tint = mix(star_trail_glow_color,
							star_trail_glow_color_b, color_mix);

	float trail_factor = smoothstep(star_trail_threshold,
									star_trail_threshold + 0.15, bright);

	vec3 core = tint * star_trail_brightness * lat_falloff_core
		* (length_falloff + head_glint);

	vec3 halo = halo_tint * star_trail_glow * lat_falloff_halo
		* length_falloff * 0.8;

	float total_intensity = chosen_intensity * trail_factor
		* per_star_intensity * intensity_factor;

	return (core + halo) * total_intensity;
}

vec3 evaluate_star_trails(vec3 dir, float milky_mask) {
	float trail_active = current_trail_active();
	if (!star_trails_enabled || trail_active < 0.0001) {
		return vec3(0.0);
	}
	if (dir.y < -0.05) {
		return vec3(0.0);
	}

	vec3 search_dir = dir;
	if (star_clock_driven) {
		search_dir = rotate_around_axis(dir, star_axis(), -(current_trail_angle() - clock_trail_arc() * 0.5));
	}
	vec2 uv = vec2(atan(search_dir.z, search_dir.x) / (2.0 * PI) + 0.5,
					asin(clamp(search_dir.y, -1.0, 1.0)) / PI + 0.5);

	vec2 grid = uv * star_density;
	vec2 cell_center = floor(grid);

	float boost = 1.0 + milky_mask * (star_milky_boost - 1.0);
	float threshold = mix(0.74, 0.5, milky_mask);

	vec3 acc = vec3(0.0);

	int search_x = int(clamp(star_trail_length * 2.5
		+ trail_active * 1.5, 4.0, 10.0));
	int search_y = 2;
	if (star_clock_driven) {
		float half_arc = clock_trail_arc() * 0.5;
		float cos_el = max(cos(asin(clamp(search_dir.y, -1.0, 1.0))), 0.25);
		search_x = int(clamp(half_arc * star_density / (2.0 * PI) / cos_el + 2.0, 2.0, 7.0));
		search_y = int(clamp(half_arc * star_density / PI + 2.0, 2.0, 6.0));
	}

	for (int dy = -search_y; dy <= search_y; dy++) {
		for (int dx = -search_x; dx <= search_x; dx++) {
			vec2 cell = cell_center + vec2(float(dx), float(dy));
			vec2 rnd = hash22(cell);
			float bright = hash21(cell + 17.0);
			if (bright < threshold) {
				continue;
			}

			if (bright < star_trail_threshold) {
				continue;
			}

			float select_hash = hash11(rnd.x * 31.7 + rnd.y * 17.3 + 91.5);
			if (select_hash < star_trail_pick) {
				continue;
			}

			vec2 star_pos = (rnd - 0.5) * 0.8;
			vec2 star_uv = (cell + 0.5 + star_pos) / star_density;
			float az_s = (star_uv.x - 0.5) * (2.0 * PI);
			float el_s = (star_uv.y - 0.5) * PI;
			float ce_s = cos(el_s);
			vec3 star_orig = vec3(cos(az_s) * ce_s, sin(el_s), sin(az_s) * ce_s);

			float intensity = (bright - threshold) / (1.0 - threshold);
			acc += star_trail_layer(dir, star_orig, bright, rnd,
									intensity * boost);
		}
	}

	return acc * trail_active;
}

vec3 stylized_stars(vec3 dir, float milky_mask) {
	vec3 dir_for_grid = dir;
	float trail_active = current_trail_active();
	if (star_trails_enabled) {
		dir_for_grid = rotate_around_axis(dir, star_axis(), -current_trail_angle());
	}

	vec2 uv = vec2(atan(dir_for_grid.z, dir_for_grid.x) / (2.0 * PI) + 0.5,
					asin(clamp(dir_for_grid.y, -1.0, 1.0)) / PI + 0.5);

	float boost = 1.0 + milky_mask * (star_milky_boost - 1.0);
	float threshold = mix(0.74, 0.5, milky_mask);

	vec2 grid = uv * star_density;
	vec2 cell = floor(grid);
	vec2 frac = fract(grid) - 0.5;

	vec2 rnd = hash22(cell);
	float bright = hash21(cell + 17.0);
	if (bright < threshold) {
		return vec3(0.0);
	}

	vec2 star_pos = (rnd - 0.5) * 0.8;
	vec2 p = frac - star_pos;

	float type_roll = hash21(cell + 53.0);
	int star_type = 0;
	if (type_roll < star_big_chance) {
		star_type = 2;
	} else if (type_roll < star_big_chance + star_cross_chance) {
		star_type = 1;
	}

	float size_var = 0.7 + hash21(cell + 91.0) * 0.6;
	float s = star_size * size_var;
	if (star_type == 2) {
		s *= 1.6;
	}

	float phase = rnd.x * TAU;
	float twinkle = 0.55 + 0.45 * sin(TIME * star_twinkle_speed + phase);
	float pulse_t = 0.7 + 0.3 * sin(TIME * star_twinkle_speed * 0.5 + phase * 1.7);

	float color_pick = rnd.y;
	vec3 tint;
	if (color_pick < 0.55) {
		tint = vec3(0.95, 0.97, 1.0);
	} else if (color_pick < 0.78) {
		tint = vec3(0.7, 0.85, 1.1);
	} else if (color_pick < 0.95) {
		tint = vec3(1.1, 0.95, 0.75);
	} else {
		tint = vec3(1.1, 0.8, 0.95);
	}
	tint = mix(vec3(0.95, 0.97, 1.0), tint, star_color_variety);

	float intensity = (bright - threshold) / (1.0 - threshold);

	float d = length(p);

	vec3 result = vec3(0.0);
	if (star_type == 0) {
		float disc = smoothstep(s, 0.0, d);
		float halo = smoothstep(s * 4.0, s, d) * 0.20;
		result = (disc + halo) * twinkle * tint;
	} else if (star_type == 1) {
		float rot_a = (rnd.x - 0.5) * 0.8;
		float ca = cos(rot_a);
		float sa = sin(rot_a);
		vec2 pr = vec2(p.x * ca - p.y * sa, p.x * sa + p.y * ca);

		vec2 pn = pr / s;
		float cross = star_cross_shape(pn, star_cross_thickness, star_cross_length, 1.0);
		float halo = smoothstep(s * 3.0, s, d) * 0.15;
		result = (cross * 0.8 + halo) * twinkle * tint;
	} else {
		float rot_a = (rnd.y - 0.5) * 0.6;
		float ca = cos(rot_a);
		float sa = sin(rot_a);
		vec2 pr = vec2(p.x * ca - p.y * sa, p.x * sa + p.y * ca);
		vec2 pn = pr / s;

		float cross = star_cross_shape(pn,
			star_cross_thickness * 0.9,
			star_cross_length * 1.2,
			1.2);
		float halo = smoothstep(s * 5.0, s * 0.5, d) * 0.30;
		float core = smoothstep(s * 0.6, 0.0, d) * 1.5;

		result = (cross + halo + core) * pulse_t * tint;

		if (star_sparks_amount > 0.001) {
			for (int i = 0; i < 4; i++) {
				float fi = float(i);
				vec2 spark_offset = vec2(
					sin(fi * 1.7 + rnd.x * 6.28),
					cos(fi * 2.3 + rnd.y * 6.28)
				) * s * 2.5;
				vec2 sp = p - spark_offset;
				float sd = length(sp);
				float sps = s * 0.25 * (0.5 + hash11(rnd.x + fi) * 0.5);
				float sp_disc = smoothstep(sps, 0.0, sd);
				float sp_blink = 0.5 + 0.5 * sin(TIME * star_twinkle_speed * 1.5
					+ phase + fi * 1.3);
				result += sp_disc * sp_blink * tint * star_sparks_amount * 0.5;
			}
		}
	}

	vec3 point_contribution = result * intensity * star_brightness * boost;

	if (star_trails_enabled && trail_active > 0.0001
		&& bright >= star_trail_threshold) {
		float blend = star_trail_blend * trail_active;
		point_contribution *= (1.0 - blend);
	}

	return point_contribution;
}

vec3 moon_layer(vec3 dir) {
	vec3 moon_n = normalize(sky_moon_dir + vec3(0.0001));
	float md = dot(dir, moon_n);

	float ang = 1.0 - md;

	if (md < -0.1) {
		return vec3(0.0);
	}

	float moon_pulse = 1.0 + sin(TIME * moon_pulse_speed) * moon_pulse_amount
					+ sin(TIME * moon_pulse_speed * 1.3 + 0.7) * moon_pulse_amount * 0.5;

	float phase = moon_phase;
	if (moon_phase_random) {
		float night_id = floor(TIME / 60.0);
		phase = hash11(night_id * 3.731);
	}
	float fullness = abs(sin(phase * PI));

	float disc = smoothstep(1.0 - moon_size * moon_size,
							1.0 - moon_size * moon_size * 0.3, md);

	vec3 col = vec3(0.0);

	float halo_inner = exp(-ang / (moon_size * 4.0)) * 0.55;
	float halo_mid_v = exp(-ang / (moon_size * 12.0)) * 0.35;
	float halo_outer = exp(-ang * ang
		/ (moon_size * moon_size * 600.0)) * 0.20;
	float bloom = exp(-ang * ang
		/ (moon_bloom_size * moon_bloom_size * 0.5)) * moon_bloom_strength;

	halo_mid_v = max(halo_mid_v - halo_inner * 0.6, 0.0);
	halo_outer = max(halo_outer - halo_mid_v * 0.6 - halo_inner * 0.3, 0.0);

	col += moon_halo_inner * halo_inner;
	col += moon_halo_mid * halo_mid_v;
	col += moon_halo_outer * halo_outer;
	vec3 bloom_col = mix(moon_halo_mid, moon_halo_outer, 0.5);
	col += bloom_col * bloom * (0.4 + fullness * 0.6);

	col *= 0.5 + fullness * 0.8;

	if (disc > 0.001) {
		vec3 up = abs(moon_n.y) > 0.95 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
		vec3 mx = normalize(cross(up, moon_n));
		vec3 my = normalize(cross(moon_n, mx));

		vec3 rel = dir - moon_n * md;
		float u = dot(rel, mx) / moon_size;
		float v = dot(rel, my) / moon_size;

		float shadow_offset = cos(phase * TAU);
		float shadow_dist = u - shadow_offset * 1.0;
		float term_width = 0.35;
		float lit = (shadow_offset > 0.0)
			? smoothstep(-term_width, term_width, shadow_dist)
			: 1.0 - smoothstep(-term_width, term_width, shadow_dist);
		lit = lit * lit * (3.0 - 2.0 * lit);

		lit = mix(0.0, lit, smoothstep(0.0, 0.15, fullness));
		lit = mix(lit, 1.0, smoothstep(0.85, 1.0, fullness));

		vec3 surface = moon_color;
		if (moon_use_texture) {
			vec2 muv = vec2(u * 0.5 + 0.5, v * 0.5 + 0.5);
			surface *= texture(moon_tex, muv).rgb;
		} else {
			float n = hash21(vec2(u * 8.0, v * 8.0)) * 0.15 + 0.85;
			surface *= n;
		}

		col += surface * disc * lit * moon_brightness * moon_pulse;
	}

	float center_glow = pow(max(md, 0.0), 256.0) * moon_glow;
	col += moon_color * center_glow * fullness * 0.5 * moon_pulse;

	float moon_y = sky_moon_dir.y;
	float fade = smoothstep(-0.05, 0.35, moon_y);
	float low_glow = pow(max(md, 0.0), 64.0) * (1.0 - fade) * 0.6;
	col *= mix(0.4, 1.0, fade);
	col += moon_halo_inner * low_glow * fullness;

	return col;
}

vec3 shooting_star(vec3 dir, float seed) {
	float period = shooting_period;
	float local_t = TIME / period + hash11(seed * 7.13);
	float cycle = floor(local_t);
	float t = fract(local_t);

	float life_frac = shooting_duration / period;
	if (t > life_frac) {
		return vec3(0.0);
	}

	float comet_rank = hash11(seed * 1.91 + floor(cycle) * 0.317);
	float intensity = clamp(sky_meteor_intensity, 0.05, 1.0);
	if (comet_rank > intensity) {
		return vec3(0.0);
	}

	float life = clamp(t / life_frac, 0.0, 1.0);

	float comet_var = hash11(seed * 5.71);
	float length_mult = mix(0.5, 1.6, comet_var);
	float brightness_mult = mix(0.6, 1.4, hash11(seed * 8.13 + 3.7));
	float width_mult = mix(0.7, 1.3, hash11(seed * 11.5 + 7.2));

	float s = seed + cycle * 91.7;
	vec2 r1 = hash22(vec2(s, s + 1.0));
	vec2 r2 = hash22(vec2(s + 2.0, s + 3.0));

	float global_az_rad = comet_global_azimuth * (PI / 180.0);
	float spawn_az_center = global_az_rad + PI;
	float spawn_spread_rad = comet_spawn_spread * (PI / 180.0);
	float az = spawn_az_center + (r1.x - 0.5) * 2.0 * spawn_spread_rad;

	float el = mix(0.78, 0.96, r1.y);
	float ce = sqrt(max(0.0, 1.0 - el * el));
	vec3 origin = normalize(vec3(cos(az) * ce, el, sin(az) * ce));

	float az_variation = (r2.y - 0.5) * 2.0
		* (comet_azimuth_variation * (PI / 180.0));
	float target_az = global_az_rad + az_variation;
	vec3 target_horizontal = vec3(cos(target_az), 0.0, sin(target_az));

	vec3 horizontal = normalize(target_horizontal
		- origin * dot(origin, target_horizontal) + vec3(1e-4));

	vec3 down_proj = normalize(vec3(0.0, -1.0, 0.0)
		- origin * dot(origin, vec3(0.0, -1.0, 0.0)) + vec3(1e-4));

	float diag = clamp(comet_diagonal
		+ (r2.x - 0.5) * 2.0 * comet_diagonal_var, 0.05, 0.95);
	float angle = diag * (PI * 0.5);
	vec3 fall_dir = normalize(horizontal * cos(angle) + down_proj * sin(angle));

	float travel = comet_travel * length_mult;

	float t_arc = travel * life;
	vec3 head = normalize(origin * cos(t_arc) + fall_dir * sin(t_arc));

	vec3 tangent = normalize(-origin * sin(t_arc) + fall_dir * cos(t_arc));

	float dot_o = dot(dir, origin);
	float dot_f = dot(dir, fall_dir);
	float ang_dir = atan(dot_f, dot_o);

	float u_along = ang_dir - t_arc;

	vec3 plane_normal = normalize(cross(origin, fall_dir));
	float u_perp_plane = dot(dir, plane_normal);

	float along_to_tail = -u_along;

	vec3 result = vec3(0.0);

	{
		float head_d = length(dir - head);
		float core = exp(-head_d * head_d / (comet_core_width * comet_core_width * 0.5));
		float glow_size = comet_core_width * comet_head_glow * 4.0;
		float glow = exp(-head_d * head_d / (glow_size * glow_size * 0.5)) * 0.6;
		vec3 rel_h = dir - head;
		float along_axis = dot(rel_h, tangent);
		vec3 perp_vec = rel_h - tangent * along_axis;
		float perp_axis = length(perp_vec);
		float cross_h = exp(-abs(perp_axis) / (comet_core_width * 0.5))
						* exp(-abs(along_axis) / (comet_core_width * 8.0));
		float cross_v = exp(-abs(along_axis) / (comet_core_width * 0.5))
						* exp(-abs(perp_axis) / (comet_core_width * 8.0));
		float cross_glow = max(cross_h, cross_v) * 0.7;

		float fade_head = smoothstep(0.0, 0.05, life) * smoothstep(1.0, 0.85, life);
		result += (core * 2.5 + glow + cross_glow)
				* comet_core_color * fade_head * shooting_brightness;
	}

	float trail_len = min(comet_length, t_arc);
	if (along_to_tail > 0.0 && along_to_tail < trail_len && trail_len > 0.001) {
		float v = along_to_tail / trail_len;

		float taper = pow(1.0 - v, 1.0 / comet_tail_taper);
		taper = max(taper, 0.05) * (1.0 - v * 0.95);

		float w_core = comet_core_width * taper;
		float w_body = comet_width * taper * width_mult;
		float w_halo = comet_halo_width * taper;

		float p = abs(u_perp_plane);

		float core_falloff = exp(-(p * p) / (w_core * w_core * 0.5));
		float core_along = pow(taper, 0.5);
		vec3 core_layer = comet_core_color * core_falloff * core_along * 1.5;

		float body_falloff = exp(-(p * p) / (w_body * w_body * 0.5));
		body_falloff = max(body_falloff - core_falloff * 0.7, 0.0);
		vec3 body_col = mix(comet_body_color, comet_body_deep, v * 0.85);
		vec3 body_layer = body_col * body_falloff * (0.6 + taper * 0.6);

		float halo_outer = exp(-(p * p) / (w_halo * w_halo * 0.5));
		float halo_inner_mask = exp(-(p * p) / (w_body * w_body * 0.5));
		float halo_band = max(halo_outer - halo_inner_mask * 0.85, 0.0);

		float halo_t = clamp(p / w_halo, 0.0, 1.0);
		vec3 halo_col;
		if (halo_t < 0.5) {
			halo_col = mix(comet_halo_inner, comet_halo_mid, halo_t * 2.0);
		} else {
			halo_col = mix(comet_halo_mid, comet_halo_outer, (halo_t - 0.5) * 2.0);
		}
		vec3 halo_layer = halo_col * halo_band * comet_halo_strength
						* (0.5 + taper * 0.7);

		float n_along = value_noise_3d(vec3(v * 18.0, seed * 31.0, cycle));
		float wobble = 0.85 + n_along * 0.3;
		core_layer *= wobble;
		body_layer *= wobble;

		float fade = smoothstep(0.0, 0.04, life) * smoothstep(1.0, 0.7, life);

		result += (core_layer + body_layer + halo_layer)
				* fade * shooting_brightness;
	}

	if (spark_strength > 0.001 && spark_count > 0) {
		for (int i = 0; i < 24; i++) {
			if (i >= spark_count) {
				break;
			}
			float fi = float(i) / float(max(spark_count - 1, 1));

			float birth = fi * life_frac * 0.85;
			if (t < birth) {
				continue;
			}
			float age_norm = (t - birth) / max(spark_lifetime / period, 0.01);
			if (age_norm > 1.0) {
				continue;
			}

			float t_arc_birth = travel * fi;
			vec3 spark_base = normalize(origin * cos(t_arc_birth)
										+ fall_dir * sin(t_arc_birth));

			vec2 jseed = vec2(seed + fi * 13.0, cycle);
			vec2 j = (hash22(jseed) - 0.5);

			vec3 sp_up = abs(spark_base.y) > 0.95
				? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
			vec3 sp_x = normalize(cross(sp_up, spark_base));
			vec3 sp_y = normalize(cross(spark_base, sp_x));

			float drift = age_norm * 0.5;
			vec3 spark_pos = normalize(spark_base
				+ (sp_x * j.x + sp_y * j.y) * comet_width * (0.3 + drift));

			float dist = length(dir - spark_pos);
			float sz = spark_size * (0.4 + hash11(seed + fi * 7.0) * 0.8)
					* (1.0 - age_norm * 0.4);

			float disc = exp(-(dist * dist) / (sz * sz * 0.5));
			float halo = exp(-(dist * dist) / (sz * sz * 8.0)) * 0.3;

			float fade_in = smoothstep(0.0, 0.15, age_norm);
			float fade_out = 1.0 - age_norm;
			fade_out = fade_out * fade_out;
			float fade = fade_in * fade_out;

			vec3 spark_tint = mix(comet_core_color * 0.6,
									comet_halo_inner, fi);

			result += (disc + halo) * fade * spark_tint * spark_strength;
		}
	}

	return result * brightness_mult;
}

vec3 meteor_shower(vec3 dir) {
	float chance = mix(meteor_sporadic, meteor_density, clamp(landscape_star_shower, 0.0, 1.0));
	if (chance <= 0.0) {
		return vec3(0.0);
	}
	float az = radians(meteor_radiant_azimuth);
	float el = radians(meteor_radiant_elevation);
	vec3 radiant = vec3(cos(az) * cos(el), sin(el), sin(az) * cos(el));
	vec3 bx = normalize(cross(vec3(0.0, 1.0, 0.0), radiant) + vec3(1e-4, 0.0, 0.0));
	vec3 by = cross(radiant, bx);
	float theta = acos(clamp(dot(dir, radiant), -1.0, 1.0));
	float phi = atan(dot(dir, by), dot(dir, bx));
	vec3 acc = vec3(0.0);
	for (int layer = 0; layer < 3; layer++) {
		float fl = float(layer);
		float lanes = meteor_lanes + fl * 37.0;
		float lp = (phi / TAU + 0.5) * lanes + fl * 0.37;
		float lane = floor(lp);
		float tt = TIME / meteor_slot + hash11(lane * 1.37 + fl * 17.1) * 7.0;
		float slot = floor(tt);
		float key = lane * 3.1 + slot * 11.7 + fl * 5.3;
		if (hash11(key) > chance) {
			continue;
		}
		float a = fract(tt) * meteor_slot - hash11(key + 0.71) * (meteor_slot - meteor_life);
		if (a < 0.0 || a > meteor_life) {
			continue;
		}
		float life = a / meteor_life;
		float head = mix(0.18, 1.15, hash11(key + 1.93)) + a * meteor_speed * mix(0.7, 1.3, hash11(key + 2.57));
		float len = meteor_length * mix(0.5, 1.4, hash11(key + 3.11)) * min(1.0, a * 6.0);
		float along = head - theta;
		if (along < -meteor_width * 2.0 || along > len) {
			continue;
		}
		float center = 0.5 + (hash11(key + 4.39) - 0.5) * 0.6;
		float perp = abs(lp - lane - center) * TAU / lanes * sin(theta);
		float k = clamp(along / max(len, 1e-4), 0.0, 1.0);
		float w = meteor_width * (1.0 - k * 0.6);
		float core = exp(-perp * perp / (w * w));
		float tail = pow(1.0 - k, 1.5);
		float fade = smoothstep(0.0, 0.12, life) * (1.0 - smoothstep(0.6, 1.0, life));
		acc += mix(meteor_tail_color, meteor_head_color, tail * tail) * core * tail * fade * meteor_brightness;
	}
	return acc;
}

vec3 shooting_stars(vec3 dir) {
	vec3 acc = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		if (i >= shooting_count) {
			break;
		}
		acc += shooting_star(dir, float(i) * 13.37 + 1.0);
	}
	return acc;
}

struct PolarCoord {
	float lat;
	float lon;
	float row;
};

void polar_basis(vec3 axis, out vec3 b1, out vec3 b2) {
	vec3 ref = abs(axis.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	b1 = normalize(cross(ref, axis));
	b2 = cross(axis, b1);
}

float polar_row_height() {
	return PI / max(star_density, 1.0);
}

float polar_cols(float row) {
	float h = polar_row_height();
	float lat_c = (row + 0.5) * h;
	return max(3.0, floor(2.0 * PI * sin(lat_c) / (2.0 * h)));
}

PolarCoord polar_of(vec3 dir, vec3 axis, vec3 b1, vec3 b2, float angle) {
	PolarCoord c;
	c.lat = acos(clamp(dot(dir, axis), -1.0, 1.0));
	c.lon = mod(atan(dot(dir, b2), dot(dir, b1)) - angle, 2.0 * PI);
	c.row = floor(c.lat / polar_row_height());
	return c;
}

vec2 polar_star(float row, float col, float ncols, vec2 rnd) {
	float h = polar_row_height();
	float lat = (row + 0.5 + (rnd.y - 0.5) * 0.8) * h;
	float lon = (col + 0.5 + (rnd.x - 0.5) * 0.8) * (2.0 * PI / ncols);
	return vec2(lat, lon);
}

vec3 polar_stars(vec3 dir, float milky_mask) {
	vec3 axis = star_axis();
	vec3 b1;
	vec3 b2;
	polar_basis(axis, b1, b2);
	PolarCoord c = polar_of(dir, axis, b1, b2, current_trail_angle());
	float ncols = polar_cols(c.row);
	float col_i = floor(c.lon / (2.0 * PI) * ncols);
	vec2 cell = vec2(col_i, c.row);

	float boost = 1.0 + milky_mask * (star_milky_boost - 1.0);
	float threshold = mix(0.74, 0.5, milky_mask);
	vec2 rnd = hash22(cell);
	float bright = hash21(cell + 17.0);
	if (bright < threshold) {
		return vec3(0.0);
	}

	vec2 sp = polar_star(c.row, col_i, ncols, rnd);
	float dlon = mod(c.lon - sp.y + PI, 2.0 * PI) - PI;
	vec2 p = vec2(dlon * ncols / (2.0 * PI), (c.lat - sp.x) / polar_row_height());

	float type_roll = hash21(cell + 53.0);
	int star_type = 0;
	if (type_roll < star_big_chance) {
		star_type = 2;
	} else if (type_roll < star_big_chance + star_cross_chance) {
		star_type = 1;
	}
	float size_var = 0.7 + hash21(cell + 91.0) * 0.6;
	float s = star_size * size_var;
	if (star_type == 2) {
		s *= 1.6;
	}

	float low = 1.0 - smoothstep(0.0, 0.35, dir.y);
	float phase = rnd.x * TAU;
	float twinkle = 0.55 + 0.45 * sin(TIME * star_twinkle_speed * (1.0 + low * star_scintillation) + phase);
	twinkle = mix(twinkle, twinkle * (0.6 + 0.4 * sin(TIME * 13.0 + phase * 3.0)), low * star_scintillation * 0.5);
	float pulse_t = 0.7 + 0.3 * sin(TIME * star_twinkle_speed * 0.5 + phase * 1.7);

	float color_pick = rnd.y;
	vec3 tint;
	if (color_pick < 0.55) {
		tint = vec3(0.95, 0.97, 1.0);
	} else if (color_pick < 0.78) {
		tint = vec3(0.7, 0.85, 1.1);
	} else if (color_pick < 0.95) {
		tint = vec3(1.1, 0.95, 0.75);
	} else {
		tint = vec3(1.1, 0.8, 0.95);
	}
	tint = mix(vec3(0.95, 0.97, 1.0), tint, star_color_variety);
	float intensity = (bright - threshold) / (1.0 - threshold);
	float d = length(p);

	vec3 result = vec3(0.0);
	if (star_type == 0) {
		float disc = smoothstep(s, 0.0, d);
		float halo = smoothstep(s * 4.0, s, d) * 0.20;
		result = (disc + halo) * twinkle * tint;
	} else if (star_type == 1) {
		float rot_a = (rnd.x - 0.5) * 0.8;
		vec2 pr = vec2(p.x * cos(rot_a) - p.y * sin(rot_a), p.x * sin(rot_a) + p.y * cos(rot_a));
		float cross_v = star_cross_shape(pr / s, star_cross_thickness, star_cross_length, 1.0);
		float halo = smoothstep(s * 3.0, s, d) * 0.15;
		result = (cross_v * 0.8 + halo) * twinkle * tint;
	} else {
		float rot_a = (rnd.y - 0.5) * 0.6;
		vec2 pr = vec2(p.x * cos(rot_a) - p.y * sin(rot_a), p.x * sin(rot_a) + p.y * cos(rot_a));
		float cross_v = star_cross_shape(pr / s, star_cross_thickness * 0.9, star_cross_length * 1.2, 1.2);
		float halo = smoothstep(s * 5.0, s * 0.5, d) * 0.30;
		float core = smoothstep(s * 0.6, 0.0, d) * 1.5;
		result = (cross_v + halo + core) * pulse_t * tint;
		if (star_sparks_amount > 0.001) {
			for (int i = 0; i < 4; i++) {
				float fi = float(i);
				vec2 off = vec2(sin(fi * 1.7 + rnd.x * 6.28), cos(fi * 2.3 + rnd.y * 6.28)) * s * 2.5;
				float sd = length(p - off);
				float sps = s * 0.25 * (0.5 + hash11(rnd.x + fi) * 0.5);
				float sp_blink = 0.5 + 0.5 * sin(TIME * star_twinkle_speed * 1.5 + phase + fi * 1.3);
				result += smoothstep(sps, 0.0, sd) * sp_blink * tint * star_sparks_amount * 0.5;
			}
		}
	}

	vec3 point = result * intensity * star_brightness * boost;
	float trail_active = current_trail_active();
	if (star_trails_enabled && trail_active > 0.0001 && bright >= star_trail_threshold) {
		point *= 1.0 - star_trail_blend * trail_active;
	}
	return point;
}

vec3 polar_star_trails(vec3 dir, float milky_mask) {
	float trail_active = current_trail_active();
	if (!star_trails_enabled || trail_active < 0.0001) {
		return vec3(0.0);
	}
	if (dir.y < -0.05) {
		return vec3(0.0);
	}
	float arc = clock_trail_arc();
	if (arc < 0.0005) {
		return vec3(0.0);
	}

	vec3 axis = star_axis();
	vec3 b1;
	vec3 b2;
	polar_basis(axis, b1, b2);
	PolarCoord c = polar_of(dir, axis, b1, b2, current_trail_angle());

	float boost = 1.0 + milky_mask * (star_milky_boost - 1.0);
	float threshold = mix(0.74, 0.5, milky_mask);
	float trail_w_base = star_trail_width * 0.0035;

	vec3 acc = vec3(0.0);
	for (int dr = -1; dr <= 1; dr++) {
		float row = c.row + float(dr);
		if (row < 0.0) {
			continue;
		}
		float ncols = polar_cols(row);
		float cell_lon = 2.0 * PI / ncols;
		float col0 = floor(c.lon / cell_lon) - 1.0;
		int count = int(min(ceil(arc / cell_lon) + 2.0, float(star_trail_max_cells)));
		for (int k = 0; k < 128; k++) {
			if (k > count) {
				break;
			}
			float col_i = mod(col0 + float(k), ncols);
			vec2 cell = vec2(col_i, row);
			float bright = hash21(cell + 17.0);
			if (bright < max(threshold, star_trail_threshold)) {
				continue;
			}
			vec2 rnd = hash22(cell);
			float select_hash = hash11(rnd.x * 31.7 + rnd.y * 17.3 + 91.5);
			if (select_hash < star_trail_pick) {
				continue;
			}

			vec2 sp = polar_star(row, col_i, ncols, rnd);
			float behind = mod(sp.y - c.lon, 2.0 * PI);
			if (behind > arc) {
				continue;
			}
			float lat_diff = abs(c.lat - sp.x);
			float width_var = 0.85 + hash11(rnd.x * 11.0) * 0.3;
			float trail_w = trail_w_base * width_var;
			float halo_w = trail_w * star_trail_glow_width;
			if (lat_diff > halo_w) {
				continue;
			}

			float v = 1.0 - behind / arc;
			float along = smoothstep(0.0, 0.3, v) * (0.75 + 0.25 * v);
			float core_f = exp(-(lat_diff * lat_diff) / (trail_w * trail_w * 0.4));
			float halo_f = exp(-(lat_diff * lat_diff) / (halo_w * halo_w * 0.35));

			float color_pick = rnd.y;
			vec3 tint;
			if (color_pick < 0.55) {
				tint = vec3(0.95, 0.97, 1.00);
			} else if (color_pick < 0.78) {
				tint = vec3(0.85, 0.92, 1.05);
			} else if (color_pick < 0.95) {
				tint = vec3(1.02, 0.96, 0.88);
			} else {
				tint = vec3(1.02, 0.90, 0.98);
			}
			tint = mix(vec3(0.97, 0.98, 1.00), tint, star_trail_saturation);
			vec3 halo_tint = mix(star_trail_glow_color, star_trail_glow_color_b, hash11(rnd.x * 41.7 + rnd.y * 19.3));

			float intensity = (bright - threshold) / (1.0 - threshold) * boost;
			float chosen = 0.6 + 0.4 * (select_hash - star_trail_pick) / (1.0 - star_trail_pick);
			float per_star = pow(hash11(rnd.x * 7.31 + rnd.y * 13.7), 0.9) * 0.5 + 0.5;
			float trail_factor = smoothstep(star_trail_threshold, star_trail_threshold + 0.15, bright);
			acc += (tint * star_trail_brightness * core_f + halo_tint * star_trail_glow * halo_f * 0.8)
				* along * intensity * chosen * per_star * trail_factor;
		}
	}
	return acc * trail_active;
}

vec3 sky_cubemap(vec3 dir, vec3 sun_n) {
	vec3 col = sky_gradient_phased(dir.y) * zenith_boost * mix(1.0, night_darkness, sky_night_strength);
	col += horizon_bands(dir) * 0.6;
	float sun_up = smoothstep(-0.15, 0.10, sky_sun_dir.y) * (1.0 - sky_night_strength);
	float ang = 1.0 - dot(dir, sun_n);
	col += sun_color_outer * exp(-ang * ang / (sun_bloom_size * sun_bloom_size * 0.5)) * sun_bloom_strength * sun_up * sky_sun_color.rgb;
	float moon_up = sky_night_strength * smoothstep(-0.20, 0.15, sky_moon_dir.y);
	float mang = 1.0 - dot(dir, normalize(sky_moon_dir + vec3(0.0001)));
	col += moon_reflection_color * exp(-mang * mang / (moon_bloom_size * moon_bloom_size * 0.5)) * moon_bloom_strength * moon_up * moon_reflection_strength;
	return col;
}

float sky_noise2(vec3 p) {
	return value_noise_3d(p) * 0.65 + value_noise_3d(p * 2.13 + 17.0) * 0.35;
}

vec2 sky_dome_uv(vec3 dir) {
	return dir.xz / max(dir.y + 0.12, 0.08);
}

vec3 sky_atmosphere(vec3 dir, vec3 sun_n, vec3 col) {
	if (!atmosphere_enabled) {
		return col;
	}
	float sun_y = sky_sun_dir.y;
	float day = 1.0 - sky_night_strength;
	vec3 flat_dir = normalize(vec3(dir.x, 0.0, dir.z) + vec3(0.0001));
	vec3 anti = normalize(vec3(-sun_n.x, 0.0, -sun_n.z) + vec3(0.0001));

	float twilight = smoothstep(-0.30, -0.02, sun_y) * (1.0 - smoothstep(0.04, 0.22, sun_y));
	float anti_w = pow(max(dot(flat_dir, anti), 0.0) * 0.5 + 0.5, 2.5);
	if (twilight > 0.001) {
		float shadow_top = clamp(-sun_y * 1.1, 0.0, 0.28);
		float shadow = (1.0 - smoothstep(shadow_top - 0.035, shadow_top + 0.035, dir.y))
			* smoothstep(-0.25, 0.0, dir.y);
		col = mix(col, col * earth_shadow_color, shadow * anti_w * twilight * earth_shadow_strength);
		float belt_y = shadow_top + 0.06;
		float belt = exp(-pow((dir.y - belt_y) / 0.075, 2.0));
		col += belt_of_venus_color * belt * anti_w * twilight * belt_of_venus_strength;
	}

	float sun_d = max(dot(dir, sun_n), 0.0);
	float near_horizon = 1.0 - smoothstep(0.0, 0.45, max(dir.y, 0.0));
	col += sky_sun_color.rgb * sun_haze_color * pow(sun_d, 6.0) * near_horizon
		* smoothstep(-0.12, 0.05, sun_y) * day * sun_haze_strength;

	float sun_ang = acos(clamp(dot(dir, sun_n), -1.0, 1.0));
	float ring = (sun_ang - 0.384) / 0.022;
	vec3 ring_col = mix(vec3(1.0, 0.75, 0.65), vec3(0.75, 0.85, 1.05), clamp(ring * 0.5 + 0.5, 0.0, 1.0));
	col += ring_col * exp(-ring * ring) * smoothstep(0.05, 0.25, sun_y) * day * sun_halo22_strength;

	if (cirrus_strength > 0.001 && dir.y > 0.02) {
		vec2 uv = sky_dome_uv(dir) * cirrus_scale;
		float wa = cirrus_wind_degrees * PI / 180.0;
		mat2 rot = mat2(vec2(cos(wa), sin(wa)), vec2(-sin(wa), cos(wa)));
		uv = rot * uv;
		float t = TIME * cirrus_speed;
		float n = sky_noise2(vec3(uv.x * 0.35 + t, uv.y * 2.6, 3.0));
		float wisps = smoothstep(0.52, 0.85, n) * sky_noise2(vec3(uv * 1.7 + t * 1.3, 9.0));
		float height = smoothstep(0.02, 0.25, dir.y) * (1.0 - smoothstep(0.7, 1.0, dir.y));
		vec3 lit = mix(vec3(1.0), sky_sun_color.rgb * vec3(1.15, 0.9, 1.0), twilight);
		vec3 tint = mix(cirrus_night_color, lit, smoothstep(-0.2, 0.05, sun_y));
		col = mix(col, col + tint * 0.55, wisps * height * cirrus_strength);
	}

	float breath = value_noise_3d(dir * 1.3 + vec3(TIME * 0.006, TIME * 0.004, 0.0));
	col *= 1.0 + (breath - 0.5) * breathing_strength;
	return col;
}

vec3 sky_night_veils(vec3 dir, vec3 sky_dir, float milky_mask) {
	if (!night_veils_enabled) {
		return vec3(0.0);
	}
	vec3 col = vec3(0.0);
	float y = max(dir.y, 0.0);

	float glow_band = exp(-pow((y - 0.09) / 0.07, 2.0));
	float glow_n = sky_noise2(vec3(atan(dir.z, dir.x) * 2.0, y * 6.0, TIME * 0.01));
	col += mix(airglow_color_a, airglow_color_b, glow_n) * glow_band * (0.6 + glow_n * 0.6) * airglow_strength;

	float sun_y = sky_sun_dir.y;
	float zod_time = smoothstep(-0.45, -0.18, sun_y) * (1.0 - smoothstep(-0.12, 0.0, sun_y));
	if (zod_time > 0.001) {
		vec3 sun_flat = normalize(vec3(sky_sun_dir.x, 0.0, sky_sun_dir.z) + vec3(0.0001));
		vec3 cone_axis = normalize(sun_flat + vec3(0.0, 0.55, 0.0));
		float cone = pow(max(dot(dir, cone_axis), 0.0), 7.0) * smoothstep(0.0, 0.12, dir.y);
		col += zodiacal_color * cone * zod_time * zodiacal_strength;
	}

	if (milky_mask > 0.001) {
		float neb = sky_noise2(sky_dir * 4.5 + vec3(5.0));
		float neb2 = sky_noise2(sky_dir * 9.0 + vec3(11.0));
		vec3 neb_col = mix(nebula_color_a, nebula_color_b, neb2);
		col += neb_col * smoothstep(0.55, 0.85, neb) * milky_mask * nebula_strength;
		float lane = smoothstep(0.35, 0.7, sky_noise2(sky_dir * 6.0 + vec3(23.0)));
		col -= vec3(0.10, 0.07, 0.14) * lane * milky_mask * dust_lane_strength;
	}

	vec3 moon_n = normalize(sky_moon_dir + vec3(0.0001));
	float moon_ang = acos(clamp(dot(dir, moon_n), -1.0, 1.0));
	float mr = (moon_ang - 0.384) / 0.03;
	col += moon_halo22_color * exp(-mr * mr) * smoothstep(-0.05, 0.2, sky_moon_dir.y) * moon_halo22_strength;

	float deep = clamp(sky_deep_night_weight, 0.0, 1.0);
	if (aurora_strength > 0.001 && deep > 0.001 && dir.y > 0.0) {
		vec3 pole = -star_axis();
		vec3 pole_flat = normalize(vec3(pole.x, 0.0, pole.z) + vec3(0.0001));
		vec3 flat_dir = normalize(vec3(dir.x, 0.0, dir.z) + vec3(0.0001));
		float toward = smoothstep(-0.2, 0.6, dot(flat_dir, pole_flat));
		float side = dot(flat_dir, cross(pole_flat, vec3(0.0, 1.0, 0.0)));
		float t = TIME * aurora_speed;
		float curtain_y = 0.12 + 0.08 * sky_noise2(vec3(side * 2.5 + t, t * 0.5, 1.0));
		float h = (y - curtain_y) / 0.28;
		float body = smoothstep(-0.35, 0.2, h) * (1.0 - smoothstep(0.25, 1.0, h));
		float rays = value_noise_3d(vec3(side * 38.0, t * 1.7, 4.0));
		rays = mix(0.55, 1.0, rays) * (0.7 + 0.3 * sky_noise2(vec3(side * 6.0 - t, 2.0, 7.0)));
		vec3 a_col = mix(aurora_color_low, aurora_color_high, clamp(h, 0.0, 1.0));
		col += a_col * body * rays * toward * deep * aurora_strength;
	}
	return col;
}

vec3 phase_mix(vec3 day_c, vec3 twilight_c, vec3 night_c) {
	vec4 w = sky_phase_weights;
	return day_c * w.y + twilight_c * (w.x + w.z) + night_c * w.w;
}

vec3 sky_horizon_haze(vec3 dir, vec3 col) {
	if (haze_strength <= 0.001) {
		return col;
	}
	float y = max(dir.y, 0.0);
	float haze = exp(-y / max(haze_height, 0.01)) * smoothstep(-0.2, 0.0, dir.y);
	vec3 haze_col = phase_mix(haze_color_day, haze_color_twilight, haze_color_night);
	return mix(col, haze_col, clamp(haze * haze_strength, 0.0, 1.0));
}

vec4 cloud_field(float az, float y, float cells, float top, float seed) {
	float cell_w = 2.0 * PI / cells;
	float ci = floor(az / cell_w);
	float f = 0.0;
	vec3 n = vec3(0.0);
	for (int dc = -2; dc <= 2; dc++) {
		float c = mod(ci + float(dc), cells);
		vec2 h = hash22(vec2(c, seed));
		if (h.y < cloud_bank_gaps) {
			continue;
		}
		float size = mix(0.5, 1.0, h.x) * top;
		float tall = mix(0.3, 0.55, hash11(c * 3.1 + seed));
		for (int k = 0; k < 6; k++) {
			float fk = float(k);
			vec2 r = hash22(vec2(c * 6.0 + fk, seed + 9.0));
			float row = floor(fk / 3.0 + 0.01) + step(5.0, fk);
			float radius = size * mix(0.62, 0.4, row * 0.5) * mix(0.8, 1.15, r.x);
			float spread = mix(1.5, 0.7, row * 0.5);
			float cx = (c + 0.5 + (r.y - 0.5) * spread) * cell_w;
			float cy = -0.04 + row * size * tall + radius * 0.3;
			float dx = mod(az - cx + PI, 2.0 * PI) - PI;
			vec2 d = vec2(dx * 0.7, y - cy) / radius;
			float q = dot(d, d);
			float g = exp(-q * 1.6);
			f += g;
			n += g * vec3(d, sqrt(max(1.0 - q * 0.5, 0.15)));
		}
	}
	return vec4(f, n);
}

vec3 cloud_layer(vec3 dir, float cells, float top, float seed, vec2 light_dir, float t) {
	float az = atan(dir.z, dir.x) + t;
	float y = dir.y;
	if (y < -0.04 - 2.2 * top) {
		float inner_sea = (sky_noise2(dir * 9.0 + seed * 2.0) - 0.5) * 0.3;
		return vec3(1.0, clamp(0.5 + inner_sea, 0.0, 1.0), 0.0);
	}
	vec4 fn = cloud_field(az, y, cells, top, seed);
	float lobes = 1.0 - abs(sky_noise2(dir * 11.0 + seed) * 2.0 - 1.0);
	float bumps = (sky_noise2(dir * 26.0 + seed) - 0.5) * 0.1 + (lobes - 0.6) * 0.3 * (1.0 - smoothstep(0.5, 1.2, fn.x));
	float f = fn.x + bumps;
	float th = 0.5;
	float cover = smoothstep(th - cloud_bank_softness * 10.0, th + cloud_bank_softness * 10.0, f);
	float sea = 1.0 - smoothstep(-0.07, 0.0, y);
	cover = max(cover, sea);
	if (cover <= 0.001) {
		return vec3(0.0);
	}
	vec3 n = normalize(fn.yzw + vec3(0.0, 0.0, 0.0001));
	float lit = dot(n, normalize(vec3(light_dir, 0.7)));
	float inner = (sky_noise2(dir * 9.0 + seed * 2.0) - 0.5) * 0.3;
	float light = smoothstep(-0.15, 0.35, lit + inner);
	light = mix(light, smoothstep(0.4, 0.48, light), cloud_cel);
	light *= mix(0.3, 1.0, smoothstep(-0.01, top * 0.45, y + inner * 0.05));
	light = mix(light, 0.5 + inner, sea * (1.0 - smoothstep(th, th + 0.4, f)));
	float edge = 1.0 - smoothstep(th, th + 0.35, f);
	return vec3(cover, clamp(light, 0.0, 1.0), edge * (1.0 - sea));
}

vec4 sky_cloud_banks(vec3 dir, vec3 sun_n, vec3 col) {
	if (cloud_bank_strength <= 0.001 || dir.y > cloud_bank_top * 1.4) {
		return vec4(col, 1.0);
	}
	vec3 flat_dir = normalize(vec3(dir.x, 0.0, dir.z) + vec3(0.0001));
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), flat_dir));
	vec3 sun_flat = normalize(vec3(sun_n.x, 0.0, sun_n.z) + vec3(0.0001));
	vec2 light_dir = vec2(-dot(sun_flat, right) * 0.8, 1.0 + max(sun_n.y, 0.0) * 0.4);
	float backlit = pow(max(dot(dir, sun_n), 0.0), 5.0) * (1.0 - sky_night_strength);
	float t = TIME * cloud_bank_speed;

	vec3 lit_col = phase_mix(cloud_lit_day, cloud_lit_twilight, cloud_lit_night);
	vec3 shade_col = phase_mix(cloud_shade_day, cloud_shade_twilight, cloud_shade_night);
	vec3 haze_col = phase_mix(haze_color_day, haze_color_twilight, haze_color_night);

	vec3 far_l = cloud_layer(dir, cloud_bank_cells * 1.7, cloud_bank_top * 0.5, 41.0, light_dir, t * 0.6);
	vec3 far_c = mix(mix(shade_col, lit_col, far_l.y), haze_col, 0.5);
	far_c += sky_sun_color.rgb * backlit * far_l.z * 0.8;
	float far_a = far_l.x * cloud_bank_strength;
	col = mix(col, far_c, far_a);

	vec3 near_l = cloud_layer(dir, cloud_bank_cells, cloud_bank_top, 7.0, light_dir, t);
	vec3 near_c = mix(shade_col, lit_col, near_l.y);
	near_c += sky_sun_color.rgb * vec3(1.0, 0.9, 0.8) * backlit * near_l.z * 1.4;
	near_c += cloud_night_glow * sky_night_strength * near_l.y * 0.3;
	near_c += cloud_rim_night * sky_night_strength * smoothstep(0.35, 0.9, near_l.z) * cloud_rim_night_strength;
	near_c = mix(near_c, haze_col, 0.12 * (1.0 - smoothstep(0.0, 0.1, dir.y)));
	float near_a = near_l.x * cloud_bank_strength;
	col = mix(col, near_c, near_a);

	float covered = 1.0 - (1.0 - far_a) * (1.0 - near_a);
	return vec4(col, 1.0 - covered);
}

float sky_pack_alpha(float visible, float milky) {
	return floor(clamp(visible, 0.0, 1.0) * 15.0 + 0.5) / 16.0 + clamp(milky, 0.0, 0.999) / 16.0;
}

void sky_unpack_alpha(float a, out float visible, out float milky) {
	float q = floor(a * 16.0 + 0.0001);
	visible = q / 15.0;
	milky = clamp(a * 16.0 - q, 0.0, 1.0);
}

vec3 sky_brush_strokes(vec3 dir, vec3 col) {
	if (brush_strokes_strength <= 0.001) {
		return col;
	}
	vec3 flat_dir = normalize(vec3(dir.x, 0.0, dir.z) + vec3(0.0001));
	float stroke = value_noise_3d(vec3(flat_dir.x * brush_strokes_scale, dir.y * brush_strokes_scale * 9.0, flat_dir.z * brush_strokes_scale));
	float fine = value_noise_3d(vec3(flat_dir.x * brush_strokes_scale * 3.0, dir.y * brush_strokes_scale * 30.0, flat_dir.z * brush_strokes_scale * 3.0) + 31.0);
	float s = (stroke - 0.5) * 0.7 + (fine - 0.5) * 0.3;
	return col * (1.0 + s * brush_strokes_strength * 2.0);
}

vec3 star_dust(vec3 dir) {
	if (star_dust_strength <= 0.001) {
		return vec3(0.0);
	}
	vec3 axis = star_axis();
	vec3 b1;
	vec3 b2;
	polar_basis(axis, b1, b2);
	float h = PI / max(star_density * star_dust_density, 1.0);
	float lat = acos(clamp(dot(dir, axis), -1.0, 1.0));
	float lon = mod(atan(dot(dir, b2), dot(dir, b1)) - current_trail_angle(), 2.0 * PI);
	float row = floor(lat / h);
	float ncols = max(3.0, floor(2.0 * PI * sin((row + 0.5) * h) / h));
	float col_i = floor(lon / (2.0 * PI) * ncols);
	vec2 cell = vec2(col_i, row) + 503.0;
	vec2 rnd = hash22(cell);
	float b = hash21(cell + 7.0);
	if (b < 0.55) {
		return vec3(0.0);
	}
	vec2 p = vec2((fract(lon / (2.0 * PI) * ncols) - 0.5 - (rnd.x - 0.5) * 0.7),
					(fract(lat / h) - 0.5 - (rnd.y - 0.5) * 0.7));
	float dot_v = exp(-dot(p, p) / 0.012);
	float twinkle = 0.6 + 0.4 * sin(TIME * 1.7 + rnd.x * 40.0);
	vec3 tint = mix(star_dust_tint_b, star_dust_tint_a, step(0.6, rnd.y));
	return tint * dot_v * twinkle * (b - 0.55) * 2.2 * star_dust_strength;
}

vec3 npr_night_mottle(vec3 dir, vec3 col) {
	float k = npr_mottle_strength * sky_night_strength;
	if (k <= 0.001) {
		return col;
	}
	vec3 p = dir * npr_mottle_scale + vec3(TIME * 0.003, 0.0, 0.0);
	float n = value_noise_3d(p) * 0.6 + value_noise_3d(p * 2.3 + 11.0) * 0.3 + value_noise_3d(p * 5.1 + 23.0) * 0.1;
	float dark = smoothstep(0.5, 0.68, n);
	float light = 1.0 - smoothstep(0.3, 0.42, n);
	col = mix(col, col * npr_mottle_dark, dark * k);
	return mix(col, col * npr_mottle_light, light * k * 0.6);
}

float cumulus_shape(vec2 uv) {
	vec2 ci = floor(uv);
	float f = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = ci + vec2(float(x), float(y));
			vec2 h = hash22(c + 31.7);
			if (h.x > cumulus_coverage) {
				continue;
			}
			vec2 center = c + 0.5 + (hash22(c + 7.3) - 0.5) * 0.4;
			float size = mix(0.22, 0.42, h.y);
			for (int k = 0; k < 9; k++) {
				vec2 r = hash22(c * 9.1 + float(k) * 1.37);
				vec2 o = (r - 0.5) * vec2(2.4, 1.6) * size;
				float rad = size * mix(0.28, 0.6, fract(r.x * 7.3 + r.y));
				vec2 d = (uv - center - o) / rad;
				f += exp(-dot(d, d) * 1.8);
			}
		}
	}
	return f - 0.5;
}

vec4 sky_cumulus(vec3 dir, vec3 sun_n, vec3 col) {
	if (!cumulus_enabled || cumulus_strength <= 0.001 || dir.y <= 0.01) {
		return vec4(col, 0.0);
	}
	vec2 uv = dir.xz / (dir.y + cumulus_curve) * cumulus_scale;
	uv += cumulus_seed + cumulus_wind * TIME * cumulus_speed;
	float d_lo = cumulus_shape(uv);
	float billow = 1.0 - abs(value_noise_3d(vec3(uv * 6.0, 19.0)) * 2.0 - 1.0);
	float brush = value_noise_3d(vec3(uv * vec2(22.0, 14.0), 23.0));
	float d = d_lo + (billow - 0.55) * cumulus_detail * 0.3 + (brush - 0.5) * cumulus_detail * 0.15;
	float cover = smoothstep(0.0, cumulus_softness, d) * smoothstep(0.015, 0.22, dir.y);
	if (cover <= 0.001) {
		return vec4(col, 0.0);
	}

	vec2 radial = dir.xz / max(length(dir.xz), 0.001);
	vec2 up = -radial * 0.22 * smoothstep(0.03, 0.4, length(dir.xz));
	float d_up = cumulus_shape(uv + up);
	float d_sun = cumulus_shape(uv + sun_n.xz * 0.2);
	float top = 1.0 - smoothstep(-0.06, 0.18, d_up);
	float sunlit = 1.0 - smoothstep(-0.04, 0.14, d_sun - d_lo);
	float thick = smoothstep(0.05, 0.4, d_lo);
	float light = clamp(0.3 + top * 0.6 + sunlit * 0.35 - thick * cumulus_shade * 0.3, 0.0, 1.0);
	light = mix(light, smoothstep(0.4, 0.5, light), cumulus_cel);

	vec3 lit_col = phase_mix(cumulus_lit_day, cloud_lit_twilight, cloud_lit_night);
	vec3 shade_col = phase_mix(cumulus_shade_day, cloud_shade_twilight, cloud_shade_night);
	vec3 haze_col = phase_mix(haze_color_day, haze_color_twilight, haze_color_night);
	vec3 c = mix(shade_col, lit_col, light);
	float rim = 1.0 - smoothstep(0.0, 0.16, d);
	c = mix(c, lit_col * 1.08, rim * top * cumulus_top_rim * (1.0 - sky_night_strength));
	float toward = pow(max(dot(dir, sun_n), 0.0), 6.0) * (1.0 - sky_night_strength);
	c += sky_sun_color.rgb * toward * rim * cumulus_silver;
	c += cloud_rim_night * sky_night_strength * rim * cloud_rim_night_strength * 0.8;
	c = mix(c, haze_col, (1.0 - smoothstep(0.04, 0.45, dir.y)) * 0.5);
	float a = cover * cumulus_strength;
	return vec4(mix(col, c, a), a);
}

vec4 sky_soft_layers(vec3 dir, vec3 sun_n) {
	float y_signed = dir.y;
	float y = max(y_signed, 0.0);
	vec3 col = painterly_sky(dir, y_signed) * zenith_boost;

	if (y_signed > 0.0
		&& length(sky_top_color.rgb) > 0.01
		&& length(sky_horizon_color.rgb) > 0.01) {
		vec3 top_f = sky_top_color.rgb;
		vec3 hor_f = sky_horizon_color.rgb;
		vec3 mid_f = (length(sky_mid_color.rgb) < 0.01)
			? mix(top_f, hor_f, 0.5)
			: sky_mid_color.rgb;
		float curve = pow(y, mix(2.0, 0.4, horizon_softness));
		vec3 manager_col = curve < 0.5
			? mix(hor_f, mid_f, curve * 2.0)
			: mix(mid_f, top_f, (curve - 0.5) * 2.0);
		col = mix(col, manager_col, manager_influence);
	}

	col = brushwork(dir, col);
	col *= mix(1.0, night_darkness, sky_night_strength);
	col += horizon_bands(dir);

	if (light_reflection_enabled) {
		float sun_factor = (1.0 - sky_night_strength)
			* smoothstep(-0.20, 0.10, sky_sun_dir.y);
		float moon_factor = sky_night_strength
			* smoothstep(-0.20, 0.15, sky_moon_dir.y);
		float sun_d = max(0.0, dot(dir, sun_n));
		float moon_d = max(0.0, dot(dir, normalize(sky_moon_dir + vec3(0.0001))));
		float power = mix(0.5, 4.0, 1.0 / max(light_reflection_radius, 0.5));
		float sky_mask = smoothstep(-0.1, 0.4, dir.y);
		col += sun_reflection_color * pow(sun_d, power) * sun_factor
			* light_reflection_strength * sky_mask * mix(1.0, noon_glow_scale, sky_phase_weights.y);
		col += moon_reflection_color * pow(moon_d, moon_reflection_power) * moon_factor
			* moon_reflection_strength * sky_mask;
	}

	float sun_above = smoothstep(-0.15, 0.10, sky_sun_dir.y);
	float sun_below_glow = smoothstep(-0.25, -0.05, sky_sun_dir.y)
							* (1.0 - smoothstep(-0.05, 0.05, sky_sun_dir.y));
	float sun_visible = sun_above * (1.0 - sky_night_strength);
	float sun_glow_visible = (sun_above + sun_below_glow * 0.4) * (1.0 - sky_night_strength);
	if (sun_glow_visible > 0.001) {
		float ang = 1.0 - dot(dir, sun_n);
		float halo_mid = exp(-ang / (sun_halo_size * 0.5)) * 0.7;
		float halo_outer = exp(-ang * ang / (sun_halo_size * sun_halo_size * 1.5)) * 0.5;
		float bloom = exp(-ang * ang / (sun_bloom_size * sun_bloom_size * 0.5)) * sun_bloom_strength;
		vec3 sun_col = sun_color_mid * halo_mid + sun_color_outer * halo_outer
			+ mix(sun_color_outer, sun_color_mid, 0.4) * bloom;
		float noon_calm = mix(1.0, noon_glow_scale, sky_phase_weights.y);
		col += sun_col * sun_glow_visible * sky_sun_color.rgb * noon_calm;
		col += god_rays(dir, sun_n) * sun_visible * noon_calm * noon_calm;
	}

	col = sky_atmosphere(dir, sun_n, col);
	col = sky_horizon_haze(dir, col);

	col = npr_night_mottle(dir, col);

	float milky_mask = 0.0;
	if (sky_night_strength > 0.001 && dir.y > -0.05) {
		float night = sky_night_strength * smoothstep(-0.05, 0.15, dir.y);
		vec3 sky_dir = star_trails_enabled && star_clock_driven
			? rotate_around_axis(dir, star_axis(), -current_trail_angle()) : dir;
		MilkyResult mw = milky_way_proc(sky_dir);
		col += mw.color * mw.mask * milky_way_strength * night;
		col = max(col + sky_night_veils(dir, sky_dir, mw.mask) * night, vec3(0.0));
		milky_mask = mw.mask;
	}
	vec4 cumulus = sky_cumulus(dir, sun_n, col);
	vec4 clouds = sky_cloud_banks(dir, sun_n, cumulus.rgb);
	return vec4(clouds.rgb, sky_pack_alpha(clouds.a * (1.0 - cumulus.a), milky_mask));
}

vec3 sky_sharp_layers(vec3 dir, vec3 sun_n, float milky_mask) {
	vec3 col = vec3(0.0);
	float sun_above = smoothstep(-0.15, 0.10, sky_sun_dir.y);
	float sun_below_glow = smoothstep(-0.25, -0.05, sky_sun_dir.y)
							* (1.0 - smoothstep(-0.05, 0.05, sky_sun_dir.y));
	float sun_visible = sun_above * (1.0 - sky_night_strength);
	float sun_glow_visible = (sun_above + sun_below_glow * 0.4) * (1.0 - sky_night_strength);
	if (sun_glow_visible > 0.001) {
		float sun_pulse = 1.0 + sin(TIME * sun_pulse_speed) * sun_pulse_amount
						+ sin(TIME * sun_pulse_speed * 1.7 + 1.3) * sun_pulse_amount * 0.5;
		float ang = 1.0 - dot(dir, sun_n);
		float disc = smoothstep(sun_size, sun_size * 0.3, ang);
		float ring_inner = exp(-ang / (sun_size * 4.0));
		col += (sun_color_core * disc * 4.0 * sun_pulse * sun_visible
			+ sun_color_inner * ring_inner * 1.2 * sun_glow_visible) * sky_sun_color.rgb;
	}

	col += sparkle_layer(dir);

	if (sky_night_strength > 0.001 && dir.y > -0.05) {
		float night = sky_night_strength * smoothstep(-0.05, 0.15, dir.y);
		float moon_above = smoothstep(-0.20, 0.15, sky_moon_dir.y);
		col += moon_layer(dir) * moon_above * sky_night_strength;
		if (star_clock_driven) {
			col += polar_stars(dir, milky_mask) * night;
			col += polar_star_trails(dir, milky_mask) * night;
		} else {
			col += stylized_stars(dir, milky_mask) * night;
			col += evaluate_star_trails(dir, milky_mask) * night;
		}
		col += star_dust(dir) * night;
		col += shooting_stars(dir) * night;
		col += meteor_shower(dir) * night;
	}
	return col;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	vec3 sun_n = normalize(sky_sun_dir + vec3(0.0001));

	if (AT_CUBEMAP_PASS) {
		COLOR = sky_cubemap(dir, sun_n);
	} else if (AT_HALF_RES_PASS) {
		vec4 soft = sky_soft_layers(dir, sun_n);
		COLOR = soft.rgb;
		ALPHA = soft.a;
	} else {
		float visible;
		float milky;
		sky_unpack_alpha(HALF_RES_COLOR.a, visible, milky);
		vec3 col = sky_brush_strokes(dir, painterly_detail(dir, HALF_RES_COLOR.rgb));
		col += sky_sharp_layers(dir, sun_n, milky) * visible;
		COLOR = col;
	}
}
