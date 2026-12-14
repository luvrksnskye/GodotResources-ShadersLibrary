# Rain Splash

A small unshaded splash sprite for rain drops hitting the ground, faded by the particle color alpha.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `rain_splash.gdshader` | The shader. |
| `rain_splash_demo.tscn` | Demo scene for `rain_splash.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `rain_splash.gdshader`.
3. Use it on a small quad as the draw pass of a `GPUParticles3D`.
4. Open `rain_splash_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `splash_color` | `vec4` | `vec4(0.85, 0.92, 1.0, 0.4)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
