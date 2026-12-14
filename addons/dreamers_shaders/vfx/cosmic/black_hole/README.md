# Black Hole

A camera-facing lens that bends the scene around a dark core, with a spinning glowing ring and a soft edge, grown and collapsed with `progress`.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT (adapted from CC0) |

## Files

| File | What it is |
|---|---|
| `black_hole.gdshader` | The shader. |
| `black_hole_demo.tscn` | Demo scene for `black_hole.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `black_hole.gdshader`.
3. Use it on a QuadMesh with a noise texture in `noise_tex`.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material.
5. Open `black_hole_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `noise_tex` | `sampler2D` |  | default white |
| `core_radius` | `float` | `0.08` | 0.0 to 0.5 |
| `distortion_strength` | `float` | `1.4` | 0.0 to 2.0 |
| `ring_color` | `vec3` | `vec3(1.0, 0.45, 0.85)` | color |
| `ring_color_outer` | `vec3` | `vec3(0.45, 0.35, 1.0)` | color |
| `ring_width` | `float` | `0.05` |  |
| `ring_glow` | `float` | `3.0` |  |
| `outer_fade_start` | `float` | `0.25` | 0.0 to 1.0 |
| `outer_fade_end` | `float` | `0.5` | 0.0 to 1.0 |
| `spin` | `float` | `2.5` |  |
| `progress` | `float` | `1.0` | per instance, 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Adapted from [Quad mesh Black hole](https://godotshaders.com/shader/3d-space-black-hole/) by **TTien63** (CC0).
