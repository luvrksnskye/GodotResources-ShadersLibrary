# Tree Bark Painterly

Procedural painterly bark: warped Voronoi plates with dark grooves, three bark tones, moss that grows on the upward-facing side, painted bands and brush noise, a soft terminator and a cool shadow that follows the sky.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `tree_bark_painterly.gdshader` | The shader. |
| `tree_bark_painterly_demo.tscn` | Demo scene for `tree_bark_painterly.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `tree_bark_painterly.gdshader`.
3. No textures needed. `painterly_tex` adds an optional brush texture.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `tree_bark_painterly_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_deep_night_weight` | `float` | `0.0` | 0.0 to 1.0 |
| **Coordinates** | | | |
| `bark_scale` | `float` | `2.6` |  |
| `trunk_stretch` | `float` | `2.4` | 0.2 to 6.0 |
| `warp_amount` | `float` | `0.35` | 0.0 to 1.0 |
| `voronoi_scale` | `float` | `1.15` |  |
| `groove_width` | `float` | `0.13` | 0.0 to 0.5 |
| **Bark Palette** | | | |
| `bark_dark` | `vec3` | `vec3(0.15, 0.105, 0.085)` | color |
| `bark_mid` | `vec3` | `vec3(0.34, 0.25, 0.18)` | color |
| `bark_light` | `vec3` | `vec3(0.56, 0.45, 0.33)` | color |
| `groove_color` | `vec3` | `vec3(0.075, 0.05, 0.05)` | color |
| `groove_depth` | `float` | `0.72` | 0.0 to 1.0 |
| **Moss** | | | |
| `moss_color` | `vec3` | `vec3(0.27, 0.41, 0.19)` | color |
| `moss_amount` | `float` | `0.32` | 0.0 to 1.0 |
| `moss_scale` | `float` | `3.4` |  |
| `moss_up_bias` | `float` | `0.7` | 0.0 to 1.0 |
| **Painterly** | | | |
| `painterly_bands` | `float` | `5.0` | 1.0 to 12.0 |
| `painterly_softness` | `float` | `0.45` | 0.0 to 1.0 |
| `brush_scale` | `float` | `8.5` |  |
| `brush_amount` | `float` | `0.24` | 0.0 to 1.0 |
| `painterly_tex` | `sampler2D` |  | color, default white |
| `painterly_tex_amount` | `float` | `0.0` | 0.0 to 1.0 |
| `painterly_tex_scale` | `float` | `3.0` |  |
| **Per Tree Variation** | | | |
| `hue_variation` | `float` | `0.1` | 0.0 to 1.0 |
| `value_variation` | `float` | `0.14` | 0.0 to 1.0 |
| **Bump** | | | |
| `bump_strength` | `float` | `1.2` | 0.0 to 4.0 |
| **NPR Light** | | | |
| `terminator_position` | `float` | `0.5` | 0.0 to 1.0 |
| `terminator_hardness` | `float` | `0.55` | 0.0 to 1.0 |
| `terminator_width` | `float` | `0.12` | 0.0 to 0.5 |
| `sss_color` | `vec3` | `vec3(0.42, 0.24, 0.18)` | color |
| `shadow_color` | `vec3` | `vec3(0.3, 0.32, 0.46)` | color |
| `shadow_transition` | `float` | `0.35` | 0.0 to 1.0 |
| `band_warm` | `vec3` | `vec3(1.0, 0.86, 0.62)` | color |
| `band_strength` | `float` | `0.55` | 0.0 to 1.0 |
| `light_tint_strength` | `float` | `0.5` | 0.0 to 1.0 |
| **Sky Night** | | | |
| `sky_ambient_color` | `vec3` | `vec3(0.45, 0.6, 0.85)` | color |
| `sky_tint_amount` | `float` | `0.14` | 0.0 to 1.0 |
| `night_darken` | `float` | `0.5` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
