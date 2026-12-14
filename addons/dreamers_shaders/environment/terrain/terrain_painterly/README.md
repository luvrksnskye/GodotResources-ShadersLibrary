# Terrain Painterly

A painterly ground: triplanar texture, warm and cool paint variation from noise, toon steps you can blend in, a pastel pass that lifts and quantizes the colors, and a night darkening that follows the sky.

| | |
|---|---|
| Type | `spatial` shader, Shader include |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `core/includes/` |

## Files

| File | What it is |
|---|---|
| `terrain_painterly.gdshader` | The shader. |
| `terrain_painterly.gdshaderinc` | Painterly terrain code, shared with Terrain Painterly Toon. |
| `terrain_painterly_demo.tscn` | Demo scene for `terrain_painterly.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `terrain_painterly.gdshader`.
3. Use it on any terrain mesh and assign the ground texture to `albedo_tex`.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `terrain_painterly_demo.tscn` to see it running.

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

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
