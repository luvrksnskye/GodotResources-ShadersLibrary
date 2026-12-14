# Toon Body

A complete toon material for characters and props: a soft colored terminator, subsurface tint, cool shadow color, optional normal, occlusion, matcap, metal, specular, emission and rim, and alpha scissor for cut-outs.

| | |
|---|---|
| Type | `spatial` shader, Shader include |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `toon_body.gdshader` | The shader. |
| `toon_body.gdshaderinc` | Toon body code, shared with Toon Body Sway. |
| `toon_body_demo.tscn` | Demo scene for `toon_body.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `toon_body.gdshader`.
3. Every texture is optional; without them the material uses `base_color`.
4. Open `toon_body_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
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

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
