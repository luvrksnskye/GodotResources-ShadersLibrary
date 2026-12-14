# Beam Strip

Camera-facing strips for gathering ribbons and lightning: a soft body with a hot center line, a fading tail and an optional flicker.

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
| `beam_strip.gdshader` | The shader. |
| `beam_strip_demo.tscn` | Demo scene for `beam_strip.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `beam_strip.gdshader`.
3. Use it on a strip mesh with UV.x along its length and UV.y across.
4. Open `beam_strip_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `core` | `vec3` | `vec3(0.85, 0.95, 1.0)` | color |
| `energy` | `float` | `5.0` |  |
| `flicker` | `float` | `0.0` |  |
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
