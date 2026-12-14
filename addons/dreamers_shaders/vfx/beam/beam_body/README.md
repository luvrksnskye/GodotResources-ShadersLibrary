# Beam Body

The body of a big energy beam on a long cylinder: brightest where it faces you, fluid noise and thin streaks racing away from the muzzle, a white-hot core through orange to a pink edge, a flare at the muzzle and a break-up into pieces at the end.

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
| `beam_body.gdshader` | The shader. |
| `beam_body_demo.tscn` | Demo scene for `beam_body.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `beam_body.gdshader`.
3. Use it on a long open cylinder with UV.y along its length.
4. Open `beam_body_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `core` | `vec3` | `vec3(1.0, 0.97, 0.88)` | color |
| `body` | `vec3` | `vec3(1.0, 0.55, 0.18)` | color |
| `edge` | `vec3` | `vec3(1.0, 0.35, 0.55)` | color |
| `energy` | `float` | `6.0` |  |
| `alpha` | `float` | `1.0` |  |
| `softness` | `float` | `1.0` |  |
| `flow` | `float` | `12.0` |  |
| `stretch` | `float` | `0.004` |  |
| `lines` | `float` | `1.0` |  |
| `muzzle_flare` | `float` | `1.0` |  |
| `break_up` | `float` | `0.0` |  |
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
