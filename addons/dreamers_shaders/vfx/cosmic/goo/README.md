# Goo

Drops of black matter: pitch-black bodies with a cold glowing rim, so they read as blobs of void.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `goo.gdshader` | The shader. |
| `goo_demo.tscn` | Demo scene for `goo.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `goo.gdshader`.
3. Use it on spheres or blob meshes, for example as the draw pass of a `GPUParticles3D`.
4. Open `goo_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `rim_color` | `vec3` | `vec3(0.45, 0.62, 1.0)` | color |
| `rim_power` | `float` | `2.2` |  |
| `rim_emission` | `float` | `2.6` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
