# LED Screen

An LED face screen that shows one cell of a face atlas: lit pixels bleed a soft glow into the dark around them, a new face takes over pixel by pixel in random order with a spark at the changing front, stray pixels twinkle, a slow scan line drifts down, and the glow adapts to day and night.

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
| `led_screen.gdshader` | The shader. |
| `led_screen_demo.tscn` | Demo scene for `led_screen.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `led_screen.gdshader`.
3. Assign the face atlas to `face_atlas`. `face_index` picks the cell; set `face_prev` to the old cell and animate `face_blend` from 0 to 1 to switch faces. These are per-instance uniforms, like `excite`.
4. Open `led_screen_demo.tscn` to see it running.

## Parameters

<details>
<summary>49 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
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
| `scene_key_irr` | `float` | `0.45` |  |
| `use_sky_sun` | `bool` | `false` |  |
| `sun_dir_points_to_light` | `bool` | `false` |  |
| `sky_sun_irr` | `float` | `1.0` |  |
| **Face** | | | |
| `face_atlas` | `sampler2D` |  | color, default black |
| `face_index` | `float` | `32.0` | per instance |
| `face_prev` | `float` | `32.0` | per instance |
| `face_blend` | `float` | `1.0` | per instance |
| `cell_inset` | `float` | `0.005859375` |  |
| `use_uv2` | `bool` | `true` |  |
| **LED** | | | |
| `pixel_size` | `float` | `0.007` |  |
| `pixel_gap` | `float` | `0.5` |  |
| `strength` | `float` | `9.2` |  |
| `dark_color` | `vec3` | `vec3(0.0252, 0.0168, 0.0497)` |  |
| `day_level` | `float` | `0.85` |  |
| `night_level` | `float` | `1.35` |  |
| `scan` | `float` | `0.12` |  |
| `excite_boost` | `float` | `1.2` |  |
| `excite` | `float` | `0.0` | per instance |
| **Glow** | | | |
| `halo_radius` | `float` | `0.012` |  |
| `halo_amount` | `float` | `0.16` |  |
| `spark_width` | `float` | `0.08` |  |
| `spark_amount` | `float` | `1.6` |  |
| `twinkle_chance` | `float` | `0.004` | 0.0 to 0.02 |
| `twinkle_amount` | `float` | `0.8` |  |
| **Mono Color** | | | |
| `color_val` | `float` | `1.0` | per instance |
| `mono_0` | `vec3` | `vec3(1.0, 0.0003, 0.0572)` |  |
| `mono_1` | `vec3` | `vec3(1.0, 0.0, 0.4254)` |  |
| `mono_2` | `vec3` | `vec3(0.4889, 0.0642, 1.0)` |  |
| `mono_3` | `vec3` | `vec3(0.0006, 0.5712, 1.0)` |  |
| `mono_4` | `vec3` | `vec3(1.0, 1.0, 1.0)` |  |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
