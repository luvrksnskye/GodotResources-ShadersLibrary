# Lava Cracks

Lava cracks on the ground: a warped Voronoi web, finer at the center, that opens outward in `open_time` and then cools and thins from white-hot through coral to dark red, with a small hot pool at its heart.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `lava_cracks.gdshader` | The shader. |
| `lava_cracks_demo.tscn` | Demo scene for `lava_cracks.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `lava_cracks.gdshader`.
3. Use it on a flat quad on the ground with a noise texture in `noise_tex`.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
5. Open `lava_cracks_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `noise_tex` | `sampler2D` |  |  |
| `cells` | `float` | `6.0` |  |
| `width` | `float` | `0.085` |  |
| `open_time` | `float` | `0.12` |  |
| `hot` | `vec4` | `vec4(1.0, 0.95, 0.8, 1.0)` | color |
| `warm` | `vec4` | `vec4(1.0, 0.5, 0.32, 1.0)` | color |
| `cool` | `vec4` | `vec4(0.55, 0.06, 0.12, 1.0)` | color |
| `emission` | `float` | `3.0` |  |
| `progress` | `float` | `0.0` | per instance |
| `seed` | `float` | `0.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
