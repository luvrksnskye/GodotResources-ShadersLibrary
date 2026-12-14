# Noise Decal

A raymarched 3D noise volume projected onto whatever geometry it overlaps, for scorch, energy and ink marks on the ground.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT (adapted from CC0) |
| Needs | `core/includes/sdf_noise/` |

## Files

| File | What it is |
|---|---|
| `noise_decal.gdshader` | The shader. |
| `noise_decal_demo.tscn` | Demo scene for `noise_decal.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `noise_decal.gdshader`.
3. Use it on a `BoxMesh` that overlaps the ground; it draws the back faces and reads the depth.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material.
5. Open `noise_decal_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `col_distance_scale` | `float` | `1.0` |  |
| `col_near` | `vec3` | `vec3(1.0, 0.6, 0.9)` | color |
| `col_far` | `vec3` | `vec3(0.1, 0.05, 0.25)` | color |
| `emission_boost` | `float` | `2.0` |  |
| `noise_scale` | `float` | `1.0` |  |
| `detail` | `int` | `4` |  |
| `rough` | `float` | `0.5` |  |
| `inflate` | `float` | `0.1` |  |
| `smooth_fac` | `float` | `0.2` |  |
| `step_mult` | `float` | `1.0` |  |
| `drift` | `float` | `0.1` |  |
| `radius_start` | `float` | `0.12` |  |
| `radius_end` | `float` | `0.5` |  |
| `progress` | `float` | `0.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Adapted from [Raymarched 3D Noise Decal](https://godotshaders.com/shader/raymarched-3d-noise-decal/) by **Lateasusual** and [its fork](https://godotshaders.com/shader/raymarched-3d-noise-decal-fork/) by **graphific** (CC0).
