# Leaf Drift

A particle process shader for leaves that drift down through a box: wind, fall speed with air drag, side-to-side sway, turbulence, tumbling and a fade in and out.

| | |
|---|---|
| Type | `particles` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `leaf_drift.gdshader` | The shader. |
| `leaf_drift_demo.tscn` | Demo scene for `leaf_drift.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `leaf_drift.gdshader`.
3. Use it as the process material of a `GPUParticles3D`. A quad with `leaf_card.gdshader` makes a good draw pass.
4. `spawn_extents` and `spawn_offset` place the spawn box around the emitter.
5. Open `leaf_drift_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Spawn** | | | |
| `spawn_extents` | `vec3` | `vec3(3.0, 2.0, 3.0)` |  |
| `spawn_offset` | `vec3` | `vec3(0.0, 2.0, 0.0)` |  |
| **Motion** | | | |
| `wind_direction` | `vec3` | `vec3(1.0, -0.12, 0.4)` |  |
| `wind_strength` | `float` | `0.8` | 0.0 to 6.0 |
| `fall_speed` | `float` | `0.6` | 0.0 to 6.0 |
| `air_drag` | `float` | `2.2` | 0.1 to 12.0 |
| **Sway** | | | |
| `sway_frequency` | `float` | `1.6` | 0.0 to 8.0 |
| `sway_amplitude` | `float` | `1.1` | 0.0 to 4.0 |
| `turbulence_scale` | `float` | `0.35` | 0.01 to 2.0 |
| `turbulence_strength` | `float` | `0.9` | 0.0 to 4.0 |
| **Tumble** | | | |
| `tumble_speed_min` | `float` | `1.5` | 0.0 to 12.0 |
| `tumble_speed_max` | `float` | `5.0` | 0.0 to 12.0 |
| **Size** | | | |
| `size_min` | `float` | `0.12` | 0.01 to 4.0 |
| `size_max` | `float` | `0.24` | 0.01 to 4.0 |
| **Fade** | | | |
| `fade_in` | `float` | `0.12` | 0.001 to 1.0 |
| `fade_out` | `float` | `0.35` | 0.001 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
