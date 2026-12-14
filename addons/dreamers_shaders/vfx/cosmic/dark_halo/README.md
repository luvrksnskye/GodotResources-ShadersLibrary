# Dark Halo

A light-eating shroud: a camera-facing veil of swirling black that thickens toward the core and frays into smoky arms at its edge.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `dark_halo.gdshader` | The shader. |
| `dark_halo_demo.tscn` | Demo scene for `dark_halo.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `dark_halo.gdshader`.
3. Use it on a QuadMesh with a noise texture in `noise_tex`.
4. `strength` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"strength", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material.
5. Open `dark_halo_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `noise_tex` | `sampler2D` |  | default white |
| `darkness` | `float` | `0.92` |  |
| `swirl` | `float` | `2.5` |  |
| `arms` | `float` | `4.0` |  |
| `strength` | `float` | `1.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
