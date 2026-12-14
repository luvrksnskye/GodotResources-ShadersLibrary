# Fire Flower

A flower of fire that opens on the ground: a scalloped ring of petals with a white-hot rim, a second ring inside it and a soft fill full of twinkling glitter, that bursts open fast, keeps spreading slowly and burns away from the inside out. Drawn thin and without fill it makes a ground shockwave.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `core/includes/` |

## Files

| File | What it is |
|---|---|
| `fire_flower.gdshader` | The shader. |
| `fire_flower_demo.tscn` | Demo scene for `fire_flower.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `fire_flower.gdshader`.
3. Use it on a flat quad on the ground with a noise texture in `noise_tex`.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
5. Open `fire_flower_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| `noise_tex` | `sampler2D` |  | default white |
| `rim_color` | `vec4` | `vec4(1.0, 0.9, 0.95, 1.0)` | color |
| `fill_color` | `vec4` | `vec4(1.0, 0.31, 0.545, 1.0)` | color |
| `deep_color` | `vec4` | `vec4(0.85, 0.21, 0.62, 1.0)` | color |
| `glitter_color` | `vec4` | `vec4(1.0, 0.85, 0.66, 1.0)` | color |
| `petals` | `float` | `8.0` |  |
| `petal_depth` | `float` | `0.12` |  |
| `rim_width` | `float` | `0.05` |  |
| `inner` | `float` | `0.45` |  |
| `fill` | `float` | `0.4` |  |
| `glitter` | `float` | `1.0` |  |
| `glitter_cells` | `float` | `34.0` |  |
| `emission` | `float` | `3.0` |  |
| `wobble` | `float` | `0.04` |  |
| `open_at` | `float` | `0.22` |  |
| `burn_from` | `float` | `0.35` |  |
| `progress` | `float` | `0.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
