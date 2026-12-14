# Terrain Painterly Toon

Terrain Painterly with a grass blend on top: grass color is laid on flat ground by slope and height, broken up with noise, keeping the texture detail underneath.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `core/includes/`, `environment/terrain/terrain_painterly/` |

## Files

| File | What it is |
|---|---|
| `terrain_painterly_toon.gdshader` | The shader. |
| `terrain_painterly_toon_demo.tscn` | Demo scene for `terrain_painterly_toon.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `terrain_painterly_toon.gdshader`.
3. Use it like Terrain Painterly. The `grass_*` settings choose where the grass tint goes.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `terrain_painterly_toon_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_cloud_shadow` | `vec4` | `vec4(0.0, 0.012, 2.5, 0.42)` |  |
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| **Surface** | | | |
| `albedo_tex` | `sampler2D` |  | color, default white |
| `albedo_color` | `vec4` | `vec4(0.56, 0.64, 0.4, 1.0)` | color |
| `texture_scale` | `float` | `0.25` |  |
| `triplanar_sharpness` | `float` | `4.0` | 1.0 to 16.0 |
| `roughness` | `float` | `1.0` | 0.0 to 1.0 |
| `specular` | `float` | `0.0` | 0.0 to 1.0 |
| **Painterly Variation** | | | |
| `variation_scale` | `float` | `0.06` | 0.005 to 0.5 |
| `variation_detail` | `float` | `0.35` | 0.0 to 1.0 |
| `value_variation` | `float` | `0.18` | 0.0 to 1.0 |
| `tint_variation` | `float` | `0.12` | 0.0 to 1.0 |
| `paint_warm_tint` | `vec4` | `vec4(1.0, 0.86, 0.62, 1.0)` | color |
| `paint_cool_tint` | `vec4` | `vec4(0.66, 0.74, 0.95, 1.0)` | color |
| **Painterly Toon** | | | |
| `toon_steps` | `int` | `4` | 1 to 8 |
| `toon_softness` | `float` | `0.35` | 0.0 to 1.0 |
| `toon_amount` | `float` | `0.5` | 0.0 to 1.0 |
| **Painterly Ethereal** | | | |
| `desaturation` | `float` | `0.18` | 0.0 to 1.0 |
| `pastel_lift` | `float` | `0.06` | 0.0 to 0.5 |
| `sky_tint_amount` | `float` | `0.15` | 0.0 to 1.0 |
| `night_darken` | `float` | `0.35` | 0.0 to 1.0 |
| **Painterly Pastel** | | | |
| `pastel_enabled` | `bool` | `true` |  |
| `pastel_amount` | `float` | `1.0` | 0.0 to 1.0 |
| `pastel_saturation` | `float` | `0.72` | 0.0 to 1.0 |
| `pastel_value_lift` | `float` | `PASTEL_VALUE_LIFT` | 0.0 to 1.0 |
| `pastel_value_floor` | `float` | `0.42` | 0.0 to 1.0 |
| `pastel_quantize` | `float` | `0.0` | 0.0 to 1.0 |
| **Grass Blend** | | | |
| `grass_blend_enabled` | `bool` | `true` |  |
| `grass_tint_color` | `vec3` | `vec3(0.36, 0.4, 0.18)` | color |
| `grass_tint_strength` | `float` | `0.7` | 0.0 to 1.0 |
| `grass_preserve_detail` | `float` | `0.6` | 0.0 to 1.0 |
| `grass_slope_min` | `float` | `0.55` | 0.0 to 1.0 |
| `grass_slope_max` | `float` | `0.85` | 0.0 to 1.0 |
| `grass_height_min` | `float` | `-1000.0` |  |
| `grass_height_max` | `float` | `1000.0` |  |
| `grass_height_fade` | `float` | `2.0` | 0.01 to 30.0 |
| `grass_noise_scale` | `float` | `0.6` | 0.0 to 5.0 |
| `grass_noise_amount` | `float` | `0.35` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
