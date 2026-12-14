# Foliage Sway

Wind for grass tufts and small plants in world space: bend that grows toward the top, rolling gusts, flutter, length preservation so blades do not stretch, and an optional water current for plants that stand in water. Colors go from the bottom tint to the top tint by height.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `foliage_sway.gdshader` | The shader. |
| `foliage_sway_demo.tscn` | Demo scene for `foliage_sway.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `foliage_sway.gdshader`.
3. Set `plant_height` to the height of your mesh.
4. Open `foliage_sway_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Surface** | | | |
| `albedo_texture` | `sampler2D` |  | color, default white |
| `albedo_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `alpha_scissor` | `float` | `0.5` | 0.0 to 1.0 |
| `roughness_value` | `float` | `0.95` | 0.0 to 1.0 |
| **HeightGradient** | | | |
| `bottom_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `top_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `gradient_curve` | `float` | `1.0` | 0.1 to 4.0 |
| **BendMask** | | | |
| `plant_height` | `float` | `1.0` | 0.05 to 40.0 |
| `bend_exponent` | `float` | `1.6` | 0.5 to 4.0 |
| `use_vertex_color_mask` | `bool` | `false` |  |
| **Wind** | | | |
| `wind_direction` | `vec2` | `vec2(1.0, 0.3)` |  |
| `wind_strength` | `float` | `0.25` | 0.0 to 3.0 |
| `wind_speed` | `float` | `1.4` | 0.0 to 10.0 |
| `wind_wavelength` | `float` | `14.0` | 0.5 to 80.0 |
| `gust_strength` | `float` | `0.35` | 0.0 to 3.0 |
| `gust_speed` | `float` | `0.6` | 0.0 to 5.0 |
| `gust_scale` | `float` | `0.07` | 0.005 to 1.0 |
| **LeafFlutter** | | | |
| `flutter_strength` | `float` | `0.04` | 0.0 to 0.5 |
| `flutter_speed` | `float` | `6.0` | 0.0 to 20.0 |
| **Water** | | | |
| `water_blend` | `float` | `0.0` | 0.0 to 1.0 |
| `auto_water_by_level` | `bool` | `false` |  |
| `water_level` | `float` | `0.0` |  |
| `water_level_softness` | `float` | `0.75` | 0.05 to 4.0 |
| `current_direction` | `vec2` | `vec2(0.6, 1.0)` |  |
| `current_strength` | `float` | `0.35` | 0.0 to 3.0 |
| `current_speed` | `float` | `0.5` | 0.0 to 5.0 |
| `water_wave_strength` | `float` | `0.18` | 0.0 to 2.0 |
| `water_wave_speed` | `float` | `1.1` | 0.0 to 8.0 |
| `water_height_lag` | `float` | `2.2` | 0.0 to 6.0 |
| `water_bob_strength` | `float` | `0.05` | 0.0 to 1.0 |
| **Stability** | | | |
| `length_preservation` | `float` | `0.5` | 0.0 to 1.0 |
| `instance_variation` | `float` | `1.0` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
