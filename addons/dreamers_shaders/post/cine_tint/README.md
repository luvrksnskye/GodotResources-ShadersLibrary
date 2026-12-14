# Cine Tint

The cut frames of a cinematic: for a beat the whole picture is crushed into one hard color (red, violet or stark black and white) before the shot settles back to full color.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `cine_tint.gdshader` | The shader. |
| `cine_tint_demo.tscn` | Demo scene for `cine_tint.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `cine_tint.gdshader`.
3. Use it on a full-screen `ColorRect` in a `CanvasLayer`. Animate `amount` from 0 to 1 and back.
4. Open `cine_tint_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `amount` | `float` | `0.0` |  |
| `tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `contrast` | `float` | `1.8` |  |
| `invert` | `float` | `0.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
