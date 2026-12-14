# Daisy Sway

Wind for flowers drawn in world space: the stem bends more toward the top, the head nods and droops, gusts roll across the field, petals flutter and the plant can sway with a water current when it stands in water. Colors blend from the stem tint to the petal tint by height and follow the sky at night.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `daisy_sway.gdshader` | The shader. |
| `daisy_sway_demo.tscn` | Demo scene for `daisy_sway.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `daisy_sway.gdshader`.
3. Set `plant_height` to the height of your flower mesh so the bend and the stem-to-petal gradient line up.
4. With `use_vertex_color_mask` on, vertex color red marks what bends.
5. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
6. Open `daisy_sway_demo.tscn` to see it running.

## Parameters

<details>
<summary>44 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| **Surface** | | | |
| `albedo_texture` | `sampler2D` |  | color, default white |
| `albedo_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `alpha_scissor` | `float` | `0.5` | 0.0 to 1.0 |
| `roughness_value` | `float` | `0.9` | 0.0 to 1.0 |
| **PetalGradient** | | | |
| `stem_tint` | `vec4` | `vec4(0.72, 0.82, 0.55, 1.0)` | color |
| `petal_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `petal_start_height` | `float` | `0.55` | 0.0 to 1.0 |
| `gradient_softness` | `float` | `0.2` | 0.01 to 0.5 |
| `gradient_curve` | `float` | `1.4` | 0.1 to 4.0 |
| **BendMask** | | | |
| `plant_height` | `float` | `0.5` | 0.05 to 4.0 |
| `bend_exponent` | `float` | `1.4` | 0.5 to 4.0 |
| `use_vertex_color_mask` | `bool` | `false` |  |
| **FlowerHead** | | | |
| `head_start_height` | `float` | `0.55` | 0.0 to 1.0 |
| `head_nod_strength` | `float` | `0.12` | 0.0 to 1.0 |
| `head_droop` | `float` | `0.05` | 0.0 to 0.5 |
| **Wind** | | | |
| `wind_direction` | `vec2` | `vec2(1.0, 0.35)` |  |
| `wind_strength` | `float` | `0.14` | 0.0 to 2.0 |
| `wind_speed` | `float` | `1.7` | 0.0 to 10.0 |
| `wind_wavelength` | `float` | `6.0` | 0.5 to 40.0 |
| `gust_strength` | `float` | `0.22` | 0.0 to 2.0 |
| `gust_speed` | `float` | `0.7` | 0.0 to 5.0 |
| `gust_scale` | `float` | `0.12` | 0.005 to 1.0 |
| **PetalFlutter** | | | |
| `flutter_strength` | `float` | `0.03` | 0.0 to 0.3 |
| `flutter_speed` | `float` | `9.0` | 0.0 to 24.0 |
| **Idle** | | | |
| `breath_strength` | `float` | `0.015` | 0.0 to 0.2 |
| `breath_speed` | `float` | `1.1` | 0.0 to 6.0 |
| **Water** | | | |
| `water_blend` | `float` | `0.0` | 0.0 to 1.0 |
| `auto_water_by_level` | `bool` | `false` |  |
| `water_level` | `float` | `0.0` |  |
| `water_level_softness` | `float` | `0.5` | 0.05 to 4.0 |
| `current_direction` | `vec2` | `vec2(0.6, 1.0)` |  |
| `current_strength` | `float` | `0.25` | 0.0 to 2.0 |
| `current_speed` | `float` | `0.6` | 0.0 to 5.0 |
| `water_wave_strength` | `float` | `0.14` | 0.0 to 1.5 |
| `water_wave_speed` | `float` | `1.2` | 0.0 to 8.0 |
| `water_height_lag` | `float` | `2.0` | 0.0 to 6.0 |
| `water_bob_strength` | `float` | `0.04` | 0.0 to 1.0 |
| **SkyTint** | | | |
| `sky_tint_enabled` | `bool` | `false` |  |
| `sky_tint_strength` | `float` | `0.25` | 0.0 to 1.0 |
| `sky_night_desaturation` | `float` | `0.4` | 0.0 to 1.0 |
| **Stability** | | | |
| `length_preservation` | `float` | `0.5` | 0.0 to 1.0 |
| `instance_variation` | `float` | `1.0` | 0.0 to 1.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
