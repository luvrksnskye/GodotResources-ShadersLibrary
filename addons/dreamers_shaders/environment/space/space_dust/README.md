# Space Dust

Bright dust drifting close to the camera: small camera-facing specks with a cross sparkle, lit with the sun's color, that fade in and out over their life.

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
| `space_dust.gdshader` | The shader. |
| `space_dust_demo.tscn` | Demo scene for `space_dust.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `space_dust.gdshader`.
3. Use it on a small quad as the draw pass of a `GPUParticles3D`.
4. Open `space_dust_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `tint` | `vec3` | `vec3(0.8, 0.82, 1.0)` | color |
| `energy` | `float` | `1.4` |  |
| `twinkle` | `float` | `0.4` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
