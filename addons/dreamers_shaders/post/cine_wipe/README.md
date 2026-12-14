# Cine Wipe

A graphic cut between shots: a slanted band of hard light with a split-color edge tears across the screen in a few frames.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `cine_wipe.gdshader` | The shader. |
| `cine_wipe_demo.tscn` | Demo scene for `cine_wipe.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `cine_wipe.gdshader`.
3. Use it on a full-screen `ColorRect` in a `CanvasLayer`. Animate `progress` from about -0.2 to 1.2; below 0 nothing is drawn.
4. Open `cine_wipe_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `progress` | `float` | `-1.0` |  |
| `angle` | `float` | `0.35` |  |
| `width` | `float` | `0.16` |  |
| `core` | `vec4` | `vec4(1.0, 0.95, 1.0, 1.0)` | color |
| `edge_a` | `vec4` | `vec4(1.0, 0.3, 0.8, 1.0)` | color |
| `edge_b` | `vec4` | `vec4(0.4, 0.6, 1.0, 1.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
