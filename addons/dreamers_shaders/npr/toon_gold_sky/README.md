# Toon Gold Sky

Polished toon gold: toon light from a key and a fill, the sky reflected in bands (top and horizon colors, a bright horizon line and warm ground below), a sharp white-gold spot, a tiny sun glint by day, a cool moon glint at night and a gold rim. At night it darkens without losing its warmth.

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
| `toon_gold_sky.gdshader` | The shader. |
| `toon_gold_sky_demo.tscn` | Demo scene for `toon_gold_sky.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `toon_gold_sky.gdshader`.
3. The lights are set as uniforms (`key_dir`, `fill_dir` and their colors), or taken from the scene with `use_scene_key`.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `toon_gold_sky_demo.tscn` to see it running.

## Parameters

<details>
<summary>54 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_moon_dir` | `vec3` | `vec3(-0.4, -0.7, 0.6)` |  |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_light_k` | `float` | `0.7` | 0.0 to 1.0 |
| `night_hue_k` | `float` | `0.3` | 0.0 to 1.0 |
| `base_color` | `vec3` | `vec3(0.86, 0.58, 0.19)` |  |
| `shadow_color` | `vec3` | `vec3(0.357, 0.096, 0.085)` |  |
| `highlight_color` | `vec3` | `vec3(0.59, 0.408, 0.181)` |  |
| `rim_color` | `vec3` | `vec3(0.811, 0.305, 0.232)` |  |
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
| **Gold** | | | |
| `gold_light` | `vec3` | `vec3(1.0, 0.84, 0.42)` | color |
| `shine_color` | `vec3` | `vec3(1.0, 0.97, 0.86)` | color |
| `lit_edge` | `float` | `0.3` | -1.0 to 1.0 |
| `lit_soft` | `float` | `0.04` | 0.0 to 0.5 |
| **Reflection** | | | |
| `reflect_k` | `float` | `0.6` | 0.0 to 1.0 |
| `sky_hue_k` | `float` | `0.3` | 0.0 to 1.0 |
| `env_gain` | `float` | `1.5` | 0.5 to 3.0 |
| `horizon_y` | `float` | `-0.08` | -0.5 to 0.5 |
| `band_width` | `float` | `0.08` | 0.0 to 0.5 |
| `band_soft` | `float` | `0.02` | 0.001 to 0.2 |
| `ground_k` | `float` | `0.6` | 0.0 to 1.0 |
| `fresnel_k` | `float` | `0.5` | 0.0 to 1.0 |
| **Highlight** | | | |
| `spot_size` | `float` | `0.9` | 0.5 to 1.0 |
| `spot_soft` | `float` | `0.015` | 0.001 to 0.1 |
| `glint_size` | `float` | `0.992` | 0.9 to 1.0 |
| `glint_k` | `float` | `1.0` | 0.0 to 2.0 |
| `rim_ramp` | `vec2` | `vec2(0.62, 0.95)` |  |
| `rim_k` | `float` | `0.55` | 0.0 to 1.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
