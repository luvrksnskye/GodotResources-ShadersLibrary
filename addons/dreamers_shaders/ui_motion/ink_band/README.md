# Ink Band

A dialog background: a flood over the whole screen and an ink band across the middle with a living noise edge that boils slowly, with islands and holes. It opens from the center line, closes by breaking into islands and can fade to black.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `ink_band.gdshader` | The shader. |
| `ink_band_demo.tscn` | Demo scene for `ink_band.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `ink_band.gdshader`.
3. Use it on a full-screen `ColorRect`. Set `frame` to the rect size in pixels, and `center` and `half_height` in pixels too.
4. Animate `open` (0 closed, about 1 open), `flood`, `boil` and `black`.
5. Open `ink_band_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `frame` | `vec2` | `vec2(1920.0, 1080.0)` |  |
| `flood` | `float` | `0.0` |  |
| `open` | `float` | `0.0` |  |
| `center` | `float` | `540.0` |  |
| `half_height` | `float` | `230.0` |  |
| `boil` | `float` | `0.0` |  |
| `black` | `float` | `0.0` |  |
| `flood_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.88)` | color |
| `ink` | `vec4` | `vec4(0.043, 0.039, 0.071, 1.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
