# Smoke Volume

Volumetric smoke: marches a few steps through an ellipsoid along each pixel's view ray, sampling a noise shaped into a ball that erodes over its life, with a short march toward the sky for self-shadowing, two flat tones, a fiery glow at the bottom while young and a rim where it is thin.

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
| `smoke_volume.gdshader` | The shader. |
| `smoke_volume.gd` | `SmokeVolume`: spawns self-freeing smoke puffs with a shared mesh, material and 3D noise. |
| `smoke_volume_demo.tscn` | Demo scene for `smoke_volume.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `smoke_volume.gdshader`.
3. `SmokeVolume.spawn(parent, position, size, seconds)` (`smoke_volume.gd`) creates a puff that grows, rises and frees itself; it builds the sphere mesh, the material and a seamless `NoiseTexture3D` for `density_tex` once and shares them. Call `SmokeVolume.prewarm()` at load to build them early.
4. To use the shader by hand, put it on a sphere of radius 0.5 (it draws the back faces, so it also works with the camera inside) and assign a seamless 3D noise to `density_tex`.
5. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
6. Open `smoke_volume_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.45` | 0.0 to 1.0 |
| `density_tex` | `sampler3D` |  | default white |
| `lit` | `vec4` | `vec4(0.66, 0.4, 0.64, 1.0)` | color |
| `shade` | `vec4` | `vec4(0.25, 0.09, 0.27, 1.0)` | color |
| `fire` | `vec4` | `vec4(1.0, 0.34, 0.55, 1.0)` | color |
| `hot` | `vec4` | `vec4(1.0, 0.82, 0.55, 1.0)` | color |
| `rim` | `vec4` | `vec4(1.0, 0.45, 0.68, 1.0)` | color |
| `density_scale` | `float` | `7.0` |  |
| `noise_scale` | `float` | `1.6` |  |
| `light_step` | `float` | `0.12` |  |
| `light_absorb` | `float` | `2.4` |  |
| `darkness` | `float` | `0.22` |  |
| `band` | `float` | `0.06` |  |
| `heat_glow` | `float` | `3.4` |  |
| `cool` | `float` | `0.45` |  |
| `rise` | `float` | `0.35` |  |
| `progress` | `float` | `0.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Technique learned from **[The Godot Shaders Bible](https://jettelly.com/store/the-godot-shaders-bible)** by Fabrizio Espíndola (Jettelly). If it helps you, the book is worth buying.
