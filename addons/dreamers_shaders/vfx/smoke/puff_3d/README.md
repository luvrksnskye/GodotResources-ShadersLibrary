# Puff 3D

Round 3D dust and smoke puffs: lumpy balls whose vertices bulge with noise, lit in two flat tones by the light's direction (a warm lit side and a lilac shadow) with a darker rim, eaten away into holes as they fade.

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
| `puff_3d.gdshader` | The shader. |
| `puff_3d_demo.tscn` | Demo scene for `puff_3d.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `puff_3d.gdshader`.
3. Use it on a sphere, alone or as the draw pass of a `GPUParticles3D`, with a noise texture in `noise_tex`.
4. Leave `progress` at -1 inside a GPUParticles3D and each particle reads its life from `INSTANCE_CUSTOM.y`; set it from 0 to 1 to drive a single mesh by hand.
5. Open `puff_3d_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.6` | 0.0 to 1.0 |
| `noise_tex` | `sampler2D` |  | default white |
| `lit` | `vec4` | `vec4(0.98, 0.9, 0.86, 1.0)` | color |
| `shade` | `vec4` | `vec4(0.7, 0.58, 0.78, 1.0)` | color |
| `rim_color` | `vec4` | `vec4(0.5, 0.42, 0.62, 1.0)` | color |
| `light_dir` | `vec3` | `vec3(-0.45, 0.8, 0.4)` |  |
| `lumps` | `float` | `0.3` |  |
| `rim` | `float` | `0.8` |  |
| `terminator` | `float` | `0.08` |  |
| `fps` | `float` | `15.0` |  |
| `progress` | `float` | `-1.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
