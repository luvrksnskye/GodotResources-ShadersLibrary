# Puffy Star

A jelly star: translucent hot pink with deeper swirls that turn slowly, a bright pink-white rim that glows, a hot heart and a fade for its exit.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `puffy_star.gdshader` | The shader. |
| `puffy_star_demo.tscn` | Demo scene for `puffy_star.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `puffy_star.gdshader`.
3. Use it on a puffy star mesh or a sphere.
4. `fade` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"fade", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
5. Open `puffy_star_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `body_color` | `vec4` | `vec4(1.0, 0.36, 0.66, 1.0)` | color |
| `deep_color` | `vec4` | `vec4(0.82, 0.16, 0.5, 1.0)` | color |
| `rim_color` | `vec4` | `vec4(1.0, 0.86, 0.95, 1.0)` | color |
| `emission` | `float` | `1.9` |  |
| `rim_power` | `float` | `2.4` |  |
| `rim_glow` | `float` | `2.2` |  |
| `swirl` | `float` | `3.0` |  |
| `fade` | `float` | `1.0` | per instance |
| `seed` | `float` | `0.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
