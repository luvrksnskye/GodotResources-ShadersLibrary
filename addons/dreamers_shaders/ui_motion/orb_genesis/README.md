# Orb Genesis

Draws a ring with a soft halo, a filled disc and a round glow, for an orb that appears on screen.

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
| `orb_genesis.gdshader` | The shader. |
| `orb_genesis.gd` | `OrbGenesis` (ColorRect): plays the whole orb animation. |
| `orb_genesis_demo.tscn` | Demo scene for `orb_genesis.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. `OrbGenesis` (`orb_genesis.gd`) plays the full animation with its own timing: add it to your UI, call `restart()`, then `tick(delta)` every frame and `place(center, scale)` to position it.
3. Use it on a `ColorRect` and set `frame` to its size in pixels.
4. `ring` is (radius, width, alpha, halo) and `disc` is (radius, alpha, glow radius, glow alpha), with sizes in pixels. Animate them to grow the orb.
5. Open `orb_genesis_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `frame` | `vec2` | `vec2(640.0, 640.0)` |  |
| `ring` | `vec4` | `vec4(0.0)` |  |
| `disc` | `vec4` | `vec4(0.0)` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
