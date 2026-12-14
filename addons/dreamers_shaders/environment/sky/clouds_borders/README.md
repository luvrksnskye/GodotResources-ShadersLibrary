# Clouds Borders

Big stylized clouds for the edges of a map: inflated, breathing cloud meshes with noise coverage, banded cel lighting from the sun, a silver lining, a moon tint at night and soft fades near the camera, at distance and where they touch geometry.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `clouds_borders.gdshader` | The shader. |
| `clouds_borders_demo.tscn` | Demo scene for `clouds_borders.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `clouds_borders.gdshader`.
3. Use it on large cloud meshes placed around the playable area. The noise and inflation settings are in world units, so tune `noise_scale` and `inflation_amount` to the size of your clouds.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `clouds_borders_demo.tscn` to see it running.

## Parameters

<details>
<summary>44 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| **Shape** | | | |
| `noise_scale` | `float` | `0.035` | 0.002 to 1.0 |
| `inflation_amount` | `float` | `8.0` | 0.0 to 60.0 |
| `puffiness` | `float` | `1.0` | 0.0 to 3.0 |
| `wind_direction` | `vec3` | `vec3(1.0, 0.0, 0.35)` |  |
| `wind_speed` | `float` | `0.05` | 0.0 to 3.0 |
| `shape_evolution_speed` | `float` | `0.02` | 0.0 to 1.0 |
| **Wave** | | | |
| `wave_amplitude` | `float` | `1.6` | 0.0 to 20.0 |
| `wave_scale` | `float` | `0.03` | 0.001 to 0.5 |
| `wave_speed` | `float` | `0.4` | 0.0 to 3.0 |
| `wave_direction` | `vec2` | `vec2(1.0, 0.6)` |  |
| `breathing_amount` | `float` | `0.5` | 0.0 to 10.0 |
| `breathing_speed` | `float` | `0.25` | 0.0 to 2.0 |
| **Silhouette** | | | |
| `coverage` | `float` | `0.55` | 0.0 to 1.0 |
| `edge_softness` | `float` | `0.14` | 0.005 to 0.6 |
| `softness` | `float` | `0.35` | 0.0 to 1.0 |
| `density_contrast` | `float` | `1.8` | 0.5 to 8.0 |
| `detail_strength` | `float` | `0.6` | 0.0 to 2.0 |
| **ToonColor** | | | |
| `light_color` | `vec4` | `vec4(1.0, 0.985, 0.945, 1.0)` | color |
| `mid_color` | `vec4` | `vec4(0.86, 0.9, 0.985, 1.0)` | color |
| `shadow_color` | `vec4` | `vec4(0.62, 0.66, 0.86, 1.0)` | color |
| `shadow_threshold` | `float` | `0.42` | 0.0 to 1.0 |
| `light_threshold` | `float` | `0.72` | 0.0 to 1.0 |
| `band_smoothness` | `float` | `0.06` | 0.001 to 0.35 |
| `sky_tint_amount` | `float` | `0.55` | 0.0 to 1.0 |
| **Lighting** | | | |
| `light_wrap` | `float` | `0.45` | 0.0 to 1.0 |
| `vertical_gradient` | `float` | `0.45` | 0.0 to 1.0 |
| `silver_lining_power` | `float` | `10.0` | 1.0 to 48.0 |
| `silver_lining_strength` | `float` | `1.8` | 0.0 to 6.0 |
| `rim_threshold` | `float` | `0.5` | 0.0 to 1.0 |
| `rim_power` | `float` | `2.6` | 0.5 to 8.0 |
| `rim_strength` | `float` | `0.55` | 0.0 to 2.0 |
| **Night** | | | |
| `moon_tint` | `vec4` | `vec4(0.46, 0.56, 0.86, 1.0)` | color |
| `night_darkening` | `float` | `0.55` | 0.0 to 1.0 |
| **Fade** | | | |
| `fade_near` | `float` | `8.0` | 0.0 to 200.0 |
| `fade_near_range` | `float` | `30.0` | 0.1 to 400.0 |
| `fade_far_start` | `float` | `900.0` | 0.0 to 20000.0 |
| `fade_far_end` | `float` | `2600.0` | 0.0 to 20000.0 |
| **Blend** | | | |
| `global_alpha` | `float` | `1.0` | 0.0 to 1.0 |
| `proximity_fade_distance` | `float` | `4.0` | 0.0 to 40.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
