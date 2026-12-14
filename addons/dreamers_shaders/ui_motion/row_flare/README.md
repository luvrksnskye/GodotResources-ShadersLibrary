# Row Flare

Lights up one row of a menu: a liquid fill with a noise edge, veins, drops and a small spill, a plate, a flash, a glow around the row, streaks and sparks.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `ui_motion/ui_motion_timing/` |

## Files

| File | What it is |
|---|---|
| `row_flare.gdshader` | The shader. |
| `row_flare.gd` | `RowFlare` (ColorRect): plays the row flare over a rectangle. |
| `row_flare_demo.tscn` | Demo scene for `row_flare.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. `RowFlare` (`row_flare.gd`) plays the full animation: call `play(row_rect, ceremony)`, then `tick(delta, scale, origin)` every frame. It emits `flashed` at the flash and `done()` turns true at the end.
3. Use it on a `ColorRect` over the menu and set `frame` to its size in pixels. `row` is the row rectangle (x, y, width, height) in pixels.
4. Animate `fill`, `plate`, `flash`, `glow`, `streak` and `sparks`.
5. Open `row_flare_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `frame` | `vec2` | `vec2(800.0, 300.0)` |  |
| `row` | `vec4` | `vec4(200.0, 120.0, 400.0, 46.0)` |  |
| `fill` | `float` | `0.0` |  |
| `plate` | `float` | `0.0` |  |
| `flash` | `float` | `0.0` |  |
| `glow` | `float` | `0.0` |  |
| `streak` | `float` | `0.0` |  |
| `sparks` | `float` | `0.0` |  |
| `seed` | `float` | `0.0` |  |
| `white_col` | `vec4` | `vec4(1.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
