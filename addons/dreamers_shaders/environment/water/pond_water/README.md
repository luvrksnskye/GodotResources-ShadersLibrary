# Pond Water

Stylized toon water for ponds and lakes: depth color with absorption, refraction, scrolling normal maps, fresnel and sky reflection, toon specular, shore foam, animated foam cells, ripples and splashes from characters, a warm hot-spring tint and a night glow.

| | |
|---|---|
| Type | `spatial` shader, Shader include |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `pond_water.gdshader` | The shader. |
| `anime_water.gdshaderinc` | Water functions the shader includes. |
| `pond_water.gd` | `PondWater` node: owns the material, sends ripples (`emit_ripple`), follows floating objects (`feed_floater`) and answers `contains_point` and `get_water_level`. |
| `pond_water_demo.tscn` | Demo scene for `pond_water.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `pond_water.gdshader`.
3. Use it on a flat mesh. It reads the screen and depth textures, so it draws in the transparent pass over a visible floor.
4. `PondWater` (`pond_water.gd`) is an optional helper node that owns the material and exposes the main settings.
5. `ripple_map` and `interaction_map` are optional; the Landscape addon fills them with its interaction fields.
6. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
7. Open `pond_water_demo.tscn` to see it running.

## Parameters

<details>
<summary>106 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_mid_color` | `vec4` | `vec4(0.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_moon_dir` | `vec3` | `vec3(-0.4, -0.7, 0.6)` |  |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| `splash_count` | `int` | `0` |  |
| `splash_a` | `vec4[MAX_SPLASHES]` |  |  |
| `splash_b` | `vec4[MAX_SPLASHES]` |  |  |
| **Interaction** | | | |
| `ripple_map` | `sampler2D` |  | default black |
| `ripple_rect` | `vec4` | `vec4(0.0)` |  |
| `interaction_map` | `sampler2D` |  | default black |
| `interaction_rect` | `vec4` | `vec4(0.0)` |  |
| **Anime Splash** | | | |
| `foam_light` | `vec4` | `vec4(0.82, 0.96, 1.0, 1.0)` | color |
| `foam_amount` | `float` | `1.0` | 0.0 to 1.0 |
| `foam_radius` | `float` | `2.4` |  |
| `foam_speed` | `float` | `2.8` |  |
| `foam_life` | `float` | `2.3` |  |
| `foam_cells` | `float` | `3.2` |  |
| `foam_line` | `float` | `0.09` |  |
| `foam_night` | `vec4` | `vec4(0.55, 0.95, 1.0, 1.0)` | color |
| `foam_night_b` | `vec4` | `vec4(0.85, 0.65, 1.0, 1.0)` | color |
| `foam_gold` | `float` | `0.55` | 0.0 to 1.0 |
| `foam_glow` | `float` | `1.4` | 0.0 to 4.0 |
| **color** | | | |
| `absorption_color` | `vec3` | `vec3(0.12, 0.36, 0.52)` | color |
| `shallow_color` | `vec3` | `vec3(0.62, 0.86, 0.88)` | color |
| `deep_color` | `vec3` | `vec3(0.06, 0.20, 0.36)` | color |
| `depth_distance` | `float` | `6.0` | 0.0 to 50.0 |
| `beers_law` | `float` | `3.0` | 0.0 to 20.0 |
| `sky_reactivity` | `float` | `0.55` | 0.0 to 1.0 |
| `night_darken` | `float` | `0.55` | 0.0 to 1.0 |
| `hotspring_tint` | `vec3` | `vec3(0.92, 0.70, 0.62)` | color |
| `warmth` | `float` | `0.0` | 0.0 to 1.0 |
| `ethereal_glow` | `float` | `0.07` | 0.0 to 0.5 |
| `shore_alpha` | `float` | `0.18` | 0.0 to 1.0 |
| `body_alpha` | `float` | `0.85` | 0.0 to 1.0 |
| **fresnel** | | | |
| `fresnel_radius` | `float` | `3.5` | 0.0 to 8.0 |
| `fresnel_color` | `vec3` | `vec3(0.70, 0.90, 1.0)` | color |
| `fresnel_tint` | `float` | `0.4` | 0.0 to 1.0 |
| `reflection_strength` | `float` | `0.5` | 0.0 to 1.0 |
| **pbr** | | | |
| `roughness` | `float` | `0.08` | 0.0 to 1.0 |
| `specular` | `float` | `0.5` | 0.0 to 1.0 |
| `specular_sharpness` | `float` | `200.0` | 8.0 to 512.0 |
| `specular_strength` | `float` | `1.1` | 0.0 to 4.0 |
| **normal map** | | | |
| `normal_map` | `sampler2D` |  | default black |
| `normal_map_scale` | `vec2` | `vec2(0.25)` |  |
| `scale_offset` | `float` | `0.5` | 0.1 to 2.0 |
| `scroll_speed` | `float` | `0.06` | 0.0 to 1.0 |
| `scroll_offset` | `vec2` | `vec2(0.1, -0.3)` |  |
| `flow_dir` | `vec2` | `vec2(1.0, 0.6)` |  |
| `normal_map_strength` | `float` | `2.0` | 0.0 to 6.0 |
| `refraction_strength` | `float` | `0.03` | 0.0 to 0.2 |
| **edge** | | | |
| `edge_color` | `vec3` | `vec3(1.0)` | color |
| `edge_thickness` | `float` | `0.4` | 0.0 to 2.0 |
| `edge_speed` | `float` | `0.3` | 0.0 to 1.0 |
| `edge_noise_scale` | `vec2` | `vec2(0.4)` |  |
| `edge_noise` | `sampler2D` |  | default black |
| `edge_ramp` | `sampler2D` |  | default white |
| `edge_strength` | `float` | `1.0` | 0.0 to 2.0 |
| **ripples** | | | |
| `ripple_count` | `int` | `0` |  |
| `ripple_a` | `vec4[MAX_RIPPLES]` |  |  |
| `ripple_b` | `vec4[MAX_RIPPLES]` |  |  |
| `foam_color` | `vec3` | `vec3(1.0)` | color |
| `wave_frequency` | `float` | `4.0` | 0.5 to 12.0 |
| `ring_band` | `float` | `0.7` | 0.1 to 3.0 |
| `ring_softness` | `float` | `0.18` | 0.0 to 0.6 |
| `distortion_strength` | `float` | `0.5` | 0.0 to 2.0 |
| `breakup_strength` | `float` | `0.8` | 0.0 to 1.5 |
| `foam_threshold` | `float` | `0.55` | 0.0 to 1.0 |
| **player waves** | | | |
| `sim_wave_height` | `float` | `0.0` | 0.0 to 2.0 |
| `sim_normal_strength` | `float` | `0.0` | 0.0 to 20.0 |
| `sim_foam` | `float` | `0.0` | 0.0 to 2.0 |
| `sim_wake_foam` | `float` | `0.0` | 0.0 to 2.0 |
| `moon_glint` | `float` | `0.0` | 0.0 to 2.0 |
| `anime_splash` | `float` | `0.0` | 0.0 to 1.0 |
| `night_glow_touch` | `float` | `0.0` | 0.0 to 4.0 |
| **surface noise** | | | |
| `noise_tex` | `sampler2D` |  | default black |
| `noise_scale` | `float` | `0.6` | 0.05 to 4.0 |
| `noise_speed` | `float` | `0.08` | 0.0 to 0.5 |
| **displacement** | | | |
| `displacement_strength` | `float` | `0.05` | 0.0 to 0.4 |
| `displacement_scale` | `float` | `0.35` | 0.05 to 2.0 |
| `displacement_speed` | `float` | `0.1` | 0.0 to 0.5 |
| **caustics** | | | |
| `caustics_tex` | `sampler2D` |  | default black |
| `caustics_color` | `vec3` | `vec3(0.80, 0.95, 1.0)` | color |
| `caustic_size` | `float` | `0.5` | 0.05 to 4.0 |
| `caustic_range` | `float` | `60.0` | 1.0 to 256.0 |
| `caustic_speed` | `float` | `0.05` | 0.0 to 0.5 |
| `caustic_strength` | `float` | `0.14` | 0.0 to 1.0 |
| `caustic_softness` | `float` | `2.5` | 1.0 to 6.0 |
| `surface_caustic_strength` | `float` | `0.22` | 0.0 to 1.0 |
| `surface_caustic_scale` | `float` | `0.7` | 0.05 to 4.0 |
| `surface_caustic_speed` | `float` | `0.07` | 0.0 to 0.5 |
| `surface_caustic_fresnel` | `float` | `0.5` | 0.0 to 1.0 |
| **iridescence** | | | |
| `irid_a` | `vec3` | `vec3(0.95, 0.78, 0.95)` | color |
| `irid_b` | `vec3` | `vec3(0.75, 0.85, 1.0)` | color |
| `irid_c` | `vec3` | `vec3(0.95, 0.95, 0.82)` | color |
| `irid_strength` | `float` | `0.28` | 0.0 to 1.0 |
| `irid_speed` | `float` | `0.02` | 0.0 to 0.5 |
| **ssr** | | | |
| `ssr_enabled` | `bool` | `false` |  |
| `ssr_mix_strength` | `float` | `0.65` | 0.0 to 1.0 |
| `ssr_travel` | `float` | `60.0` | 0.0 to 200.0 |
| `ssr_resolution_near` | `float` | `1.0` | 0.1 to 10.0 |
| `ssr_resolution_far` | `float` | `5.0` | 2.0 to 20.0 |
| `ssr_tolerance` | `float` | `1.0` | 0.0 to 2.0 |

</details>

### `pond_water.gd` exports

| Property | Type | Default | Notes |
|---|---|---|---|
| **Material** | | | |
| `water_material` | `ShaderMaterial` |  |  |
| **Impact Defaults** | | | |
| `default_impact_strength` | `float` | `1.0` |  |
| `default_impact_wavelength` | `float` | `0.5` |  |
| `default_impact_speed` | `float` | `2.4` |  |
| `default_impact_lifetime` | `float` | `2.2` |  |
| **Bounds** | | | |
| `surface_tolerance` | `float` | `0.6` |  |
| `bounds_margin` | `float` | `0.2` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
