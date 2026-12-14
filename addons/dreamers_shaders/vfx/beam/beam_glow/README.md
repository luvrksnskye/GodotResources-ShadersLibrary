# Beam Glow

Additive glows for a beam, as camera-facing cards or flat: a soft orb, a four-point sparkle, a ring (with optional spikes), a soft dot for particles and a thin vertical flash line.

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
| `beam_glow.gdshader` | The shader. |
| `beam_glow_demo.tscn` | Demo scene for `beam_glow.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `beam_glow.gdshader`.
3. Use it on a quad. `shape` picks the glow (0 to 5); `billboard` turns the card toward the camera.
4. Open `beam_glow_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `shape` | `int` | `0` | 0 to 5 |
| `billboard` | `bool` | `true` |  |
| `core` | `vec3` | `vec3(1.0, 0.96, 0.9)` | color |
| `tint` | `vec3` | `vec3(0.25, 0.6, 1.0)` | color |
| `energy` | `float` | `4.0` |  |
| `alpha` | `float` | `1.0` |  |
| `ring_width` | `float` | `0.08` |  |
| `ring_radius` | `float` | `0.42` |  |
| `spikes` | `float` | `0.0` |  |
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
