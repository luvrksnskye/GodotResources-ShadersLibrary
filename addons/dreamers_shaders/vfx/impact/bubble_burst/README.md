# Bubble Burst

A refracting blast sphere: bends and blurs what is behind it with chromatic edges, glows at the rim and dissolves into lumpy smoke.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT (adapted from CC0) |
| Needs | `core/includes/`, `core/includes/sdf_noise/` |

## Files

| File | What it is |
|---|---|
| `bubble_burst.gdshader` | The shader. |
| `bubble_burst_demo.tscn` | Demo scene for `bubble_burst.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `bubble_burst.gdshader`.
3. Use it on a sphere.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material.
5. Open `bubble_burst_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.45` | 0.0 to 1.0 |
| `inner_color` | `vec4` | `vec4(0.55, 0.45, 1.0, 0.12)` | color |
| `contact_color` | `vec4` | `vec4(1.0, 0.75, 0.95, 1.0)` | color |
| `rim_color` | `vec3` | `vec3(1.0, 0.45, 0.8)` | color |
| `rim_intensity` | `float` | `1.6` | 0.0 to 4.0 |
| `rim_width` | `float` | `3.0` | 1.0 to 10.0 |
| `fresnel_sharpness` | `float` | `1.0` |  |
| `contact_threshold` | `float` | `0.2` |  |
| `distortion_strength` | `float` | `0.6` | 0.0 to 2.0 |
| `edge_distortion_power` | `float` | `2.5` | 1.0 to 5.0 |
| `chromatic_aberration` | `float` | `0.03` | 0.0 to 0.1 |
| `core_radius` | `float` | `0.3` | 0.0 to 1.0 |
| `core_darkness` | `float` | `0.5` | 0.0 to 1.0 |
| `blur_amount` | `float` | `3.0` | 0.0 to 10.0 |
| `blur_samples` | `int` | `8` | 4 to 16 |
| `noise_detail` | `int` | `4` | 1 to 8 |
| `noise_inflate` | `float` | `0.1` | 0.0 to 1.0 |
| `noise_speed` | `float` | `0.15` | 0.0 to 1.0 |
| `noise_scale_min` | `float` | `2.0` |  |
| `noise_scale_max` | `float` | `4.0` |  |
| `noise_rough_min` | `float` | `0.5` |  |
| `noise_rough_max` | `float` | `0.3` |  |
| `progress` | `float` | `0.0` | per instance, 0.0 to 1.0 |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Adapted from [Fresnel Bubble smoke (explosion)](https://godotshaders.com/shader/bubble-smoke-explosion/) by **TTien63** (CC0).
