# Smoke 3D

Chunky 3D smoke puffs for big blasts: soft lumpy balls shaded with a hemispheric light (sky above, fire below, cooling to deep plum as they age), a glowing rim, soft dithered edges and a depth pre-pass so they sort among themselves, eaten away into holes whose borders glow while still hot.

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
| `smoke_3d.gdshader` | The shader. |
| `smoke_3d_demo.tscn` | Demo scene for `smoke_3d.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `smoke_3d.gdshader`.
3. Use it on a sphere, alone or as the draw pass of a `GPUParticles3D`, with a noise texture in `noise_tex`.
4. Leave `progress` at -1 inside a GPUParticles3D and each particle reads its life from `INSTANCE_CUSTOM.y`; set it from 0 to 1 to drive a single mesh by hand.
5. Open `smoke_3d_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.45` | 0.0 to 1.0 |
| `noise_tex` | `sampler2D` |  | default white |
| `sky` | `vec4` | `vec4(0.64, 0.38, 0.62, 1.0)` | color |
| `ground` | `vec4` | `vec4(0.2, 0.07, 0.22, 1.0)` | color |
| `fire` | `vec4` | `vec4(1.0, 0.36, 0.55, 1.0)` | color |
| `hot` | `vec4` | `vec4(1.0, 0.82, 0.55, 1.0)` | color |
| `ember` | `vec4` | `vec4(1.0, 0.45, 0.66, 1.0)` | color |
| `smoothness` | `float` | `0.3` | 0.0 to 0.5 |
| `heat_glow` | `float` | `3.2` |  |
| `edge_glow` | `float` | `2.4` |  |
| `rim_glow` | `float` | `1.1` |  |
| `lumps` | `float` | `0.16` |  |
| `opacity` | `float` | `0.95` |  |
| `fps` | `float` | `24.0` |  |
| `burn_start` | `float` | `0.3` |  |
| `cool` | `float` | `0.42` |  |
| `progress` | `float` | `-1.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Technique learned from **[The Godot Shaders Bible](https://jettelly.com/store/the-godot-shaders-bible)** by Fabrizio Espíndola (Jettelly). If it helps you, the book is worth buying.
