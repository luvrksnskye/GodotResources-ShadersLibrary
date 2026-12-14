# Nebula Card

A far card of painted space cloud, gently warped by flowing noise.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `nebula_card.gdshader` | The shader. |
| `nebula_card_demo.tscn` | Demo scene for `nebula_card.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `nebula_card.gdshader`.
3. Use it on a large quad far from the camera and assign a painted nebula texture to `card`.
4. Open `nebula_card_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `card` | `sampler2D` |  | color |
| `brightness` | `float` | `1.0` |  |
| `opacity` | `float` | `1.0` |  |
| `flow` | `float` | `0.004` |  |
| `flow_speed` | `float` | `0.02` |  |
| `tint` | `vec3` | `vec3(1.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
