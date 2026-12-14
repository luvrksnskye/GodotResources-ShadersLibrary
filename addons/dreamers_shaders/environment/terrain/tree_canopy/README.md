# Tree Canopy

A fluffy tree canopy: spherical normals around `canopy_center` so the crown shades as one volume, painted bands, per-tree hue and value variation, fake ambient occlusion, a soft terminator with subsurface and backlight, a rim and wind.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `tree_canopy.gdshader` | The shader. |
| `tree_canopy_demo.tscn` | Demo scene for `tree_canopy.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `tree_canopy.gdshader`.
3. Use it on the leaves of a tree with an alpha mask in `alpha_mask_texture`. Set `canopy_center` to the crown center in object space.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `tree_canopy_demo.tscn` to see it running.

## Parameters

<details>
<summary>47 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_deep_night_weight` | `float` | `0.0` | 0.0 to 1.0 |
| **Texture and Color** | | | |
| `albedo_texture` | `sampler2D` |  | color |
| `alpha_mask_texture` | `sampler2D` |  |  |
| `tint_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `alpha_scissor_threshold` | `float` | `0.33` | 0.0 to 1.0 |
| `hue_shift_amount` | `float` | `0.0` | -1.0 to 1.0 |
| **Color Variation** | | | |
| `variation_color` | `vec4` | `vec4(0.8, 0.9, 0.2, 1.0)` | color |
| `variation_amount` | `float` | `0.3` | 0.0 to 1.0 |
| `per_tree_hue` | `float` | `0.08` | 0.0 to 1.0 |
| `per_tree_value` | `float` | `0.12` | 0.0 to 1.0 |
| **Painterly** | | | |
| `painterly_bands` | `float` | `4.0` | 1.0 to 12.0 |
| `painterly_softness` | `float` | `0.5` | 0.0 to 1.0 |
| **Volume and Fluff** | | | |
| `canopy_center` | `vec3` | `vec3(0.0, 1.2, 0.0)` |  |
| `spherical_amount` | `float` | `0.7` | 0.0 to 1.0 |
| `upward_bias` | `float` | `0.25` | 0.0 to 1.0 |
| `volume_inflate` | `float` | `0.08` | 0.0 to 0.5 |
| `micro_fluff` | `float` | `0.18` | 0.0 to 0.6 |
| `micro_scale` | `float` | `5.5` |  |
| `ao_strength` | `float` | `0.45` | 0.0 to 1.0 |
| `ao_scale` | `float` | `0.9` | 0.1 to 4.0 |
| **Sky Ambient** | | | |
| `sky_ambient` | `float` | `0.55` | 0.0 to 2.0 |
| `sky_tint_amount` | `float` | `0.18` | 0.0 to 1.0 |
| `night_darken` | `float` | `0.55` | 0.0 to 1.0 |
| `sky_ambient_color` | `vec3` | `vec3(0.4, 0.6, 0.9)` | color |
| **NPR Light** | | | |
| `terminator_position` | `float` | `0.48` | 0.0 to 1.0 |
| `terminator_hardness` | `float` | `0.5` | 0.0 to 1.0 |
| `terminator_width` | `float` | `0.14` | 0.0 to 0.5 |
| `sss_color` | `vec3` | `vec3(0.36, 0.5, 0.2)` | color |
| `shadow_color` | `vec3` | `vec3(0.28, 0.36, 0.5)` | color |
| `shadow_transition` | `float` | `0.35` | 0.0 to 1.0 |
| `band_warm` | `vec3` | `vec3(0.95, 0.92, 0.55)` | color |
| `band_strength` | `float` | `0.5` | 0.0 to 1.0 |
| `fluffy_floor` | `float` | `0.22` | 0.0 to 0.6 |
| `light_tint_strength` | `float` | `0.5` | 0.0 to 1.0 |
| **Backlight** | | | |
| `backlight_color` | `vec4` | `vec4(0.45, 0.65, 0.15, 1.0)` | color |
| `backlight_strength` | `float` | `1.0` | 0.0 to 2.0 |
| `transmit_strength` | `float` | `1.2` | 0.0 to 3.0 |
| `transmit_power` | `float` | `2.5` | 0.5 to 8.0 |
| **Rim** | | | |
| `rim_enabled` | `bool` | `true` |  |
| `rim_color` | `vec4` | `vec4(1.0, 1.0, 0.9, 1.0)` | color |
| `rim_strength` | `float` | `0.5` | 0.0 to 4.0 |
| `rim_power` | `float` | `3.0` | 0.5 to 8.0 |
| **Wind** | | | |
| `wind_speed` | `float` | `1.0` |  |
| `wind_intensity` | `float` | `0.1` |  |
| `wind_weight` | `float` | `1.0` |  |
| `wind_falloff` | `float` | `1.4` | 0.2 to 4.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
