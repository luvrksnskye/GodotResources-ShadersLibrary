# Dark Screen

Drains the light from the whole picture: everything dims, the edges sink into black and the area around `center` goes darkest.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `dark_screen.gdshader` | The shader. |
| `dark_screen_demo.tscn` | Demo scene for `dark_screen.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `dark_screen.gdshader`.
3. Use it on a full-screen `ColorRect` in a `CanvasLayer`. Animate `amount` from 0 to 1.
4. Open `dark_screen_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `amount` | `float` | `0.0` |  |
| `center` | `vec2` | `vec2(0.5, 0.5)` |  |
| `base_dim` | `float` | `0.38` |  |
| `near_dim` | `float` | `0.4` |  |
| `edge_dim` | `float` | `0.45` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
