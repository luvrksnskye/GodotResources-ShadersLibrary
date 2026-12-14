# Waterfall Pool

The pool under a waterfall: flat water with a time-of-day palette, depth from the screen depth and the distance to the impact point, refraction, caustics, brush strokes and foam centered on the impact.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `waterfall_pool.gdshader` | The shader. |
| `waterfall_pool_demo.tscn` | Demo scene for `waterfall_pool.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `waterfall_pool.gdshader`.
3. Use it on a horizontal plane over a visible pool floor. `impact_uv` is where the fall hits.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `waterfall_pool_demo.tscn` to see it running.

## Parameters

<details>
<summary>77 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `palette_strength` | `float` | `0.85` | 0.0 to 1.0 |
| **sky** | | | |
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| `sky_night_strength` | `float` | `0.0` |  |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.00, 1.0)` | color |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| **textures** | | | |
| `water_texture` | `sampler2D` |  | color |
| `water_texture2` | `sampler2D` |  | color |
| `caustics_texture` | `sampler2D` |  | color, default white |
| `brush_texture` | `sampler2D` |  | color, default white |
| `foam_noise` | `sampler2D` |  | color, default white |
| `uv_scale_a` | `vec2` | `vec2(2.0, 2.0)` |  |
| `uv_scale_b` | `vec2` | `vec2(3.5, 3.5)` |  |
| `scroll_a` | `vec2` | `vec2(0.04, 0.02)` |  |
| `scroll_b` | `vec2` | `vec2(-0.03, 0.05)` |  |
| `texture_strength` | `float` | `0.45` | 0.0 to 1.0 |
| **flow** | | | |
| `flow_speed` | `float` | `1.0` | 0.0 to 4.0 |
| **palette dawn** | | | |
| `dawn_shallow` | `vec4` | `vec4(0.95, 0.88, 0.92, 1.0)` | color |
| `dawn_mid` | `vec4` | `vec4(0.78, 0.78, 0.92, 1.0)` | color |
| `dawn_deep` | `vec4` | `vec4(0.42, 0.50, 0.78, 1.0)` | color |
| **palette noon** | | | |
| `noon_shallow` | `vec4` | `vec4(0.78, 0.95, 1.00, 1.0)` | color |
| `noon_mid` | `vec4` | `vec4(0.42, 0.78, 0.92, 1.0)` | color |
| `noon_deep` | `vec4` | `vec4(0.10, 0.35, 0.72, 1.0)` | color |
| **palette dusk** | | | |
| `dusk_shallow` | `vec4` | `vec4(1.00, 0.78, 0.82, 1.0)` | color |
| `dusk_mid` | `vec4` | `vec4(0.78, 0.52, 0.78, 1.0)` | color |
| `dusk_deep` | `vec4` | `vec4(0.35, 0.22, 0.55, 1.0)` | color |
| **palette night** | | | |
| `night_shallow` | `vec4` | `vec4(0.42, 0.62, 0.85, 1.0)` | color |
| `night_mid` | `vec4` | `vec4(0.18, 0.28, 0.55, 1.0)` | color |
| `night_deep` | `vec4` | `vec4(0.04, 0.08, 0.20, 1.0)` | color |
| **depth** | | | |
| `depth_distance` | `float` | `4.5` | 0.1 to 20.0 |
| `depth_falloff` | `float` | `1.8` | 0.5 to 6.0 |
| `radial_depth_mix` | `float` | `0.45` | 0.0 to 1.0 |
| `impact_uv` | `vec2` | `vec2(0.5, 0.5)` |  |
| `impact_falloff` | `float` | `2.0` | 0.5 to 6.0 |
| **refraction** | | | |
| `refraction_strength` | `float` | `0.035` | 0.0 to 0.2 |
| `refraction_mix` | `float` | `0.55` | 0.0 to 1.0 |
| `absorption_tint` | `vec4` | `vec4(0.85, 0.65, 0.55, 1.0)` | color |
| `absorption_strength` | `float` | `0.25` | 0.0 to 1.0 |
| **surface** | | | |
| `normal_strength` | `float` | `0.50` | 0.0 to 2.0 |
| `normal_depth` | `float` | `0.45` | 0.0 to 1.0 |
| `roughness_uv` | `float` | `0.15` | 0.0 to 1.0 |
| `metallic_uv` | `float` | `0.05` | 0.0 to 1.0 |
| `specular_uv` | `float` | `0.55` | 0.0 to 1.0 |
| **sky reflection** | | | |
| `sky_reflection_strength` | `float` | `0.45` | 0.0 to 1.0 |
| `sky_reflection_fresnel_power` | `float` | `3.5` | 0.5 to 8.0 |
| `sky_reflection_zenith_mix` | `float` | `0.55` | 0.0 to 1.0 |
| `sky_reflection_distortion` | `float` | `0.06` | 0.0 to 0.3 |
| `sky_reflection_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| **caustics** | | | |
| `caustics_color` | `vec4` | `vec4(1.0, 0.96, 0.85, 1.0)` | color |
| `caustics_intensity` | `float` | `1.4` | 0.0 to 4.0 |
| `caustics_scale` | `float` | `3.5` | 0.5 to 12.0 |
| `caustics_speed` | `float` | `0.4` | 0.0 to 3.0 |
| `caustics_sharpness` | `float` | `2.2` | 0.5 to 6.0 |
| `caustics_shallow_bias` | `float` | `0.6` | 0.0 to 1.0 |
| **brush stroke** | | | |
| `brush_uv_scale` | `vec2` | `vec2(1.8, 1.8)` |  |
| `brush_scroll` | `vec2` | `vec2(0.02, -0.015)` |  |
| `brush_strength` | `float` | `0.40` | 0.0 to 1.0 |
| `brush_contrast` | `float` | `2.4` | 0.5 to 6.0 |
| `brush_threshold` | `float` | `0.45` | 0.0 to 1.0 |
| `brush_hard_edge` | `float` | `0.08` | 0.0 to 0.5 |
| `brush_tint_light` | `vec4` | `vec4(1.00, 1.00, 1.00, 1.0)` | color |
| `brush_tint_dark` | `vec4` | `vec4(0.55, 0.72, 0.95, 1.0)` | color |
| **impact foam** | | | |
| `foam_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `foam_radius` | `float` | `0.30` | 0.0 to 1.0 |
| `foam_intensity` | `float` | `1.4` | 0.0 to 3.0 |
| `foam_hard_step` | `float` | `0.55` | 0.0 to 1.0 |
| `foam_hard_soft` | `float` | `0.12` | 0.01 to 0.4 |
| `foam_pattern_scale` | `float` | `4.0` | 0.5 to 12.0 |
| `foam_pulse_speed` | `float` | `1.0` | 0.0 to 5.0 |
| `foam_pulse_amount` | `float` | `0.30` | 0.0 to 1.0 |
| **sparkles** | | | |
| `sparkle_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `sparkle_scale` | `float` | `4.0` | 0.1 to 10.0 |
| `sparkle_speed` | `float` | `0.8` | 0.0 to 5.0 |
| `sparkle_threshold` | `float` | `0.90` | 0.5 to 1.0 |
| `sparkle_intensity` | `float` | `1.0` | 0.0 to 5.0 |
| **quantize** | | | |
| `quantize_enabled` | `bool` | `false` |  |
| `quantize_steps` | `float` | `8.0` | 2.0 to 32.0 |
| `quantize_mix` | `float` | `0.55` | 0.0 to 1.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
