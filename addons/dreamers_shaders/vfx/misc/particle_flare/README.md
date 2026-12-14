# Particle Flare

A simple additive flare sprite with a tint, a hot core and a soft pulse.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `particle_flare.gdshader` | The shader. |
| `particle_flare_demo.tscn` | Demo scene for `particle_flare.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `particle_flare.gdshader`.
3. Use it on a camera-facing quad and assign a soft flare texture to `flare_texture`.
4. Open `particle_flare_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `flare_texture` | `sampler2D` |  | color |
| `flare_tint` | `vec4` | `vec4(0.75, 0.88, 1.00, 1.0)` | color |
| `flare_core` | `vec4` | `vec4(1.00, 1.00, 1.00, 1.0)` | color |
| `intensity` | `float` | `1.8` | 0.0 to 6.0 |
| `pulse_speed` | `float` | `1.4` |  |
| `pulse_amount` | `float` | `0.30` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
