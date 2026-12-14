# Flame Soft

A soft flame: vertices that lick and sway toward the tip, noise that flows upward and frays the top into tongues, densest where it faces you, a cream and gold heart cooling through coral and pink into a lilac veil, and a gentle flicker.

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
| `flame_soft.gdshader` | The shader. |
| `flame_soft_demo.tscn` | Demo scene for `flame_soft.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `flame_soft.gdshader`.
3. Use it on a flame-shaped mesh or a quad, alone or as the draw pass of a `GPUParticles3D` for the little tongues that break off.
4. `strength` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"strength", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
5. Open `flame_soft_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `noise_tex` | `sampler2D` |  | default white |
| `veil` | `vec4` | `vec4(0.8, 0.4, 0.86, 1.0)` | color |
| `body` | `vec4` | `vec4(1.0, 0.31, 0.545, 1.0)` | color |
| `gold` | `vec4` | `vec4(1.0, 0.56, 0.34, 1.0)` | color |
| `core` | `vec4` | `vec4(1.0, 0.9, 0.7, 1.0)` | color |
| `intensity` | `float` | `1.9` |  |
| `core_boost` | `float` | `1.5` |  |
| `slim` | `float` | `0.42` |  |
| `rise` | `float` | `1.1` |  |
| `erode` | `float` | `0.6` |  |
| `lick` | `float` | `0.09` |  |
| `heat_shift` | `float` | `0.0` |  |
| `softness` | `float` | `1.6` |  |
| `sky_react` | `float` | `0.05` | 0.0 to 1.0 |
| `particles` | `bool` | `false` |  |
| `strength` | `float` | `1.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
