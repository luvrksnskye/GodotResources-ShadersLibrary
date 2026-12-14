# Maw Swirl

A void whirlpool: pitch-black spiral arms cut with a hot magenta and white neon leading edge, winding into the core and breaking into sharp shards at the rim.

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
| `maw_swirl.gdshader` | The shader. |
| `maw_swirl_demo.tscn` | Demo scene for `maw_swirl.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `maw_swirl.gdshader`.
3. Use it on a QuadMesh with a noise texture in `noise_tex`.
4. `power` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"power", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
5. Open `maw_swirl_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.45` | 0.0 to 1.0 |
| `noise_tex` | `sampler2D` |  | default white |
| `deep` | `vec4` | `vec4(0.0, 0.0, 0.0, 1.0)` | color |
| `hot` | `vec4` | `vec4(1.0, 0.3, 0.82, 1.0)` | color |
| `edge` | `vec4` | `vec4(1.0, 0.95, 1.0, 1.0)` | color |
| `arms` | `float` | `5.0` |  |
| `twist` | `float` | `2.4` |  |
| `speed` | `float` | `1.4` |  |
| `core` | `float` | `0.2` |  |
| `emission` | `float` | `2.2` |  |
| `power` | `float` | `1.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
