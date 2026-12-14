# Toon Metal

Toon metal: a stepped shadow, a sharp eased highlight, a sheen and a facing rim.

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
| `toon_metal.gdshader` | The shader. |
| `toon_metal_demo.tscn` | Demo scene for `toon_metal.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `toon_metal.gdshader`.
3. The lights are set as uniforms (`key_dir`, `fill_dir` and their colors), or taken from the scene with `use_scene_key`.
4. Open `toon_metal_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `sky_light_k` | `float` | `0.7` | 0.0 to 1.0 |
| `base_color` | `vec3` | `vec3(0.86, 0.58, 0.19)` |  |
| `shadow_color` | `vec3` | `vec3(0.357, 0.096, 0.085)` |  |
| `highlight_color` | `vec3` | `vec3(0.59, 0.408, 0.181)` |  |
| `rim_color` | `vec3` | `vec3(0.811, 0.305, 0.232)` |  |
| `shadow_ramp_end` | `float` | `0.1203` |  |
| `shadow_ramp_start` | `float` | `0.1079` |  |
| `highlight_ramp` | `vec2` | `vec2(0.3237, 0.3983)` |  |
| `sheen_ramp` | `vec2` | `vec2(0.2656, 1.0)` |  |
| `sheen_max` | `float` | `0.6335` |  |
| `rim_ramp` | `vec2` | `vec2(0.6141, 0.9876)` |  |
| `spec_power` | `float` | `24.0` |  |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |
| **Light Rig** | | | |
| `irr_scale` | `float` | `1.0` |  |
| `sh_a0` | `vec3` | `vec3(0.29424, 0.35721, 0.51568)` |  |
| `sh_a1x` | `vec3` | `vec3(-0.01552, -0.02004, -0.02992)` |  |
| `sh_a1y` | `vec3` | `vec3(0.43453, 0.52802, 0.76311)` |  |
| `sh_a1z` | `vec3` | `vec3(-0.04453, -0.05429, -0.07744)` |  |
| `key_dir` | `vec3` | `vec3(-0.286, 0.648, -0.706)` |  |
| `key_color` | `vec3` | `vec3(1.0, 0.8546, 0.7)` |  |
| `key_irr` | `float` | `0.335` |  |
| `fill_dir` | `vec3` | `vec3(0.900, 0.410, -0.148)` |  |
| `fill_color` | `vec3` | `vec3(0.0, 0.0972, 1.0)` |  |
| `fill_irr` | `float` | `0.382` |  |
| `light_follows_model` | `bool` | `true` |  |
| `toon_key_dir` | `vec3` | `vec3(-0.4, 0.75, 0.55)` |  |
| `toon_key_color` | `vec4` | `vec4(1.0, 0.96, 0.92, 1.0)` | color |
| `use_scene_key` | `bool` | `false` |  |
| `use_scene_level` | `bool` | `true` |  |
| `scene_key_irr` | `float` | `0.45` |  |
| `use_sky_sun` | `bool` | `false` |  |
| `sun_dir_points_to_light` | `bool` | `false` |  |
| `sky_sun_irr` | `float` | `1.0` |  |
| **Face Shadow** | | | |
| `sky_shadow_k` | `float` | `0.85` | 0.0 to 1.0 |
| **Key Shadow** | | | |
| `key_shadow_bias` | `float` | `0.0` |  |
| `key_shadow_softness` | `float` | `0.04` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
