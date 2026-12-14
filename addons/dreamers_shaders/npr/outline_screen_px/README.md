# Outline Screen Px

An inverted-hull ink line as a next pass, pushed out a constant number of pixels on screen and only near the camera (it thins to nothing between `fade_start` and `fade_end`).

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `outline_screen_px.gdshader` | The shader. |
| `outline_screen_px_demo.tscn` | Demo scene for `outline_screen_px.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `outline_screen_px.gdshader`.
3. Add it as the *Next Pass* of the mesh's material.
4. Open `outline_screen_px_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `color` | `vec3` | `vec3(0.04, 0.05, 0.12)` | color |
| `width_px` | `float` | `1.6` |  |
| `fade_start` | `float` | `350.0` |  |
| `fade_end` | `float` | `1100.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
