# Paper Boat

A folded paper boat: paper fibers and creases, toon light, light passing through the paper, a pulsing inner glow, a wet darkening and glowing line at the waterline, and a gentle float with bob and tilt.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `paper_boat.gdshader` | The shader. |
| `paper_boat_demo.tscn` | Demo scene for `paper_boat.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `paper_boat.gdshader`.
3. Set `water_world_y` to the height of the water surface and `float_pivot_y` to the boat's pivot height.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `paper_boat_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_deep_night_weight` | `float` | `0.0` | 0.0 to 1.0 |
| **Paper** | | | |
| `paper_color` | `vec3` | `vec3(0.94, 0.92, 0.86)` | color |
| `paper_texture` | `sampler2D` |  | color, default white |
| `paper_roughness` | `float` | `0.82` | 0.0 to 1.0 |
| `fiber_scale` | `float` | `140.0` | 1.0 to 400.0 |
| `fiber_strength` | `float` | `0.06` | 0.0 to 0.5 |
| **Fold** | | | |
| `crease_gain` | `float` | `12.0` | 0.0 to 40.0 |
| `crease_darken` | `float` | `0.55` | 0.0 to 1.0 |
| **Toon** | | | |
| `toon_edge` | `float` | `0.5` | 0.0 to 1.0 |
| `toon_softness` | `float` | `0.08` | 0.001 to 0.5 |
| `toon_wrap` | `float` | `0.35` | 0.0 to 1.0 |
| `shadow_tint` | `vec3` | `vec3(0.55, 0.6, 0.78)` | color |
| `sky_shadow_influence` | `float` | `0.6` | 0.0 to 1.0 |
| **Translucency** | | | |
| `translucency_color` | `vec3` | `vec3(1.0, 0.85, 0.62)` | color |
| `translucency_strength` | `float` | `1.1` | 0.0 to 3.0 |
| `translucency_power` | `float` | `3.5` | 1.0 to 12.0 |
| **Glow** | | | |
| `glow_color` | `vec3` | `vec3(0.55, 0.78, 1.0)` | color |
| `glow_intensity` | `float` | `1.4` | 0.0 to 6.0 |
| `rim_power` | `float` | `3.0` | 0.5 to 8.0 |
| `glow_pulse_speed` | `float` | `1.6` | 0.0 to 8.0 |
| `glow_pulse_amount` | `float` | `0.45` | 0.0 to 1.0 |
| `glow_pulse_phase` | `float` | `0.0` |  |
| `night_glow_boost` | `float` | `2.2` | 0.0 to 5.0 |
| `inner_glow` | `float` | `0.35` | 0.0 to 3.0 |
| **Waterline** | | | |
| `water_world_y` | `float` | `0.0` |  |
| `waterline_color` | `vec3` | `vec3(0.7, 0.9, 1.0)` | color |
| `waterline_glow` | `float` | `1.8` | 0.0 to 6.0 |
| `waterline_softness` | `float` | `0.05` | 0.001 to 0.5 |
| `wet_darken` | `float` | `0.6` | 0.0 to 1.0 |
| `wet_depth` | `float` | `0.15` | 0.001 to 1.0 |
| **Float** | | | |
| `float_speed` | `float` | `0.9` | 0.0 to 6.0 |
| `float_phase` | `float` | `0.0` |  |
| `bob_amplitude` | `float` | `0.05` | 0.0 to 0.5 |
| `tilt_amplitude` | `float` | `0.06` | 0.0 to 0.4 |
| `float_pivot_y` | `float` | `0.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
