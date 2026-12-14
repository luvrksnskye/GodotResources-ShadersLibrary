# UI Glitch

A short screen glitch for UI events: it pulls red and blue apart, shifts random horizontal bands, adds scanlines and a few tinted blocks.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `ui_glitch.gdshader` | The shader. |
| `ui_glitch_demo.tscn` | Demo scene for `ui_glitch.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `ui_glitch.gdshader`.
3. Use it on a full-screen `ColorRect` in a `CanvasLayer`. Animate `amount` up and back down over a fraction of a second, and change `seed` every few frames.
4. Open `ui_glitch_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `amount` | `float` | `0.0` |  |
| `seed` | `float` | `0.0` |  |
| `tint` | `vec4` | `vec4(1.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
