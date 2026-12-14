# Beam Smoke

Glowing exhaust puffs: noisy additive camera-facing puffs born hot orange that cool to a dim ember red and dissolve over their life.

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
| `beam_smoke.gdshader` | The shader. |
| `beam_smoke_demo.tscn` | Demo scene for `beam_smoke.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `beam_smoke.gdshader`.
3. Use it on a quad as the draw pass of a `GPUParticles3D`. It reads the particle life from `INSTANCE_CUSTOM`.
4. Open `beam_smoke_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `hot` | `vec3` | `vec3(1.0, 0.62, 0.32)` | color |
| `cool` | `vec3` | `vec3(0.35, 0.22, 0.2)` | color |
| `glow` | `float` | `2.5` |  |
| `density` | `float` | `0.75` |  |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
