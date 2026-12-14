# Space Sky

A painted space sky: a night-blue void graded by height, a soft glow toward the sun, two layers of space cloth, a galaxy band with a core and dust lanes, four layers of stars measured in pixels, shooting stars, a moon, and a planet below lit by the real sun with oceans, land, clouds, city lights, a twilight band and an atmosphere.

| | |
|---|---|
| Type | `sky` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `core/includes/` |

## Files

| File | What it is |
|---|---|
| `space_sky.gdshader` | The shader. |
| `space_sky_demo.tscn` | Demo scene for `space_sky.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `space_sky.gdshader`.
3. Use it as the `sky_material` of a `Sky`.
4. `orbit_turn` turns the stars, galaxy and cloth, and `ground_turn` the planet surface, so you can animate an orbit.
5. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
6. Open `space_sky_demo.tscn` to see it running.

## Parameters

<details>
<summary>65 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_mid_color` | `vec4` | `vec4(0.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_moon_dir` | `vec3` | `vec3(-0.4, -0.7, 0.6)` |  |
| `sky_meteor_intensity` | `float` | `0.0` | 0.0 to 1.0 |
| **Void** | | | |
| `grade_top` | `float` | `4.55` |  |
| `grade_span` | `float` | `31.68` |  |
| `px_per_rad` | `float` | `1832.64` |  |
| `sun_glow_tint` | `vec3` | `vec3(0.0356, 0.0802, 0.4342)` |  |
| `sun_glow` | `float` | `0.28` |  |
| `sun_falloff` | `float` | `1.43` |  |
| `cloth_amount` | `float` | `0.42` |  |
| `cloth_tint` | `vec3` | `vec3(0.0123, 0.0497, 0.3005)` |  |
| `cloth_glow` | `float` | `0.35` |  |
| **Galaxy** | | | |
| `galaxy_normal` | `vec3` | `vec3(0.17514, -0.97644, -0.12608)` |  |
| `galaxy_axis` | `vec3` | `vec3(-0.87213, -0.09444, -0.48008)` |  |
| `galaxy_amount` | `float` | `1.0` |  |
| `galaxy_tint` | `vec3` | `vec3(0.1022, 0.1714, 0.6445)` |  |
| `galaxy_core_tint` | `vec3` | `vec3(0.1946, 0.1329, 0.5647)` |  |
| `dust_amount` | `float` | `0.55` |  |
| **Stars** | | | |
| `star_amount` | `float` | `1.0` |  |
| `star_tint` | `vec3` | `vec3(0.7379, 0.807, 1.0)` |  |
| `star_lilac_tint` | `vec3` | `vec3(0.7913, 0.5776, 0.8714)` |  |
| `star_bright_tint` | `vec3` | `vec3(0.807, 0.855, 1.0)` |  |
| `glint_tint` | `vec3` | `vec3(0.855, 0.8879, 1.0)` |  |
| `glint_amount` | `float` | `0.7` |  |
| `speck_pink` | `vec3` | `vec3(0.8714, 0.4793, 0.7454)` |  |
| `speck_blue` | `vec3` | `vec3(0.5029, 0.6445, 1.0)` |  |
| `speck_amount` | `float` | `1.0` |  |
| **Meteors** | | | |
| `meteor_amount` | `float` | `1.0` |  |
| `meteor_tint` | `vec3` | `vec3(0.6795, 0.6584, 1.0)` |  |
| **Orbit** | | | |
| `orbit_turn` | `mat3` | `mat3(1.0)` |  |
| `ground_turn` | `mat3` | `mat3(1.0)` |  |
| **Planet** | | | |
| `planet_center` | `vec3` | `vec3(-12892.0, -67636.5, -16273.8)` |  |
| `planet_radius` | `float` | `60000.0` |  |
| `pattern_scale` | `float` | `14.1` |  |
| `light_curvature` | `float` | `1.7` |  |
| `terminator_drop` | `float` | `0.21` |  |
| `ocean_dark` | `vec3` | `vec3(0.0056, 0.016, 0.0908)` |  |
| `ocean_lit` | `vec3` | `vec3(0.016, 0.0513, 0.2705)` |  |
| `land_dark` | `vec3` | `vec3(0.016, 0.0296, 0.1441)` |  |
| `land_lit` | `vec3` | `vec3(0.0612, 0.0976, 0.2747)` |  |
| `cloud_shade` | `vec3` | `vec3(0.2122, 0.2918, 0.5776)` |  |
| `cloud_lit` | `vec3` | `vec3(0.937, 1.002, 1.15)` |  |
| `night_tint` | `vec3` | `vec3(0.0018, 0.004, 0.016)` |  |
| `night_cloud` | `vec3` | `vec3(0.004, 0.0103, 0.0545)` |  |
| `city_tint` | `vec3` | `vec3(1.16, 1.185, 1.8)` |  |
| `city_glow` | `vec3` | `vec3(0.0824, 0.0715, 0.3)` |  |
| `twilight_tint` | `vec3` | `vec3(0.036, 0.0256, 0.1444)` |  |
| `atm_lit` | `vec3` | `vec3(0.5952, 0.847, 1.5)` |  |
| `atm_dark` | `vec3` | `vec3(0.028, 0.0298, 0.235)` |  |
| `haze_tint` | `vec3` | `vec3(0.2747, 0.4452, 1.0)` |  |
| `land_amount` | `float` | `0.75` |  |
| `cloud_cover` | `float` | `0.5` |  |
| `cloud_speed` | `float` | `0.0004` |  |
| `city_amount` | `float` | `1.0` |  |
| `atmosphere` | `float` | `0.95` |  |
| `haze_height` | `float` | `541.0` |  |
| `haze_wide` | `float` | `2914.0` |  |
| **Moon** | | | |
| `moon_size` | `float` | `0.026` |  |
| `moon_lit` | `vec3` | `vec3(0.4621, 0.5395, 0.7084)` |  |
| `moon_dark` | `vec3` | `vec3(0.0103, 0.0152, 0.0545)` |  |
| `moon_amount` | `float` | `1.0` |  |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
