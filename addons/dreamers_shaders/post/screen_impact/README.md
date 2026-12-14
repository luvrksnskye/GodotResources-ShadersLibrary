# Screen Impact

A full-screen impact pass: radial blur and chromatic split around the point of impact, a motion blur that streaks the edges of the screen, a threshold silhouette frame, an ethereal pastel wash (bloom, light leak, prism fringe, star emblem), anime speed lines, crossing lines with a streak and an X flare, a flash and a vignette.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT (one pass adapted from CC0) |

## Files

| File | What it is |
|---|---|
| `screen_impact.gdshader` | The shader. |
| `screen_impact_demo.tscn` | Demo scene for `screen_impact.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `screen_impact.gdshader`.
3. Use it on a full-screen `ColorRect` in a `CanvasLayer`. Every effect starts off, so animate the ones you want from a script or an AnimationPlayer.
4. `center`, `speed_center`, `motion_center` and `cross_center` are positions in screen UV.
5. Open `screen_impact_demo.tscn` to see it running.

## Parameters

<details>
<summary>43 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `center` | `vec2` | `vec2(0.5, 0.5)` |  |
| `radial_blur` | `float` | `0.0` | 0.0 to 0.2 |
| `blur_samples` | `int` | `12` | 4 to 24 |
| `chroma` | `float` | `0.0` | 0.0 to 0.05 |
| `silhouette` | `float` | `0.0` | 0.0 to 1.0 |
| `threshold` | `float` | `0.45` | 0.0 to 1.0 |
| `smoothness` | `float` | `0.04` | 0.0 to 0.5 |
| `dark_color` | `vec4` | `vec4(0.03, 0.02, 0.08, 1.0)` | color |
| `light_color` | `vec4` | `vec4(1.0, 0.92, 0.98, 1.0)` | color |
| `invert` | `bool` | `false` |  |
| `invert_amount` | `float` | `0.0` | 0.0 to 1.0 |
| `ethereal` | `float` | `0.0` | 0.0 to 1.0 |
| `bloom_radius` | `float` | `0.012` |  |
| `bloom_threshold` | `float` | `0.72` |  |
| `shadow_tint` | `vec4` | `vec4(0.62, 0.52, 0.86, 1.0)` | color |
| `light_tint` | `vec4` | `vec4(1.0, 0.86, 0.96, 1.0)` | color |
| `leak_a` | `vec4` | `vec4(1.0, 0.55, 0.85, 1.0)` | color |
| `leak_b` | `vec4` | `vec4(0.6, 1.0, 0.9, 1.0)` | color |
| `prism` | `float` | `0.0` | 0.0 to 0.05 |
| `emblem_tex` | `sampler2D` |  | color, default transparent |
| `emblem` | `float` | `0.0` | 0.0 to 1.0 |
| `emblem_size` | `float` | `0.5` |  |
| `emblem_spin` | `float` | `0.0` |  |
| `flash_color` | `vec4` | `vec4(1.0, 0.8, 0.95, 1.0)` | color |
| `flash` | `float` | `0.0` | 0.0 to 1.0 |
| `vignette_color` | `vec4` | `vec4(0.12, 0.02, 0.2, 1.0)` | color |
| `vignette` | `float` | `0.0` | 0.0 to 1.0 |
| `speed_lines` | `float` | `0.0` | 0.0 to 1.0 |
| `speed_center` | `vec2` | `vec2(0.5, 0.45)` |  |
| `speed_color` | `vec4` | `vec4(0.85, 0.9, 1.0, 1.0)` | color |
| `speed_accent` | `vec4` | `vec4(1.0, 0.55, 0.85, 1.0)` | color |
| `speed_density` | `float` | `140.0` |  |
| `speed_blur` | `float` | `0.03` | 0.0 to 0.1 |
| `motion_blur` | `float` | `0.0` | 0.0 to 0.2 |
| `motion_center` | `vec2` | `vec2(0.5, 0.5)` |  |
| `motion_clear` | `float` | `0.16` |  |
| `motion_samples` | `int` | `10` | 4 to 16 |
| `cross_center` | `vec2` | `vec2(0.5, 0.5)` |  |
| `cross_color` | `vec4` | `vec4(1.0, 0.82, 0.38, 1.0)` | color |
| `cross_lines` | `float` | `0.0` | 0.0 to 1.0 |
| `cross_streak` | `float` | `0.0` | 0.0 to 1.0 |
| `cross_x` | `float` | `0.0` | 0.0 to 1.0 |
| `cross_spin` | `float` | `0.0` |  |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

The threshold silhouette pass is adapted from [Threshold - Silhouette effect (Impact frame)](https://godotshaders.com/shader/threshold-silohoutte-effect/) by **TTien63** (CC0).
