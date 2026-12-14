# Foliage Painterly

Painterly bushes and tree crowns made of leaf cards: the cards puff out along spherized normals so the whole crown is shaded as one soft ball, lit in a few soft bands with a tinted shadow, painted noise, a fresnel rim, optional bioluminescence at night and wind.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `foliage_painterly.gdshader` | The shader. |
| `foliage_painterly_demo.tscn` | Demo scene for `foliage_painterly.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `foliage_painterly.gdshader`.
3. Use it on a mesh of leaf cards (many quads) and assign a leaf mask to `foliage_texture`.
4. `spherize` and `sphere_depth` control how round the crown reads.
5. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
6. Open `foliage_painterly_demo.tscn` to see it running.

## Parameters

<details>
<summary>45 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_moon_dir` | `vec3` | `vec3(-0.4, -0.7, 0.6)` |  |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| **Texture** | | | |
| `foliage_texture` | `sampler2D` |  | color |
| `texture_scale` | `vec2` | `vec2(1.0, 1.0)` |  |
| `alpha_threshold` | `float` | `0.1` | 0.0 to 1.0 |
| `mask_channel` | `int` | `1` | 0 to 3 |
| `texture_shading` | `float` | `0.0` | 0.0 to 1.0 |
| **Base Color** | | | |
| `foliage_colour` | `vec3` | `vec3(0.13, 0.33, 0.25)` | color |
| `foliage_colour_shadow` | `vec3` | `vec3(0.05, 0.15, 0.15)` | color |
| `color_strength` | `float` | `1.0` | 0.0 to 2.0 |
| `saturation` | `float` | `1.05` | 0.0 to 2.0 |
| **Volume Fluff** | | | |
| `spherize` | `float` | `0.75` | 0.0 to 1.0 |
| `sphere_depth` | `float` | `1.0` | 0.1 to 2.0 |
| `puff_amount` | `float` | `0.08` | 0.0 to 0.5 |
| `base_occlusion` | `float` | `0.45` | 0.0 to 1.0 |
| `height_gradient_flip` | `bool` | `false` |  |
| **Painterly Lighting** | | | |
| `sun_wrap` | `float` | `0.6` | 0.0 to 1.0 |
| `light_bands` | `float` | `3.0` | 1.0 to 8.0 |
| `band_softness` | `float` | `0.4` | 0.0 to 1.0 |
| `shadow_tint` | `vec3` | `vec3(0.45, 0.55, 0.8)` | color |
| `shadow_tint_strength` | `float` | `0.3` | 0.0 to 1.0 |
| `paint_noise_scale` | `float` | `14.0` | 0.0 to 60.0 |
| `paint_noise_strength` | `float` | `0.12` | 0.0 to 0.5 |
| **Sky Reaction** | | | |
| `environment_influence` | `float` | `1.0` | 0.0 to 1.0 |
| `horizon_bias` | `float` | `0.5` | 0.0 to 1.0 |
| `ambient_desaturate` | `float` | `0.35` | 0.0 to 1.0 |
| `ambient_energy_day` | `float` | `1.0` | 0.0 to 2.0 |
| `ambient_energy_night` | `float` | `0.4` | 0.0 to 2.0 |
| `sun_light_strength` | `float` | `0.6` | 0.0 to 2.0 |
| `biolum_colour` | `vec3` | `vec3(0.25, 0.85, 0.7)` | color |
| `biolum_strength` | `float` | `0.0` | 0.0 to 3.0 |
| **Fresnel** | | | |
| `fresnel_colour` | `vec3` | `vec3(0.5, 0.7, 0.4)` | color |
| `fresnel_strength` | `float` | `0.3` | 0.0 to 1.0 |
| `fresnel_power` | `float` | `1.5` | 0.1 to 5.0 |
| **Billboard** | | | |
| `billboard_strength` | `float` | `1.0` | 0.0 to 1.0 |
| `vertex_offset_scale` | `vec2` | `vec2(1.0, 1.0)` |  |
| `flip_normal` | `bool` | `true` |  |
| **Wind** | | | |
| `use_wind` | `bool` | `true` |  |
| `wind_strength` | `float` | `0.1` | 0.0 to 1.0 |
| `wind_speed` | `float` | `1.0` | 0.1 to 5.0 |
| `wind_direction` | `vec3` | `vec3(1.0, 0.0, 0.0)` |  |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
