# Inner Light

A glowing core that blends from a danger color to white along the mesh, breathes softly, shines brighter at night and flares when excited.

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
| `inner_light.gdshader` | The shader. |
| `inner_light_demo.tscn` | Demo scene for `inner_light.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `inner_light.gdshader`.
3. `excite` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"excite", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. Animate it from 0 to 1 for the flare.
4. Open `inner_light_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `color_lights` | `float` | `0.15` | per instance |
| `danger_color` | `vec3` | `vec3(1.0, 0.0206, 0.0625)` | per instance |
| `stop_danger` | `float` | `0.2982` |  |
| `stop_white` | `float` | `0.5527` |  |
| `strength` | `float` | `1.3` |  |
| `breathe` | `float` | `0.08` |  |
| `night_boost` | `float` | `0.6` |  |
| `excite_boost` | `float` | `2.5` |  |
| `excite` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
