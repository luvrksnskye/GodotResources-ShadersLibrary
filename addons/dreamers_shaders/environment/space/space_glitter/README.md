# Space Glitter

Glitter for open space: points of a constant size on screen (`quad_px`) with a soft round core and a gentle twinkle, shown only over open sky.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `space_glitter.gdshader` | The shader. |
| `space_glitter_demo.tscn` | Demo scene for `space_glitter.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `space_glitter.gdshader`.
3. Use it on a small quad as the draw pass of a `GPUParticles3D`.
4. It hides wherever the depth buffer has something closer than `open_sky_distance`.
5. Open `space_glitter_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `tint` | `vec3` | `vec3(0.5972, 0.552, 1.0)` |  |
| `quad_px` | `float` | `4.0` |  |
| `sigma_px` | `float` | `0.8` |  |
| `energy` | `float` | `0.38` |  |
| `px_per_rad` | `float` | `1832.64` |  |
| `twinkle` | `float` | `0.25` |  |
| `open_sky_distance` | `float` | `60000.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
