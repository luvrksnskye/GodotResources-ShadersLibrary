# Dissolve Edge

Burns a mesh away from a noisy glowing edge and builds it back, keeping its own color and texture.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT (adapted from MIT) |

## Files

| File | What it is |
|---|---|
| `dissolve_edge.gdshader` | The shader. |
| `dissolve_edge_demo.tscn` | Demo scene for `dissolve_edge.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `dissolve_edge.gdshader`.
3. Use it in place of the mesh's material and assign its texture to `albedo_texture`.
4. `dissolve` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"dissolve", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material.
5. Open `dissolve_edge_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `albedo` | `vec4` | `vec4(0.8, 0.8, 0.85, 1.0)` | color |
| `albedo_texture` | `sampler2D` |  | color, default white |
| `roughness` | `float` | `0.5` | 0.0 to 1.0 |
| `metallic` | `float` | `0.0` | 0.0 to 1.0 |
| `edge_width` | `float` | `0.08` | 0.0 to 0.3 |
| `edge_color` | `vec4` | `vec4(0.5, 0.75, 1.0, 1.0)` | color |
| `edge_energy` | `float` | `7.0` | 0.0 to 16.0 |
| `noise_scale` | `float` | `3.0` |  |
| `dissolve` | `float` | `0.0` | per instance, 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Adapted from "Dissolve with Glowing Edge" by **[Pixel Dreamer](https://pixeldreamerstudio.itch.io/)** (MIT). Their notice is kept in [`LICENSES/MIT-PixelDreamer.txt`](../../../../../LICENSES/MIT-PixelDreamer.txt).
