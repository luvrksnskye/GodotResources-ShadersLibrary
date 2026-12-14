# Sky Dynamic

A painterly sky for a full day cycle: five color sets (dawn, noon, dusk, night, deep night) blended by phase weights, painterly bands and brushwork, a sun and a moon with halos and phases, god rays, horizon bands, sparkles, a milky way, stars with cross glints and trails, comets and a meteor shower, auroras, airglow, cirrus, cumulus and cloud banks.

| | |
|---|---|
| Type | `sky` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `sky_dynamic.gdshader` | The shader. |
| `sky_dynamic_demo.tscn` | Demo scene for `sky_dynamic.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `sky_dynamic.gdshader`.
3. Use it as the `sky_material` of a `Sky` in your `WorldEnvironment`.
4. `SkyTimeManager` from `addons/dreamers_sky` animates the day: add the sky material to its `materials` array. Without it, set `sky_phase_weights` (dawn, noon, dusk, night) and the sun and moon directions by hand.
5. `landscape_star_shower` raises the meteor density; the Landscape addon publishes it during its star shower.
6. Open `sky_dynamic_demo.tscn` to see it running.

## Parameters

<details>
<summary>291 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_mid_color` | `vec4` | `vec4(0.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_moon_dir` | `vec3` | `vec3(-0.4, -0.7, 0.6)` |  |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_deep_night_weight` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_star_trail_angle` | `float` | `0.0` |  |
| `sky_star_trail_active` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_star_axis` | `vec3` | `vec3(0.0, 0.53, 0.85)` |  |
| `sky_star_trail_arc` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_meteor_intensity` | `float` | `0.0` | 0.0 to 1.0 |
| `landscape_star_shower` | `float` | `0.0` | 0.0 to 1.0 |
| **Gradient** | | | |
| `horizon_softness` | `float` | `0.55` | 0.0 to 1.0 |
| `gradient_smoothness` | `float` | `1.4` | 0.5 to 3.0 |
| `zenith_boost` | `float` | `1.0` | 0.0 to 2.0 |
| `painterly_amount` | `float` | `0.55` | 0.0 to 1.0 |
| `painterly_bands` | `float` | `12.0` | 2.0 to 24.0 |
| `painterly_softness` | `float` | `0.6` | 0.05 to 1.0 |
| `painterly_warp` | `float` | `0.08` | 0.0 to 0.3 |
| `painterly_warp_scale` | `float` | `2.0` | 0.5 to 8.0 |
| `painterly_grain` | `float` | `0.04` | 0.0 to 0.15 |
| `painterly_grain_scale` | `float` | `80.0` | 20.0 to 200.0 |
| `brush_texture` | `sampler2D` |  | default white |
| `brush_texture_enabled` | `bool` | `false` |  |
| `brush_texture_strength` | `float` | `0.35` | 0.0 to 1.0 |
| `brush_texture_scale` | `float` | `4.0` | 0.5 to 16.0 |
| `brush_texture_mode` | `float` | `0.5` | 0.0 to 1.0 |
| `brush_texture_contrast` | `float` | `1.4` | 0.5 to 3.0 |
| `dawn_zenith` | `vec3` | `vec3(0.20, 0.28, 0.55)` | color |
| `dawn_upper` | `vec3` | `vec3(0.45, 0.45, 0.78)` | color |
| `dawn_mid` | `vec3` | `vec3(0.78, 0.62, 0.85)` | color |
| `dawn_lower` | `vec3` | `vec3(1.00, 0.70, 0.72)` | color |
| `dawn_horizon` | `vec3` | `vec3(1.00, 0.82, 0.78)` | color |
| `dawn_below_near` | `vec3` | `vec3(0.60, 0.50, 0.65)` | color |
| `dawn_below_far` | `vec3` | `vec3(0.20, 0.18, 0.35)` | color |
| `noon_zenith` | `vec3` | `vec3(0.22, 0.45, 0.85)` | color |
| `noon_upper` | `vec3` | `vec3(0.45, 0.62, 0.92)` | color |
| `noon_mid` | `vec3` | `vec3(0.70, 0.78, 0.98)` | color |
| `noon_lower` | `vec3` | `vec3(0.92, 0.85, 0.95)` | color |
| `noon_horizon` | `vec3` | `vec3(1.00, 0.90, 0.90)` | color |
| `noon_below_near` | `vec3` | `vec3(0.55, 0.65, 0.85)` | color |
| `noon_below_far` | `vec3` | `vec3(0.15, 0.25, 0.45)` | color |
| `dusk_zenith` | `vec3` | `vec3(0.18, 0.18, 0.45)` | color |
| `dusk_upper` | `vec3` | `vec3(0.42, 0.30, 0.65)` | color |
| `dusk_mid` | `vec3` | `vec3(0.80, 0.40, 0.70)` | color |
| `dusk_lower` | `vec3` | `vec3(1.00, 0.45, 0.55)` | color |
| `dusk_horizon` | `vec3` | `vec3(1.00, 0.62, 0.55)` | color |
| `dusk_below_near` | `vec3` | `vec3(0.55, 0.30, 0.50)` | color |
| `dusk_below_far` | `vec3` | `vec3(0.12, 0.08, 0.22)` | color |
| `night_zenith` | `vec3` | `vec3(0.04, 0.04, 0.12)` | color |
| `night_upper` | `vec3` | `vec3(0.10, 0.06, 0.28)` | color |
| `night_mid` | `vec3` | `vec3(0.32, 0.14, 0.55)` | color |
| `night_lower` | `vec3` | `vec3(0.65, 0.30, 0.72)` | color |
| `night_horizon` | `vec3` | `vec3(0.85, 0.45, 0.78)` | color |
| `night_below_near` | `vec3` | `vec3(0.20, 0.10, 0.30)` | color |
| `night_below_far` | `vec3` | `vec3(0.02, 0.02, 0.08)` | color |
| `deep_night_zenith` | `vec3` | `vec3(0.01, 0.02, 0.06)` | color |
| `deep_night_upper` | `vec3` | `vec3(0.02, 0.04, 0.14)` | color |
| `deep_night_mid` | `vec3` | `vec3(0.08, 0.18, 0.40)` | color |
| `deep_night_lower` | `vec3` | `vec3(0.20, 0.40, 0.70)` | color |
| `deep_night_horizon` | `vec3` | `vec3(0.45, 0.55, 0.85)` | color |
| `deep_night_below_near` | `vec3` | `vec3(0.10, 0.15, 0.30)` | color |
| `deep_night_below_far` | `vec3` | `vec3(0.01, 0.01, 0.05)` | color |
| `below_horizon_depth` | `float` | `0.6` | 0.1 to 1.0 |
| **Brushwork** | | | |
| `brushwork_enabled` | `bool` | `true` |  |
| `brushwork_strength` | `float` | `0.08` | 0.0 to 0.5 |
| `brushwork_scale_a` | `float` | `2.5` | 0.5 to 8.0 |
| `brushwork_scale_b` | `float` | `7.0` | 2.0 to 20.0 |
| `brushwork_drift` | `float` | `0.01` | 0.0 to 0.1 |
| **Sun** | | | |
| `sun_size` | `float` | `0.004` | 0.0005 to 0.05 |
| `sun_halo_size` | `float` | `0.18` | 0.01 to 0.6 |
| `sun_color_core` | `vec3` | `vec3(2.50, 2.30, 1.80)` | color |
| `sun_color_inner` | `vec3` | `vec3(1.80, 1.30, 0.70)` | color |
| `sun_color_mid` | `vec3` | `vec3(1.40, 0.70, 0.45)` | color |
| `sun_color_outer` | `vec3` | `vec3(1.00, 0.45, 0.55)` | color |
| `sun_bloom_size` | `float` | `0.45` | 0.0 to 1.0 |
| `sun_bloom_strength` | `float` | `0.7` | 0.0 to 2.0 |
| `sun_pulse_amount` | `float` | `0.08` | 0.0 to 0.3 |
| `sun_pulse_speed` | `float` | `1.2` | 0.0 to 4.0 |
| `light_reflection_enabled` | `bool` | `true` |  |
| `light_reflection_strength` | `float` | `0.55` | 0.0 to 1.5 |
| `light_reflection_radius` | `float` | `1.8` | 0.5 to 4.0 |
| `sun_reflection_color` | `vec3` | `vec3(1.00, 0.85, 0.70)` | color |
| `moon_reflection_color` | `vec3` | `vec3(0.55, 0.65, 1.00)` | color |
| `moon_reflection_strength` | `float` | `0.14` | 0.0 to 1.5 |
| `moon_reflection_power` | `float` | `9.0` | 0.5 to 32.0 |
| `night_darkness` | `float` | `0.5` | 0.1 to 1.0 |
| **GodRays** | | | |
| `god_rays_enabled` | `bool` | `true` |  |
| `god_rays_strength` | `float` | `0.4` | 0.0 to 2.0 |
| `god_rays_density` | `float` | `35.0` | 10.0 to 200.0 |
| `god_rays_falloff` | `float` | `2.5` | 1.0 to 16.0 |
| `god_rays_speed` | `float` | `0.03` | 0.0 to 1.0 |
| `god_rays_softness` | `float` | `0.7` | 0.0 to 1.0 |
| `god_rays_color_near` | `vec3` | `vec3(1.50, 1.20, 0.80)` | color |
| `god_rays_color_mid` | `vec3` | `vec3(1.20, 0.70, 0.60)` | color |
| `god_rays_color_far` | `vec3` | `vec3(0.85, 0.50, 0.85)` | color |
| `god_rays_variation` | `float` | `0.5` | 0.0 to 1.0 |
| **HorizonBands** | | | |
| `horizon_bands_enabled` | `bool` | `true` |  |
| `horizon_bands_strength` | `float` | `1.2` | 0.0 to 2.0 |
| `band_color_1` | `vec3` | `vec3(1.00, 0.50, 0.45)` | color |
| `band_color_2` | `vec3` | `vec3(1.00, 0.70, 0.60)` | color |
| `band_color_3` | `vec3` | `vec3(0.85, 0.55, 0.95)` | color |
| `band_color_4` | `vec3` | `vec3(0.45, 0.55, 1.00)` | color |
| `horizon_bands_height` | `float` | `0.30` | 0.05 to 0.6 |
| **Sparkle** | | | |
| `sparkle_enabled` | `bool` | `true` |  |
| `sparkle_density` | `float` | `280.0` | 50.0 to 600.0 |
| `sparkle_brightness` | `float` | `1.0` | 0.0 to 3.0 |
| `sparkle_size` | `float` | `0.005` | 0.001 to 0.02 |
| `sparkle_speed` | `float` | `2.0` | 0.5 to 6.0 |
| `sparkle_day_amount` | `float` | `0.6` | 0.0 to 2.0 |
| `sparkle_dusk_amount` | `float` | `1.2` | 0.0 to 2.0 |
| `sparkle_night_amount` | `float` | `0.0` | 0.0 to 2.0 |
| **Moon** | | | |
| `moon_tex` | `sampler2D` |  | default white |
| `moon_use_texture` | `bool` | `false` |  |
| `moon_size` | `float` | `0.025` | 0.005 to 0.08 |
| `moon_brightness` | `float` | `1.6` | 0.0 to 4.0 |
| `moon_color` | `vec3` | `vec3(0.95, 0.95, 1.05)` | color |
| `moon_glow` | `float` | `0.35` | 0.0 to 1.0 |
| `moon_phase` | `float` | `0.5` | 0.0 to 1.0 |
| `moon_phase_random` | `bool` | `true` |  |
| `moon_halo_inner` | `vec3` | `vec3(0.80, 0.90, 1.10)` | color |
| `moon_halo_mid` | `vec3` | `vec3(0.55, 0.70, 1.10)` | color |
| `moon_halo_outer` | `vec3` | `vec3(0.40, 0.45, 0.95)` | color |
| `moon_bloom_size` | `float` | `0.35` | 0.0 to 1.0 |
| `moon_bloom_strength` | `float` | `0.6` | 0.0 to 2.0 |
| `moon_pulse_amount` | `float` | `0.06` | 0.0 to 0.3 |
| `moon_pulse_speed` | `float` | `0.8` | 0.0 to 4.0 |
| **MilkyWay** | | | |
| `milky_way_enabled` | `bool` | `true` |  |
| `milky_way_strength` | `float` | `1.4` | 0.0 to 3.0 |
| `milky_way_color_a` | `vec3` | `vec3(0.20, 0.15, 0.55)` | color |
| `milky_way_color_b` | `vec3` | `vec3(0.65, 0.30, 0.95)` | color |
| `milky_way_color_c` | `vec3` | `vec3(1.00, 0.55, 0.85)` | color |
| `milky_way_core_color` | `vec3` | `vec3(1.20, 1.10, 1.00)` | color |
| `milky_way_band_width` | `float` | `0.40` | 0.05 to 0.8 |
| `milky_way_density` | `float` | `1.8` | 0.5 to 4.0 |
| `milky_way_drift_speed` | `float` | `0.015` | 0.0 to 0.2 |
| `milky_way_axis` | `vec3` | `vec3(0.4, 0.7, 0.6)` |  |
| **Stars** | | | |
| `star_density` | `float` | `220.0` | 20.0 to 400.0 |
| `star_brightness` | `float` | `2.2` | 0.0 to 4.0 |
| `star_size` | `float` | `0.014` | 0.001 to 0.05 |
| `star_twinkle_speed` | `float` | `2.5` | 0.0 to 8.0 |
| `star_color_variety` | `float` | `0.7` | 0.0 to 1.0 |
| `star_milky_boost` | `float` | `2.2` | 1.0 to 4.0 |
| `star_cross_chance` | `float` | `0.35` | 0.0 to 1.0 |
| `star_big_chance` | `float` | `0.08` | 0.0 to 0.5 |
| `star_cross_thickness` | `float` | `0.18` | 0.05 to 0.5 |
| `star_cross_length` | `float` | `3.5` | 1.0 to 8.0 |
| `star_sparks_amount` | `float` | `0.6` | 0.0 to 1.0 |
| `star_scintillation` | `float` | `1.0` | 0.0 to 2.0 |
| **StarTrails** | | | |
| `star_trails_enabled` | `bool` | `true` |  |
| `star_trail_axis` | `vec3` | `vec3(0.15, 0.95, 0.25)` |  |
| `star_clock_driven` | `bool` | `true` |  |
| `star_trail_pick` | `float` | `0.6` | 0.0 to 0.95 |
| `star_trail_max_cells` | `int` | `64` | 8 to 128 |
| `star_trail_speed` | `float` | `0.08` | 0.0 to 2.0 |
| `star_trail_length` | `float` | `2.2` | 0.5 to 6.0 |
| `star_trail_width` | `float` | `0.9` | 0.3 to 4.0 |
| `star_trail_brightness` | `float` | `2.4` | 0.0 to 6.0 |
| `star_trail_blend` | `float` | `0.65` | 0.0 to 1.0 |
| `star_trail_threshold` | `float` | `0.92` | 0.0 to 1.0 |
| `star_trail_saturation` | `float` | `0.15` | 0.0 to 1.0 |
| `star_trail_glow_color` | `vec3` | `vec3(0.45, 0.70, 1.20)` | color |
| `star_trail_glow_color_b` | `vec3` | `vec3(0.85, 0.55, 1.20)` | color |
| `star_trail_glow` | `float` | `1.0` | 0.0 to 3.0 |
| `star_trail_glow_width` | `float` | `2.5` | 1.0 to 8.0 |
| `star_trail_speed_var` | `float` | `0.6` | 0.0 to 1.0 |
| `star_trail_self_speed` | `float` | `1.4` | 0.0 to 4.0 |
| `star_trails_preview` | `bool` | `false` |  |
| `star_trails_preview_active` | `float` | `1.0` | 0.0 to 1.0 |
| **ShootingStars** | | | |
| `shooting_count` | `int` | `5` | 1 to 12 |
| `shooting_period` | `float` | `11.0` | 2.0 to 60.0 |
| `shooting_duration` | `float` | `1.8` | 0.2 to 4.0 |
| `shooting_brightness` | `float` | `3.0` | 0.0 to 6.0 |
| `comet_length` | `float` | `0.85` | 0.2 to 2.0 |
| `comet_travel` | `float` | `1.40` | 0.3 to 3.0 |
| `comet_width` | `float` | `0.025` | 0.005 to 0.1 |
| `comet_core_width` | `float` | `0.006` | 0.001 to 0.05 |
| `comet_halo_width` | `float` | `0.06` | 0.01 to 0.2 |
| `comet_head_glow` | `float` | `2.5` | 0.0 to 4.0 |
| `comet_tail_taper` | `float` | `1.6` | 0.5 to 4.0 |
| `comet_diagonal` | `float` | `0.30` | 0.0 to 1.0 |
| `comet_diagonal_var` | `float` | `0.10` | 0.0 to 0.5 |
| `comet_global_azimuth` | `float` | `200.0` | 0.0 to 360.0 |
| `comet_azimuth_variation` | `float` | `20.0` | 0.0 to 90.0 |
| `comet_spawn_spread` | `float` | `60.0` | 0.0 to 180.0 |
| `comet_core_color` | `vec3` | `vec3(2.50, 2.80, 3.00)` | color |
| `comet_body_color` | `vec3` | `vec3(0.55, 0.95, 1.30)` | color |
| `comet_body_deep` | `vec3` | `vec3(0.20, 0.45, 0.95)` | color |
| `comet_halo_inner` | `vec3` | `vec3(1.10, 0.70, 0.85)` | color |
| `comet_halo_mid` | `vec3` | `vec3(0.85, 0.55, 1.05)` | color |
| `comet_halo_outer` | `vec3` | `vec3(0.50, 0.40, 1.00)` | color |
| `comet_halo_strength` | `float` | `1.4` | 0.0 to 3.0 |
| `spark_count` | `int` | `10` | 0 to 24 |
| `spark_strength` | `float` | `0.7` | 0.0 to 2.0 |
| `spark_lifetime` | `float` | `0.8` | 0.1 to 2.0 |
| `spark_size` | `float` | `0.003` | 0.0005 to 0.02 |
| **MeteorShower** | | | |
| `meteor_radiant_azimuth` | `float` | `60.0` | 0.0 to 360.0 |
| `meteor_radiant_elevation` | `float` | `58.0` | 10.0 to 90.0 |
| `meteor_lanes` | `float` | `150.0` | 40.0 to 400.0 |
| `meteor_sporadic` | `float` | `0.012` | 0.0 to 0.2 |
| `meteor_density` | `float` | `0.32` | 0.0 to 1.0 |
| `meteor_slot` | `float` | `3.0` | 1.0 to 10.0 |
| `meteor_life` | `float` | `0.65` | 0.2 to 2.0 |
| `meteor_speed` | `float` | `1.15` | 0.2 to 4.0 |
| `meteor_length` | `float` | `0.2` | 0.02 to 0.6 |
| `meteor_width` | `float` | `0.0032` | 0.001 to 0.02 |
| `meteor_head_color` | `vec3` | `vec3(1.75, 1.8, 2.1)` | color |
| `meteor_tail_color` | `vec3` | `vec3(0.7, 0.55, 1.15)` | color |
| `meteor_brightness` | `float` | `1.3` | 0.0 to 4.0 |
| **Atmosphere** | | | |
| `atmosphere_enabled` | `bool` | `true` |  |
| `earth_shadow_color` | `vec3` | `vec3(0.55, 0.58, 0.85)` | color |
| `earth_shadow_strength` | `float` | `0.7` | 0.0 to 1.0 |
| `belt_of_venus_color` | `vec3` | `vec3(1.00, 0.62, 0.78)` | color |
| `belt_of_venus_strength` | `float` | `0.55` | 0.0 to 1.5 |
| `sun_haze_color` | `vec3` | `vec3(1.00, 0.85, 0.70)` | color |
| `sun_haze_strength` | `float` | `0.35` | 0.0 to 1.5 |
| `sun_halo22_strength` | `float` | `0.08` | 0.0 to 0.5 |
| `cirrus_strength` | `float` | `0.45` | 0.0 to 1.0 |
| `cirrus_scale` | `float` | `0.7` | 0.1 to 3.0 |
| `cirrus_speed` | `float` | `0.004` | 0.0 to 0.05 |
| `cirrus_wind_degrees` | `float` | `25.0` | -180.0 to 180.0 |
| `cirrus_night_color` | `vec3` | `vec3(0.30, 0.32, 0.55)` | color |
| `breathing_strength` | `float` | `0.08` | 0.0 to 0.3 |
| **NightVeils** | | | |
| `night_veils_enabled` | `bool` | `true` |  |
| `airglow_color_a` | `vec3` | `vec3(0.30, 0.70, 0.45)` | color |
| `airglow_color_b` | `vec3` | `vec3(0.60, 0.35, 0.90)` | color |
| `airglow_strength` | `float` | `0.18` | 0.0 to 1.0 |
| `zodiacal_color` | `vec3` | `vec3(0.95, 0.85, 1.00)` | color |
| `zodiacal_strength` | `float` | `0.22` | 0.0 to 1.0 |
| `nebula_color_a` | `vec3` | `vec3(1.00, 0.45, 0.75)` | color |
| `nebula_color_b` | `vec3` | `vec3(0.35, 0.75, 1.10)` | color |
| `nebula_strength` | `float` | `0.45` | 0.0 to 1.5 |
| `dust_lane_strength` | `float` | `0.8` | 0.0 to 2.0 |
| `moon_halo22_color` | `vec3` | `vec3(0.70, 0.80, 1.10)` | color |
| `moon_halo22_strength` | `float` | `0.10` | 0.0 to 0.5 |
| `aurora_strength` | `float` | `0.6` | 0.0 to 2.0 |
| `aurora_speed` | `float` | `0.05` | 0.0 to 0.5 |
| `aurora_color_low` | `vec3` | `vec3(0.35, 1.00, 0.80)` | color |
| `aurora_color_high` | `vec3` | `vec3(0.85, 0.45, 1.05)` | color |
| **Gouache** | | | |
| `haze_strength` | `float` | `0.3` | 0.0 to 1.0 |
| `noon_glow_scale` | `float` | `0.35` | 0.0 to 1.0 |
| `manager_influence` | `float` | `0.25` | 0.0 to 1.0 |
| `haze_height` | `float` | `0.07` | 0.02 to 0.5 |
| `haze_color_day` | `vec3` | `vec3(0.96, 0.97, 1.00)` | color |
| `haze_color_twilight` | `vec3` | `vec3(1.00, 0.86, 0.86)` | color |
| `haze_color_night` | `vec3` | `vec3(0.72, 0.52, 0.86)` | color |
| `cloud_bank_strength` | `float` | `0.9` | 0.0 to 1.0 |
| `cloud_bank_top` | `float` | `0.26` | 0.05 to 0.6 |
| `cloud_bank_cells` | `float` | `22.0` | 8.0 to 96.0 |
| `cloud_bank_gaps` | `float` | `0.35` | 0.0 to 0.9 |
| `cloud_bank_softness` | `float` | `0.006` | 0.001 to 0.05 |
| `cloud_bank_speed` | `float` | `0.002` | 0.0 to 0.05 |
| `cloud_lit_day` | `vec3` | `vec3(1.00, 1.00, 1.02)` | color |
| `cloud_shade_day` | `vec3` | `vec3(0.78, 0.80, 0.98)` | color |
| `cloud_lit_twilight` | `vec3` | `vec3(1.00, 0.82, 0.78)` | color |
| `cloud_shade_twilight` | `vec3` | `vec3(0.60, 0.46, 0.78)` | color |
| `cloud_lit_night` | `vec3` | `vec3(0.95, 0.68, 0.95)` | color |
| `cloud_shade_night` | `vec3` | `vec3(0.30, 0.24, 0.58)` | color |
| `cloud_night_glow` | `vec3` | `vec3(1.00, 0.70, 0.95)` | color |
| `cloud_rim_night` | `vec3` | `vec3(0.50, 0.85, 1.00)` | color |
| `cloud_rim_night_strength` | `float` | `1.0` | 0.0 to 2.0 |
| `cloud_cel` | `float` | `0.65` | 0.0 to 1.0 |
| `npr_mottle_strength` | `float` | `0.4` | 0.0 to 1.0 |
| `npr_mottle_scale` | `float` | `2.6` | 0.5 to 8.0 |
| `npr_mottle_dark` | `vec3` | `vec3(0.55, 0.62, 0.85)` | color |
| `npr_mottle_light` | `vec3` | `vec3(1.15, 1.25, 1.35)` | color |
| `star_dust_tint_a` | `vec3` | `vec3(1.00, 0.78, 0.95)` | color |
| `star_dust_tint_b` | `vec3` | `vec3(0.82, 0.90, 1.00)` | color |
| **Cumulus** | | | |
| `cumulus_enabled` | `bool` | `true` |  |
| `cumulus_strength` | `float` | `1.0` | 0.0 to 1.0 |
| `cumulus_coverage` | `float` | `0.62` | 0.0 to 1.0 |
| `cumulus_scale` | `float` | `1.3` | 0.2 to 12.0 |
| `cumulus_seed` | `vec2` | `vec2(13.7, 5.1)` |  |
| `cumulus_curve` | `float` | `0.4` | 0.02 to 1.0 |
| `cumulus_softness` | `float` | `0.05` | 0.005 to 0.3 |
| `cumulus_detail` | `float` | `0.8` | 0.0 to 1.0 |
| `cumulus_shade` | `float` | `0.7` | 0.0 to 1.0 |
| `cumulus_speed` | `float` | `0.006` | 0.0 to 0.1 |
| `cumulus_wind` | `vec2` | `vec2(1.0, 0.35)` |  |
| `cumulus_lit_day` | `vec3` | `vec3(1.00, 1.00, 1.00)` | color |
| `cumulus_shade_day` | `vec3` | `vec3(0.66, 0.74, 0.92)` | color |
| `cumulus_silver` | `float` | `1.2` | 0.0 to 3.0 |
| `cumulus_cel` | `float` | `0.3` | 0.0 to 1.0 |
| `cumulus_top_rim` | `float` | `0.35` | 0.0 to 1.0 |
| `brush_strokes_strength` | `float` | `0.045` | 0.0 to 0.2 |
| `brush_strokes_scale` | `float` | `14.0` | 1.0 to 60.0 |
| `star_dust_strength` | `float` | `0.9` | 0.0 to 2.0 |
| `star_dust_density` | `float` | `2.2` | 1.0 to 4.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
