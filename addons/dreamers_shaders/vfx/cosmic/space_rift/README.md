# Space Rift

Tears a jagged hole through space along a slash: a starry void inside, a neon edge colored by the ramp, and the world around it stretched and pulled toward the wound.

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
| `space_rift.gdshader` | The shader. |
| `space_rift_demo.tscn` | Demo scene for `space_rift.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `space_rift.gdshader`.
3. Use it on a subdivided QuadMesh (about 72 by 10) stretched along the slash and facing the camera. Assign a color ramp to `ramp_tex`.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. Animate it from 0 to 1 over about 0.9 s.
5. Open `space_rift_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.45` | 0.0 to 1.0 |
| `ramp_tex` | `sampler2D` |  | color, default white |
| `thickness` | `float` | `0.3` |  |
| `jag` | `float` | `0.12` |  |
| `bulge` | `float` | `0.35` |  |
| `edge_sharp` | `float` | `40.0` |  |
| `edge_emission` | `float` | `6.0` |  |
| `pull` | `float` | `0.08` |  |
| `halo` | `float` | `7.0` |  |
| `void_color` | `vec4` | `vec4(0.02, 0.0, 0.07, 1.0)` | color |
| `void_glow` | `vec4` | `vec4(0.35, 0.05, 0.7, 1.0)` | color |
| `progress` | `float` | `0.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
