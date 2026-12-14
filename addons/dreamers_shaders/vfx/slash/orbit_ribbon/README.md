# Orbit Ribbon

A ribbon of light whipping around a center: a blazing white head, a pink-to-violet tail that thins and fades, and a body that waves in and out of its orbit plane so it draws S-curves in 3D.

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
| `orbit_ribbon.gdshader` | The shader. |
| `orbit_ribbon_demo.tscn` | Demo scene for `orbit_ribbon.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `orbit_ribbon.gdshader`.
3. Use it on a ring strip mesh with UV.x around the ring.
4. `phase` and `fade` are per-instance uniforms.
5. Open `orbit_ribbon_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| `head_color` | `vec4` | `vec4(1.0, 0.95, 1.0, 1.0)` | color |
| `mid_color` | `vec4` | `vec4(1.0, 0.45, 0.8, 1.0)` | color |
| `tail_color` | `vec4` | `vec4(0.45, 0.35, 1.0, 1.0)` | color |
| `speed` | `float` | `0.55` |  |
| `length_frac` | `float` | `0.55` |  |
| `wave` | `float` | `0.22` |  |
| `wave_count` | `float` | `2.0` |  |
| `emission` | `float` | `4.0` |  |
| `phase` | `float` | `0.0` | per instance |
| `fade` | `float` | `1.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
