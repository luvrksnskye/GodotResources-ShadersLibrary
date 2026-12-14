# Toon Body Sway

Toon Body with plant wind: the mesh bends more toward the top, the head nods, gusts roll across and it breathes slowly. For toon flowers and plants.

| | |
|---|---|
| Type | `spatial` shader, Shader include |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `npr/toon_body/` |

## Files

| File | What it is |
|---|---|
| `toon_body_sway.gdshader` | The shader. |
| `sway.gdshaderinc` | Plant wind code. |
| `toon_body_sway_demo.tscn` | Demo scene for `toon_body_sway.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `toon_body_sway.gdshader`.
3. Set `plant_height` to the height of your mesh.
4. Open `toon_body_sway_demo.tscn` to see it running.

## Parameters

<details>
<summary>52 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Sway Bend** | | | |
| `plant_height` | `float` | `0.5` | 0.05 to 4.0 |
| `bend_exponent` | `float` | `1.4` | 0.5 to 4.0 |
| `use_vertex_color_mask` | `bool` | `false` |  |
| **Sway Head** | | | |
| `head_start_height` | `float` | `0.55` | 0.0 to 1.0 |
| `head_nod_strength` | `float` | `0.12` | 0.0 to 1.0 |
| `head_droop` | `float` | `0.05` | 0.0 to 0.5 |
| **Sway Wind** | | | |
| `wind_direction` | `vec2` | `vec2(1.0, 0.35)` |  |
| `wind_strength` | `float` | `0.14` | 0.0 to 2.0 |
| `wind_speed` | `float` | `1.7` | 0.0 to 10.0 |
| `wind_wavelength` | `float` | `6.0` | 0.5 to 40.0 |
| `gust_strength` | `float` | `0.22` | 0.0 to 2.0 |
| `gust_speed` | `float` | `0.7` | 0.0 to 5.0 |
| `gust_scale` | `float` | `0.12` | 0.005 to 1.0 |
| **Sway Petal** | | | |
| `flutter_strength` | `float` | `0.03` | 0.0 to 0.3 |
| `flutter_speed` | `float` | `9.0` | 0.0 to 24.0 |
| `breath_strength` | `float` | `0.015` | 0.0 to 0.2 |
| `breath_speed` | `float` | `1.1` | 0.0 to 6.0 |
| **Sway Stability** | | | |
| `length_preservation` | `float` | `0.5` | 0.0 to 1.0 |
| `instance_variation` | `float` | `1.0` | 0.0 to 1.0 |
| **Color** | | | |
| `albedo_tex` | `sampler2D` |  | color, default white |
| `base_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `alpha_from_albedo` | `bool` | `false` |  |
| **Normals** | | | |
| `normal_tex` | `sampler2D` |  | normal map |
| `normal_strength` | `float` | `0.0` | 0.0 to 2.0 |
| **Lighting** | | | |
| `light_tint_strength` | `float` | `0.5` | 0.0 to 1.0 |
| **Terminator** | | | |
| `terminator_position` | `float` | `0.555` | 0.0 to 1.0 |
| `terminator_hardness` | `float` | `0.7` | 0.0 to 1.0 |
| `terminator_gradient_enabled` | `bool` | `true` |  |
| `terminator_start_color` | `vec4` | `vec4(1.0, 0.956, 0.658, 1.0)` | color |
| `terminator_end_color` | `vec4` | `vec4(1.0, 0.896, 0.665, 1.0)` | color |
| `terminator_width` | `float` | `0.1` | 0.0 to 0.5 |
| **Subsurface Shadow** | | | |
| `sss_color` | `vec4` | `vec4(0.745, 0.509, 0.509, 1.0)` | color |
| `shadow_color` | `vec4` | `vec4(0.546, 0.597, 0.768, 1.0)` | color |
| `shadow_transition` | `float` | `0.3` | 0.0 to 1.0 |
| **Shadow Maps** | | | |
| `occlusion_tex` | `sampler2D` |  | default white |
| `unshaded_tex` | `sampler2D` |  | default black |
| **Metal Specular** | | | |
| `matcap_tex` | `sampler2D` |  | color, default white |
| `metallic_tex` | `sampler2D` |  | default black |
| `metal_matcap_color` | `vec4` | `vec4(0.5, 0.5, 0.5, 1.0)` | color |
| `metal_matcap_boost` | `float` | `2.0` | 0.0 to 4.0 |
| `specular_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `specular_intensity` | `float` | `0.0` | 0.0 to 5.0 |
| `specular_size` | `float` | `0.25` | 0.0 to 1.0 |
| **Emission** | | | |
| `emission_tex` | `sampler2D` |  | default black |
| `emission_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `emission_strength` | `float` | `0.0` | 0.0 to 50.0 |
| **Rim** | | | |
| `rim_enabled` | `bool` | `false` |  |
| `rim_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `rim_strength` | `float` | `0.6` | 0.0 to 4.0 |
| `rim_power` | `float` | `3.0` | 0.5 to 8.0 |
| **Opacity** | | | |
| `opacity_tex` | `sampler2D` |  | default white |
| `alpha_scissor` | `float` | `0.5` | 0.0 to 1.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
