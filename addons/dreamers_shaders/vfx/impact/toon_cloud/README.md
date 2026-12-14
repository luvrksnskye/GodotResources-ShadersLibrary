# Toon Cloud

A cartoon blast cloud: a lumpy silhouette with a thin neon outline that shifts from warm white to pink to blue, filled with translucent violet smoke and specks of stars, boiling as it swells and breaking apart as it fades.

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
| `toon_cloud.gdshader` | The shader. |
| `toon_cloud_demo.tscn` | Demo scene for `toon_cloud.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `toon_cloud.gdshader`.
3. Use it on a camera-facing quad with a noise texture in `noise_tex`.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
5. Open `toon_cloud_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.45` | 0.0 to 1.0 |
| `noise_tex` | `sampler2D` |  | default white |
| `rim_warm` | `vec4` | `vec4(1.0, 0.95, 0.82, 1.0)` | color |
| `rim_pink` | `vec4` | `vec4(1.0, 0.42, 0.88, 1.0)` | color |
| `rim_blue` | `vec4` | `vec4(0.45, 0.62, 1.0, 1.0)` | color |
| `inner_color` | `vec4` | `vec4(0.32, 0.12, 0.72, 0.6)` | color |
| `lobes` | `float` | `10.0` |  |
| `outline_sharp` | `float` | `110.0` |  |
| `emission` | `float` | `1.7` |  |
| `progress` | `float` | `0.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
