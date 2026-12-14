# Land Ring

The ground answering a landing: a soft contact shadow that roots the feet for a moment, and a thin ring of pushed air that rushes out, frays with noise and thins away.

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
| `land_ring.gdshader` | The shader. |
| `land_ring_demo.tscn` | Demo scene for `land_ring.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `land_ring.gdshader`.
3. Use it on a flat quad on the ground with a noise texture in `noise_tex`.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
5. Open `land_ring_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `noise_tex` | `sampler2D` |  | default white |
| `ring_color` | `vec3` | `vec3(1.0, 0.98, 0.95)` | color |
| `contact_color` | `vec3` | `vec3(0.18, 0.14, 0.3)` | color |
| `ring_strength` | `float` | `0.6` | 0.0 to 1.0 |
| `contact_strength` | `float` | `0.35` | 0.0 to 1.0 |
| `ring_radius` | `float` | `0.78` | 0.1 to 1.0 |
| `streaks` | `float` | `0.5` | 0.0 to 1.0 |
| `sky_react` | `float` | `0.6` | 0.0 to 1.0 |
| `progress` | `float` | `0.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
