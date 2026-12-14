# Clover

For hand-placed clover meshes. Works with textures that have no alpha channel (alpha comes from luminance against a black background), keeps the white brush strokes of the texture as painterly highlights, tints only the green areas in two tones, supports an optional detail texture on UV2, fakes light passing through the leaves and bends with wind without particles. One interactor position can push it aside.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `clover.gdshader` | The shader. |
| `clover_demo.tscn` | Demo scene for `clover.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `clover.gdshader`.
3. Assign your clover texture to `_albedo`.
4. Set `interactor_pos` from a script every frame to have a character push the clovers aside.
5. Open `clover_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `_albedo` | `sampler2D` |  | color |
| `_detail` | `sampler2D` |  | color, default white |
| `use_detail` | `bool` | `false` |  |
| `detail_strength` | `float` | `1.0` | 0.0 to 2.0 |
| `use_texture_alpha` | `bool` | `false` |  |
| `alpha_cutoff` | `float` | `0.15` | 0.0 to 1.0 |
| `alpha_smooth` | `float` | `0.05` | 0.0 to 0.3 |
| `uv_scale` | `vec2` | `vec2(1.0, 1.0)` |  |
| `uv_offset` | `vec2` | `vec2(0.0, 0.0)` |  |
| `uv_rotation_deg` | `float` | `0.0` | -180.0 to 180.0 |
| `triplanar_fallback` | `bool` | `false` |  |
| `triplanar_scale` | `float` | `1.0` |  |
| `tint_a` | `vec3` | `vec3(0.62, 0.82, 0.42)` | color |
| `tint_b` | `vec3` | `vec3(0.22, 0.50, 0.20)` | color |
| `tint_strength` | `float` | `0.75` | 0.0 to 1.0 |
| `white_preserve` | `float` | `0.85` | 0.0 to 1.0 |
| `instance_color_variation` | `float` | `0.4` | 0.0 to 1.0 |
| `saturation` | `float` | `1.05` | 0.0 to 2.0 |
| `brightness` | `float` | `1.0` | 0.0 to 2.0 |
| `roughness_val` | `float` | `0.85` | 0.0 to 1.0 |
| `specular_val` | `float` | `0.15` | 0.0 to 1.0 |
| `sss_color` | `vec3` | `vec3(0.85, 1.0, 0.55)` | color |
| `sss_strength` | `float` | `0.6` | 0.0 to 2.0 |
| `wind_amount` | `float` | `0.04` | 0.0 to 0.5 |
| `wind_speed` | `float` | `1.2` | 0.0 to 4.0 |
| `wind_angle_deg` | `float` | `45.0` | 0.0 to 360.0 |
| `wind_height_curve` | `float` | `1.5` | 0.0 to 4.0 |
| `interactor_pos` | `vec3` | `vec3(0.0, -9999.0, 0.0)` |  |
| `interactor_radius` | `float` | `0.0` | 0.0 to 5.0 |
| `interactor_squash` | `float` | `0.5` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
