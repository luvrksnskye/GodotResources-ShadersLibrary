# Slash Crescent

The glowing layers of a weapon slash on a crescent: a swept band with toon steps, a hot core, distortion, erosion at the trailing end, streaks and glints, added as light over the scene.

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
| `slash_crescent.gdshader` | The shader. |
| `slash_crescent.gdshaderinc` | Crescent code, shared with Slash Smoke. |
| `slash_crescent_demo.tscn` | Demo scene for `slash_crescent.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `slash_crescent.gdshader`.
3. Use it on a crescent or arc mesh with UV.x along the sweep. Assign a color ramp to `ramp_tex` and noise to `noise_tex`.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `power` and `seed` are per instance too.
5. Open `slash_crescent_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `ramp_tex` | `sampler2D` |  | color, default white |
| `noise_tex` | `sampler2D` |  | default white |
| `emission` | `float` | `3.0` |  |
| `alpha` | `float` | `1.0` |  |
| `sweep` | `float` | `0.18` | 0.02 to 0.95 |
| `reveal_soft` | `float` | `0.1` |  |
| `band_end` | `float` | `1.0` | 0.05 to 1.0 |
| `band_power` | `float` | `1.6` |  |
| `edge_soft` | `float` | `0.06` |  |
| `toon_steps` | `float` | `3.0` |  |
| `toon_mix` | `float` | `0.6` | 0.0 to 1.0 |
| `core_width` | `float` | `0.16` | 0.0 to 1.0 |
| `core_glow` | `float` | `1.5` |  |
| `distort` | `float` | `0.1` |  |
| `distort_scale` | `float` | `2.0` |  |
| `erosion` | `float` | `1.0` |  |
| `erode_start` | `float` | `0.25` | 0.0 to 1.0 |
| `trail_bias` | `float` | `0.6` |  |
| `inner_bias` | `float` | `0.4` |  |
| `feather` | `float` | `0.45` |  |
| `ramp_top` | `float` | `0.68` | 0.1 to 1.0 |
| `streak_scale` | `vec2` | `vec2(1.6, 7.0)` |  |
| `noise_speed` | `float` | `0.8` |  |
| `glints` | `float` | `0.5` |  |
| `glint_cells` | `vec2` | `vec2(34.0, 5.0)` |  |
| `edge_color` | `vec4` | `vec4(0.85, 0.95, 1.0, 1.0)` | color |
| `edge_glow` | `float` | `1.4` |  |
| `edge_on_fade` | `float` | `0.4` | 0.0 to 1.0 |
| `night_glow_boost` | `float` | `0.55` | 0.0 to 1.0 |
| `progress` | `float` | `0.0` | per instance |
| `power` | `float` | `1.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
