# Ash

Ragged ash flakes that tumble as they fall, born glowing with a gold heart and a pink rim, cooling from the inside out so the burning stays on the rim and in the cracks for a while, then fading as grey and plum ash.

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
| `ash.gdshader` | The shader. |
| `ash_demo.tscn` | Demo scene for `ash.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `ash.gdshader`.
3. Use it on a small quad as the draw pass of a `GPUParticles3D`, with a noise texture in `noise_tex`.
4. Leave `progress` at -1 inside a GPUParticles3D and each particle reads its life from `INSTANCE_CUSTOM.y`; set it from 0 to 1 to drive a single mesh by hand.
5. Open `ash_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `noise_tex` | `sampler2D` |  | default white |
| `ash` | `vec4` | `vec4(0.42, 0.35, 0.42, 1.0)` | color |
| `ash_dark` | `vec4` | `vec4(0.17, 0.1, 0.17, 1.0)` | color |
| `rim` | `vec4` | `vec4(1.0, 0.31, 0.545, 1.0)` | color |
| `hot` | `vec4` | `vec4(1.0, 0.56, 0.32, 1.0)` | color |
| `core` | `vec4` | `vec4(1.0, 0.88, 0.64, 1.0)` | color |
| `glow` | `float` | `3.2` |  |
| `tumble` | `float` | `4.0` |  |
| `cool_time` | `float` | `0.6` |  |
| `sky_react` | `float` | `0.6` | 0.0 to 1.0 |
| `strength` | `float` | `1.0` | per instance |
| `progress` | `float` | `-1.0` | per instance, -1.0 to 1.0 |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
