# Beam Screen

A full-screen pass for a big beam: flash, warm wash, chromatic aberration, heat shimmer and radial pull around a point on screen, and a vignette.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `beam_screen.gdshader` | The shader. |
| `beam_screen_demo.tscn` | Demo scene for `beam_screen.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `beam_screen.gdshader`.
3. Use it on a full-screen `ColorRect` in a `CanvasLayer` above the game. `focus` is the point in screen UV.
4. Everything starts at 0, so animate `flash`, `wash`, `aberration`, `heat`, `pull` and `vignette` from a script or an AnimationPlayer.
5. Open `beam_screen_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `focus` | `vec2` | `vec2(0.5)` |  |
| `flash` | `float` | `0.0` |  |
| `flash_color` | `vec3` | `vec3(1.0, 0.97, 0.92)` | color |
| `wash` | `float` | `0.0` |  |
| `wash_color` | `vec3` | `vec3(1.0, 0.56, 0.26)` | color |
| `aberration` | `float` | `0.0` |  |
| `heat` | `float` | `0.0` |  |
| `pull` | `float` | `0.0` |  |
| `vignette` | `float` | `0.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
