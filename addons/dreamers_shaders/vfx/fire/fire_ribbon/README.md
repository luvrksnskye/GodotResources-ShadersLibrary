# Fire Ribbon

A fire ribbon that orbits a character: a white-hot head, a body that cools from hot pink to violet and thins as it trails, a soft glow around it, and a ring that waves in and out of its orbit plane so it draws S-curves in 3D.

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
| `fire_ribbon.gdshader` | The shader. |
| `fire_ribbon_demo.tscn` | Demo scene for `fire_ribbon.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `fire_ribbon.gdshader`.
3. Use it on a ring strip mesh (a thin torus or a flat ring) with UV.x around the ring.
4. `head` (0 to 1 around the ring), `clock` (seconds) and `fade` are per-instance uniforms you drive from a script.
5. Open `fire_ribbon_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| `head_color` | `vec4` | `vec4(1.0, 0.96, 0.98, 1.0)` | color |
| `mid_color` | `vec4` | `vec4(1.0, 0.36, 0.66, 1.0)` | color |
| `tail_color` | `vec4` | `vec4(0.5, 0.36, 1.0, 1.0)` | color |
| `glow_color` | `vec4` | `vec4(0.55, 0.45, 1.0, 1.0)` | color |
| `length_frac` | `float` | `0.5` |  |
| `wave` | `float` | `0.12` |  |
| `wave_count` | `float` | `2.0` |  |
| `emission` | `float` | `4.5` |  |
| `head` | `float` | `0.0` | per instance |
| `clock` | `float` | `0.0` | per instance |
| `fade` | `float` | `1.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
