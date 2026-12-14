# Tree Cards

Stylized tree crowns made of leaf cards. Each card is stored shrunk to its center with its size in vertex color, opens toward the camera, cuts its shape from the leaf mask (thicker with distance), fades when seen edge on and keeps the crown's round normals on both sides. Includes the bark and an opaque crown core that fills the gaps.

| | |
|---|---|
| Type | `spatial` shader, Shader include |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `core/includes/` |

## Files

| File | What it is |
|---|---|
| `tree_bark.gdshader` | Shader. |
| `tree_cards.gdshader` | Shader. |
| `tree_crown_core.gdshader` | Shader. |
| `tree_foliage.gdshaderinc` | Leaf-card code shared by the tree shaders. |
| `tree_bark_demo.tscn` | Demo scene for `tree_bark.gdshader`. |
| `tree_cards_demo.tscn` | Demo scene for `tree_cards.gdshader`. |
| `tree_crown_core_demo.tscn` | Demo scene for `tree_crown_core.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` for each shader you need (`tree_bark.gdshader`, `tree_cards.gdshader`, `tree_crown_core.gdshader`).
3. `tree_cards.gdshader` goes on the card mesh, `tree_crown_core.gdshader` on a rough inner mesh of the crown and `tree_bark.gdshader` on the trunk.
4. The card mesh must store each card collapsed to its center, with the card size in vertex color, because the shader rebuilds the quads in the vertex stage.
5. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
6. Open `tree_bark_demo.tscn`, `tree_cards_demo.tscn`, `tree_crown_core_demo.tscn` to see them running.

## Parameters

### `tree_bark.gdshader`

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_cloud_shadow` | `vec4` | `vec4(0.0, 0.012, 2.5, 0.42)` |  |
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |
| **Bark** | | | |
| `bark_tex` | `sampler2D` |  | color |
| `bark_tint` | `vec4` | `vec4(1.0, 0.96, 0.97, 1.0)` | color |
| `bark_brightness` | `float` | `1.0` | 0.5 to 2.0 |
| `bark_contrast` | `float` | `1.0` | 0.0 to 1.5 |
| `crown_dark` | `float` | `0.25` | 0.0 to 1.0 |
| `crown_start` | `float` | `9.0` |  |
| `crown_fade` | `float` | `8.0` |  |
| `hue_variation` | `float` | `0.05` | 0.0 to 0.3 |
| `value_variation` | `float` | `0.12` | 0.0 to 0.5 |
| **Light** | | | |
| `terminator_position` | `float` | `0.45` | 0.0 to 1.0 |
| `terminator_softness` | `float` | `0.28` | 0.0 to 0.5 |
| `shade_color` | `vec4` | `vec4(0.62, 0.48, 0.66, 1.0)` | color |
| `shade_lift` | `float` | `0.2` | 0.0 to 1.0 |
| `sky_response` | `float` | `0.8` | 0.0 to 1.0 |
| `sky_ambient` | `float` | `0.25` | 0.0 to 1.0 |
| `night_darken` | `float` | `0.35` | 0.0 to 1.0 |
| `golden_warmth` | `float` | `0.3` | 0.0 to 2.0 |
| `rim` | `float` | `0.25` | 0.0 to 2.0 |

### `tree_cards.gdshader`

<details>
<summary>51 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_cloud_shadow` | `vec4` | `vec4(0.0, 0.012, 2.5, 0.42)` |  |
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| `sky_moon_dir` | `vec3` | `vec3(-0.4, -0.7, 0.6)` |  |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |
| **Leaves** | | | |
| `leaf_mask` | `sampler2D` |  | default white |
| `leaf_light` | `vec4` | `vec4(0.98, 0.66, 0.66, 1.0)` | color |
| `leaf_dark` | `vec4` | `vec4(0.66, 0.32, 0.44, 1.0)` | color |
| `crown_height` | `float` | `35.0` |  |
| `crown_radius` | `float` | `23.0` |  |
| `height_gradient` | `float` | `0.45` | 0.0 to 1.0 |
| `card_variation` | `float` | `0.14` | 0.0 to 0.5 |
| `inner_shade` | `float` | `0.85` | 0.0 to 1.0 |
| `depth_darken` | `float` | `0.35` | 0.0 to 1.0 |
| **Light** | | | |
| `receive_shadow` | `float` | `0.45` | 0.0 to 1.0 |
| `terminator_position` | `float` | `0.48` | 0.0 to 1.0 |
| `terminator_softness` | `float` | `0.24` | 0.0 to 0.5 |
| `shade_color` | `vec4` | `vec4(0.78, 0.5, 0.8, 1.0)` | color |
| `shade_lift` | `float` | `0.12` | 0.0 to 1.0 |
| `transmit_color` | `vec4` | `vec4(1.0, 0.82, 0.74, 1.0)` | color |
| `transmit_strength` | `float` | `0.5` | 0.0 to 3.0 |
| `transmit_power` | `float` | `3.0` | 0.5 to 8.0 |
| `sky_response` | `float` | `0.8` | 0.0 to 1.0 |
| `sky_ambient` | `float` | `0.25` | 0.0 to 1.0 |
| `night_darken` | `float` | `0.35` | 0.0 to 1.0 |
| `golden_bathe` | `float` | `0.3` | 0.0 to 3.0 |
| `golden_backlight` | `float` | `0.5` | 0.0 to 4.0 |
| **Wind** | | | |
| `wind_direction` | `vec2` | `vec2(1.0, 0.35)` |  |
| `wind_strength` | `float` | `0.6` | 0.0 to 4.0 |
| `wind_speed` | `float` | `0.4` | 0.0 to 4.0 |
| `wind_scale` | `float` | `0.03` |  |
| `use_wind_texture` | `bool` | `false` |  |
| `wind_noise` | `sampler2D` |  | default black |
| `wind_lean` | `float` | `0.35` | 0.0 to 1.0 |
| `flutter_speed` | `float` | `3.2` | 0.0 to 10.0 |
| **Cards** | | | |
| `alpha_cut` | `float` | `0.5` | 0.0 to 1.0 |
| `billboard` | `float` | `1.0` | 0.0 to 1.0 |
| `card_roll` | `float` | `1.0` | 0.0 to 1.0 |
| `card_scale` | `float` | `1.0` | 0.2 to 3.0 |
| `card_size_norm` | `float` | `12.0` |  |
| `distance_grow` | `float` | `0.5` | 0.0 to 2.0 |
| `distance_grow_start` | `float` | `25.0` |  |
| `distance_grow_range` | `float` | `150.0` |  |
| `far_keep` | `float` | `0.3` | 0.0 to 1.0 |
| `edge_fade_start` | `float` | `0.1` | 0.0 to 1.0 |
| `edge_fade_end` | `float` | `0.32` | 0.0 to 1.0 |
| `flutter` | `float` | `0.15` | 0.0 to 1.0 |
| `rim` | `float` | `0.3` | 0.0 to 2.0 |
| `moon_rim_color` | `vec4` | `vec4(0.62, 0.86, 1.0, 1.0)` | color |
| `moon_rim` | `float` | `0.2` | 0.0 to 1.0 |

</details>

### `tree_crown_core.gdshader`

<details>
<summary>54 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_cloud_shadow` | `vec4` | `vec4(0.0, 0.012, 2.5, 0.42)` |  |
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| `sky_moon_dir` | `vec3` | `vec3(-0.4, -0.7, 0.6)` |  |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |
| **Leaves** | | | |
| `leaf_mask` | `sampler2D` |  | default white |
| `leaf_light` | `vec4` | `vec4(0.98, 0.66, 0.66, 1.0)` | color |
| `leaf_dark` | `vec4` | `vec4(0.66, 0.32, 0.44, 1.0)` | color |
| `crown_height` | `float` | `35.0` |  |
| `crown_radius` | `float` | `23.0` |  |
| `height_gradient` | `float` | `0.45` | 0.0 to 1.0 |
| `card_variation` | `float` | `0.14` | 0.0 to 0.5 |
| `inner_shade` | `float` | `0.85` | 0.0 to 1.0 |
| `depth_darken` | `float` | `0.35` | 0.0 to 1.0 |
| **Light** | | | |
| `receive_shadow` | `float` | `0.45` | 0.0 to 1.0 |
| `terminator_position` | `float` | `0.48` | 0.0 to 1.0 |
| `terminator_softness` | `float` | `0.24` | 0.0 to 0.5 |
| `shade_color` | `vec4` | `vec4(0.78, 0.5, 0.8, 1.0)` | color |
| `shade_lift` | `float` | `0.12` | 0.0 to 1.0 |
| `transmit_color` | `vec4` | `vec4(1.0, 0.82, 0.74, 1.0)` | color |
| `transmit_strength` | `float` | `0.5` | 0.0 to 3.0 |
| `transmit_power` | `float` | `3.0` | 0.5 to 8.0 |
| `sky_response` | `float` | `0.8` | 0.0 to 1.0 |
| `sky_ambient` | `float` | `0.25` | 0.0 to 1.0 |
| `night_darken` | `float` | `0.35` | 0.0 to 1.0 |
| `golden_bathe` | `float` | `0.3` | 0.0 to 3.0 |
| `golden_backlight` | `float` | `0.5` | 0.0 to 4.0 |
| **Wind** | | | |
| `wind_direction` | `vec2` | `vec2(1.0, 0.35)` |  |
| `wind_strength` | `float` | `0.6` | 0.0 to 4.0 |
| `wind_speed` | `float` | `0.4` | 0.0 to 4.0 |
| `wind_scale` | `float` | `0.03` |  |
| `use_wind_texture` | `bool` | `false` |  |
| `wind_noise` | `sampler2D` |  | default black |
| `wind_lean` | `float` | `0.35` | 0.0 to 1.0 |
| `flutter_speed` | `float` | `3.2` | 0.0 to 10.0 |
| **Cards** | | | |
| `alpha_cut` | `float` | `0.5` | 0.0 to 1.0 |
| `billboard` | `float` | `1.0` | 0.0 to 1.0 |
| `card_roll` | `float` | `1.0` | 0.0 to 1.0 |
| `card_scale` | `float` | `1.0` | 0.2 to 3.0 |
| `card_size_norm` | `float` | `12.0` |  |
| `distance_grow` | `float` | `0.5` | 0.0 to 2.0 |
| `distance_grow_start` | `float` | `25.0` |  |
| `distance_grow_range` | `float` | `150.0` |  |
| `far_keep` | `float` | `0.3` | 0.0 to 1.0 |
| `edge_fade_start` | `float` | `0.1` | 0.0 to 1.0 |
| `edge_fade_end` | `float` | `0.32` | 0.0 to 1.0 |
| `flutter` | `float` | `0.15` | 0.0 to 1.0 |
| `rim` | `float` | `0.3` | 0.0 to 2.0 |
| `moon_rim_color` | `vec4` | `vec4(0.62, 0.86, 1.0, 1.0)` | color |
| `moon_rim` | `float` | `0.2` | 0.0 to 1.0 |
| **Core** | | | |
| `core_pattern` | `float` | `0.25` | 0.0 to 1.0 |
| `core_pattern_scale` | `float` | `0.12` |  |
| `core_edge` | `float` | `0.5` | 0.0 to 1.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
