# Uber VFX

One shader body for most combat effects: a scrolling masked texture colored by a palette ramp, dissolve with a glowing edge, distortion, soft contact with geometry, fresnel, polar mapping, flipbooks and billboarding, all driven over each particle's life. `uber_add` blends additively and `uber_alpha` with alpha.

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
| `uber_add.gdshader` | Shader. |
| `uber_alpha.gdshader` | Shader. |
| `uber.gdshaderinc` | The shared body of both uber shaders. |
| `uber_add_demo.tscn` | Demo scene for `uber_add.gdshader`. |
| `uber_alpha_demo.tscn` | Demo scene for `uber_alpha.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` for each shader you need (`uber_add.gdshader`, `uber_alpha.gdshader`).
3. Use `uber_add.gdshader` for glows and `uber_alpha.gdshader` for smoke and dark effects, on quads, cylinders or any mesh, alone or as the draw pass of a `GPUParticles3D`.
4. Assign textures to `base_tex`, `ramp_tex`, `mask_tex`, `dissolve_tex` and `distort_tex` as needed.
5. Leave `progress` at -1 inside a GPUParticles3D and each particle reads its life from `INSTANCE_CUSTOM.y`; set it from 0 to 1 to drive a single mesh by hand.
6. Open `uber_add_demo.tscn`, `uber_alpha_demo.tscn` to see them running.

## Parameters

### `uber_add.gdshader`

<details>
<summary>47 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| `progress` | `float` | `-1.0` | per instance, -1.0 to 1.0 |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |
| **shape** | | | |
| `billboard` | `int` | `0` | 0 to 2 |
| `swap_uv` | `bool` | `false` |  |
| `polar` | `bool` | `false` |  |
| `flipbook` | `ivec2` | `ivec2(1, 1)` |  |
| **base** | | | |
| `base_tex` | `sampler2D` |  | default white |
| `base_channel` | `int` | `0` | 0 to 3 |
| `base_tiling` | `vec2` | `vec2(1.0)` |  |
| `base_offset` | `vec2` | `vec2(0.0)` |  |
| `base_scroll` | `vec2` | `vec2(0.0)` |  |
| `base_scroll_over_life` | `vec2` | `vec2(0.0)` |  |
| `black_point` | `float` | `0.0` | 0.0 to 0.9 |
| `contrast` | `float` | `1.0` | 0.1 to 8.0 |
| **color** | | | |
| `use_base_color` | `bool` | `false` |  |
| `ramp_tex` | `sampler2D` |  | color, default white |
| `ramp_shift` | `float` | `0.0` | -1.0 to 1.0 |
| `tint` | `vec4` | `vec4(1.0)` | color |
| `emission` | `float` | `2.0` | 0.0 to 16.0 |
| **alpha** | | | |
| `alpha` | `float` | `1.0` | 0.0 to 4.0 |
| `alpha_contrast` | `float` | `1.0` | 0.1 to 8.0 |
| `mask_tex` | `sampler2D` |  | default white |
| `edge_fade` | `float` | `-1.0` | -1.0 to 0.5 |
| `vertical_fade` | `vec2` | `vec2(0.0)` |  |
| `soft_distance` | `float` | `0.3` | 0.0 to 4.0 |
| `fresnel_power` | `float` | `0.0` | 0.0 to 8.0 |
| `fresnel_invert` | `bool` | `false` |  |
| **dissolve** | | | |
| `dissolve_tex` | `sampler2D` |  | default white |
| `dissolve_channel` | `int` | `1` | 0 to 3 |
| `dissolve_tiling` | `vec2` | `vec2(1.0)` |  |
| `dissolve_scroll` | `vec2` | `vec2(0.0)` |  |
| `dissolve` | `float` | `0.0` | 0.0 to 1.0 |
| `dissolve_over_life` | `float` | `0.0` | 0.0 to 1.0 |
| `dissolve_life_start` | `float` | `0.3` | 0.0 to 1.0 |
| `dissolve_hardness` | `float` | `8.0` | 1.0 to 64.0 |
| `edge_width` | `float` | `0.06` | 0.0 to 0.5 |
| `edge_color` | `vec4` | `vec4(1.0, 0.7, 0.9, 1.0)` | color |
| **distortion** | | | |
| `distort_tex` | `sampler2D` |  | normal map |
| `distort_tiling` | `vec2` | `vec2(1.0)` |  |
| `distort_scroll` | `vec2` | `vec2(0.0)` |  |
| `distort` | `float` | `0.0` | -0.5 to 0.5 |
| **reveal** | | | |
| `reveal_axis` | `int` | `0` | 0 to 2 |
| `reveal_flip` | `bool` | `false` |  |
| `reveal_end` | `float` | `0.4` | 0.01 to 1.0 |
| `erase_start` | `float` | `0.35` | 0.0 to 1.0 |
| `reveal_softness` | `float` | `0.12` | 0.0 to 0.5 |

</details>

### `uber_alpha.gdshader`

<details>
<summary>47 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.45` | 0.0 to 1.0 |
| `progress` | `float` | `-1.0` | per instance, -1.0 to 1.0 |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |
| **shape** | | | |
| `billboard` | `int` | `0` | 0 to 2 |
| `swap_uv` | `bool` | `false` |  |
| `polar` | `bool` | `false` |  |
| `flipbook` | `ivec2` | `ivec2(1, 1)` |  |
| **base** | | | |
| `base_tex` | `sampler2D` |  | default white |
| `base_channel` | `int` | `0` | 0 to 3 |
| `base_tiling` | `vec2` | `vec2(1.0)` |  |
| `base_offset` | `vec2` | `vec2(0.0)` |  |
| `base_scroll` | `vec2` | `vec2(0.0)` |  |
| `base_scroll_over_life` | `vec2` | `vec2(0.0)` |  |
| `black_point` | `float` | `0.0` | 0.0 to 0.9 |
| `contrast` | `float` | `1.0` | 0.1 to 8.0 |
| **color** | | | |
| `use_base_color` | `bool` | `false` |  |
| `ramp_tex` | `sampler2D` |  | color, default white |
| `ramp_shift` | `float` | `0.0` | -1.0 to 1.0 |
| `tint` | `vec4` | `vec4(1.0)` | color |
| `emission` | `float` | `2.0` | 0.0 to 16.0 |
| **alpha** | | | |
| `alpha` | `float` | `1.0` | 0.0 to 4.0 |
| `alpha_contrast` | `float` | `1.0` | 0.1 to 8.0 |
| `mask_tex` | `sampler2D` |  | default white |
| `edge_fade` | `float` | `-1.0` | -1.0 to 0.5 |
| `vertical_fade` | `vec2` | `vec2(0.0)` |  |
| `soft_distance` | `float` | `0.3` | 0.0 to 4.0 |
| `fresnel_power` | `float` | `0.0` | 0.0 to 8.0 |
| `fresnel_invert` | `bool` | `false` |  |
| **dissolve** | | | |
| `dissolve_tex` | `sampler2D` |  | default white |
| `dissolve_channel` | `int` | `1` | 0 to 3 |
| `dissolve_tiling` | `vec2` | `vec2(1.0)` |  |
| `dissolve_scroll` | `vec2` | `vec2(0.0)` |  |
| `dissolve` | `float` | `0.0` | 0.0 to 1.0 |
| `dissolve_over_life` | `float` | `0.0` | 0.0 to 1.0 |
| `dissolve_life_start` | `float` | `0.3` | 0.0 to 1.0 |
| `dissolve_hardness` | `float` | `8.0` | 1.0 to 64.0 |
| `edge_width` | `float` | `0.06` | 0.0 to 0.5 |
| `edge_color` | `vec4` | `vec4(1.0, 0.7, 0.9, 1.0)` | color |
| **distortion** | | | |
| `distort_tex` | `sampler2D` |  | normal map |
| `distort_tiling` | `vec2` | `vec2(1.0)` |  |
| `distort_scroll` | `vec2` | `vec2(0.0)` |  |
| `distort` | `float` | `0.0` | -0.5 to 0.5 |
| **reveal** | | | |
| `reveal_axis` | `int` | `0` | 0 to 2 |
| `reveal_flip` | `bool` | `false` |  |
| `reveal_end` | `float` | `0.4` | 0.01 to 1.0 |
| `erase_start` | `float` | `0.35` | 0.0 to 1.0 |
| `reveal_softness` | `float` | `0.12` | 0.0 to 0.5 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
