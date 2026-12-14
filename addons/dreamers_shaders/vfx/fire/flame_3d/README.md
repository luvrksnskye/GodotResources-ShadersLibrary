# Flame 3D

Chunky 3D fire: flame drops, ribbons and rings as real meshes whose vertices lick and wobble with noise (more toward the tip), white-hot at the heart and cooling through gold and coral into hot pink and magenta toward the edges, with a flowing flame texture and soft glowing silhouettes, burning away into holes from the tips.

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
| `flame_3d.gdshader` | The shader. |
| `flame_3d_demo.tscn` | Demo scene for `flame_3d.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `flame_3d.gdshader`.
3. Use it on flame-shaped meshes, spheres or rings, with noise textures in `noise_tex` and `flame_tex`.
4. Leave `progress` at -1 inside a GPUParticles3D and each particle reads its life from `INSTANCE_CUSTOM.y`; set it from 0 to 1 to drive a single mesh by hand.
5. Open `flame_3d_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.05` | 0.0 to 1.0 |
| `mode` | `int` | `0` | 0 to 2 |
| `noise_tex` | `sampler2D` |  | default white |
| `flame_tex` | `sampler2D` |  | default white |
| `deep` | `vec4` | `vec4(0.85, 0.21, 0.62, 1.0)` | color |
| `hot` | `vec4` | `vec4(1.0, 0.31, 0.545, 1.0)` | color |
| `warm` | `vec4` | `vec4(1.0, 0.56, 0.28, 1.0)` | color |
| `core` | `vec4` | `vec4(1.0, 0.95, 0.82, 1.0)` | color |
| `bands` | `vec3` | `vec3(0.16, 0.38, 0.66)` |  |
| `softness` | `float` | `0.07` |  |
| `rim` | `float` | `0.55` |  |
| `wobble` | `float` | `0.12` |  |
| `lick` | `float` | `0.18` |  |
| `fps` | `float` | `30.0` |  |
| `scroll` | `float` | `1.5` |  |
| `burn` | `float` | `1.0` |  |
| `glow` | `float` | `4.2` |  |
| `edge_glow` | `float` | `1.7` |  |
| `flare` | `float` | `2.6` |  |
| `heat_bias` | `float` | `0.0` |  |
| `progress` | `float` | `-1.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
