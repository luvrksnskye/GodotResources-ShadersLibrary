# Toon Stepped

Stepped toon shading with a set number of light levels, a highlight band, a tint, an optional base texture and an optional ambient occlusion map.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `toon_stepped.gdshader` | The shader. |
| `toon_stepped_demo.tscn` | Demo scene for `toon_stepped.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `toon_stepped.gdshader`.
3. The lights are set as uniforms (`key_dir`, `fill_dir` and their colors), or taken from the scene with `use_scene_key`.
4. Open `toon_stepped_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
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
| `scene_key_irr` | `float` | `0.45` |  |
| `use_sky_sun` | `bool` | `false` |  |
| `sun_dir_points_to_light` | `bool` | `false` |  |
| `sky_sun_irr` | `float` | `1.0` |  |
| **Base** | | | |
| `use_base_tex` | `bool` | `true` |  |
| `base_tex` | `sampler2D` |  | color, default white |
| `base_color` | `vec3` | `vec3(1.0)` |  |
| **Toon** | | | |
| `levels` | `float` | `62.0` |  |
| `highlight_threshold` | `float` | `0.51` |  |
| `highlight_color` | `vec3` | `vec3(0.0556, 0.03, 0.1853)` |  |
| `shadow_color` | `vec3` | `vec3(0.3525, 0.106, 0.2308)` |  |
| `tint_color` | `vec3` | `vec3(0.6651, 0.3755, 0.6893)` |  |
| `tint_intensity` | `float` | `0.11` |  |
| `glossy_k` | `float` | `1.0` |  |
| `highlight_cut` | `float` | `0.18` |  |
| **AO** | | | |
| `use_ao` | `bool` | `true` |  |
| `ao_tex` | `sampler2D` |  | default white |
| `ao_opacity` | `float` | `0.6467` |  |
| `ao_threshold` | `float` | `0.75` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
