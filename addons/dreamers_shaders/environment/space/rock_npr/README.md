# Rock NPR

Floating rocks lit in two hard bands from the sun, dark night blue in shadow, with a gold rim, fading into the night blue with distance.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `rock_npr.gdshader` | The shader. |
| `rock_npr_demo.tscn` | Demo scene for `rock_npr.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `rock_npr.gdshader`.
3. The lit band comes only from a directional light whose *Specular* is above 0.75; other lights are ignored.
4. Open `rock_npr_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `base` | `vec3` | `vec3(0.08, 0.09, 0.15)` | color |
| `lit` | `vec3` | `vec3(0.42, 0.42, 0.52)` | color |
| `rim_color` | `vec3` | `vec3(1.0, 0.75, 0.42)` | color |
| `rim_amount` | `float` | `0.8` |  |
| `fog_color` | `vec3` | `vec3(0.06, 0.1, 0.24)` | color |
| `fog_start` | `float` | `1500.0` |  |
| `fog_end` | `float` | `9000.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
