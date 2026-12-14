# Land Puff

A soft anime dust puff for landings: a lumpy round cloud lit from the key light side with a clean two-tone shade, feathered edges that melt into the ground, and noise that eats it apart from the edges as it ages.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `core/includes/` |

## Files

| File | What it is |
|---|---|
| `land_puff.gdshader` | The shader. |
| `land_puff_demo.tscn` | Demo scene for `land_puff.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `land_puff.gdshader`.
3. Use it on a camera-facing quad, alone or as the draw pass of a `GPUParticles3D`, with a noise texture in `noise_tex`.
4. Leave `progress` at -1 inside a GPUParticles3D and each particle reads its life from `INSTANCE_CUSTOM.y`; set it from 0 to 1 to drive a single mesh by hand.
5. `key_light_dir` should point toward your main light.
6. Open `land_puff_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `noise_tex` | `sampler2D` |  | default white |
| `lit_color` | `vec3` | `vec3(1.0, 0.97, 0.93)` | color |
| `shade_color` | `vec3` | `vec3(0.6, 0.58, 0.82)` | color |
| `rim_color` | `vec3` | `vec3(1.0, 1.0, 1.0)` | color |
| `opacity` | `float` | `0.8` | 0.0 to 1.0 |
| `edge_softness` | `float` | `0.16` | 0.01 to 0.5 |
| `lumps` | `float` | `0.45` | 0.0 to 1.0 |
| `cel` | `float` | `0.7` | 0.0 to 1.0 |
| `erode_start` | `float` | `0.35` | 0.0 to 1.0 |
| `soft_distance` | `float` | `0.35` | 0.0 to 2.0 |
| `sky_react` | `float` | `0.6` | 0.0 to 1.0 |
| `key_light_dir` | `vec3` | `vec3(0.4, 1.0, 0.3)` |  |
| `progress` | `float` | `-1.0` | per instance, -1.0 to 1.0 |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
