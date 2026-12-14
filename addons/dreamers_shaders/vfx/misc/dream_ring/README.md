# Dream Ring

A soft additive ring that expands and fades, blending between two pastel tints.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `dream_ring.gdshader` | The shader. |
| `dream_ring_demo.tscn` | Demo scene for `dream_ring.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `dream_ring.gdshader`.
3. Use it on a quad, flat on the ground or facing the camera.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material.
5. Open `dream_ring_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `tint_a` | `vec4` | `vec4(1.0, 0.85, 0.95, 1.0)` | color |
| `tint_b` | `vec4` | `vec4(0.8, 0.88, 1.0, 1.0)` | color |
| `glow` | `float` | `1.1` |  |
| `progress` | `float` | `0.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
