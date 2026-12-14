# Waterfall

A stylized giant waterfall in brush strokes: a foam texture over the water with a strong contrast remap that imitates hard round brush strokes, base foam built with a double smoothstep, a vertical palette from shallow to deep per time of day with per-band brush noise, optional color quantization, iridescence and a caustic rim.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `waterfall.gdshader` | The shader. |
| `waterfall_demo.tscn` | Demo scene for `waterfall.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `waterfall.gdshader`.
3. Use it on the waterfall mesh with UV.y running down the fall. Assign your water, foam and brush textures.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `waterfall_demo.tscn` to see it running.

## Parameters

<details>
<summary>140 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `palette_strength` | `float` | `0.55` | 0.0 to 1.0 |
| **sky** | | | |
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| `sky_night_strength` | `float` | `0.0` |  |
| `sky_deep_night_weight` | `float` | `0.0` |  |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.00, 1.0)` | color |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| **base textures** | | | |
| `base_color_texture` | `sampler2D` |  | color, default white |
| `water_texture` | `sampler2D` |  | color |
| `water_texture2` | `sampler2D` |  | color |
| `brush_texture` | `sampler2D` |  | color, default white |
| `uv_scale` | `vec2` | `vec2(1.0, 1.0)` |  |
| `uv_scale2` | `vec2` | `vec2(1.5, 1.5)` |  |
| `uv_scale3` | `vec2` | `vec2(0.6, 0.4)` |  |
| `scroll` | `vec2` | `vec2(0.0, -0.6)` |  |
| `scroll2` | `vec2` | `vec2(0.0, -0.9)` |  |
| `scroll3` | `vec2` | `vec2(0.0, -0.35)` |  |
| `overlay_alpha` | `float` | `1.0` | 0.0 to 1.0 |
| `macro_layer_strength` | `float` | `0.65` | 0.0 to 1.0 |
| **brush stroke** | | | |
| `brush_uv_scale` | `vec2` | `vec2(2.0, 4.0)` |  |
| `brush_scroll` | `vec2` | `vec2(0.0, -0.45)` |  |
| `brush_strength` | `float` | `0.55` | 0.0 to 1.0 |
| `brush_contrast` | `float` | `2.6` | 0.5 to 6.0 |
| `brush_threshold` | `float` | `0.42` | 0.0 to 1.0 |
| `brush_hard_edge` | `float` | `0.08` | 0.0 to 0.5 |
| `brush_tint_light` | `vec4` | `vec4(1.00, 1.00, 1.00, 1.0)` | color |
| `brush_tint_dark` | `vec4` | `vec4(0.55, 0.70, 0.92, 1.0)` | color |
| **displacement** | | | |
| `displacement_tut` | `sampler2D` |  |  |
| `uv_dis_scale` | `vec2` | `vec2(1.0, 1.0)` |  |
| `dis_scroll` | `vec2` | `vec2(0.0, -0.4)` |  |
| `displace_parameter` | `float` | `0.15` | -2.0 to 2.0 |
| **flow** | | | |
| `flow_direction` | `float` | `1.0` | -1.0 to 1.0 |
| `flow_speed` | `float` | `1.0` | 0.0 to 4.0 |
| `uv_flip_v` | `bool` | `false` |  |
| **palette dawn** | | | |
| `dawn_shallow` | `vec4` | `vec4(0.98, 0.92, 0.95, 1.0)` | color |
| `dawn_mid` | `vec4` | `vec4(0.85, 0.88, 0.96, 1.0)` | color |
| `dawn_deep` | `vec4` | `vec4(0.55, 0.65, 0.88, 1.0)` | color |
| **palette noon** | | | |
| `noon_shallow` | `vec4` | `vec4(0.92, 0.98, 1.00, 1.0)` | color |
| `noon_mid` | `vec4` | `vec4(0.62, 0.88, 0.96, 1.0)` | color |
| `noon_deep` | `vec4` | `vec4(0.30, 0.55, 0.85, 1.0)` | color |
| **palette dusk** | | | |
| `dusk_shallow` | `vec4` | `vec4(1.00, 0.88, 0.92, 1.0)` | color |
| `dusk_mid` | `vec4` | `vec4(0.92, 0.68, 0.85, 1.0)` | color |
| `dusk_deep` | `vec4` | `vec4(0.55, 0.42, 0.72, 1.0)` | color |
| **palette night** | | | |
| `night_shallow` | `vec4` | `vec4(0.72, 0.85, 0.98, 1.0)` | color |
| `night_mid` | `vec4` | `vec4(0.38, 0.48, 0.78, 1.0)` | color |
| `night_deep` | `vec4` | `vec4(0.10, 0.15, 0.32, 1.0)` | color |
| **quantize** | | | |
| `quantize_enabled` | `bool` | `false` |  |
| `quantize_steps` | `float` | `8.0` | 2.0 to 32.0 |
| `quantize_mix` | `float` | `0.65` | 0.0 to 1.0 |
| **iridescence** | | | |
| `irid_color_a` | `vec4` | `vec4(0.95, 0.78, 0.95, 1.0)` | color |
| `irid_color_b` | `vec4` | `vec4(0.75, 0.85, 1.00, 1.0)` | color |
| `irid_color_c` | `vec4` | `vec4(0.95, 0.95, 0.85, 1.0)` | color |
| `irid_strength` | `float` | `0.22` | 0.0 to 1.0 |
| `irid_power` | `float` | `3.0` | 1.0 to 8.0 |
| **sky reflection** | | | |
| `sky_reflection_strength` | `float` | `0.35` | 0.0 to 1.0 |
| `sky_reflection_fresnel_power` | `float` | `3.0` | 0.5 to 8.0 |
| `sky_reflection_zenith_mix` | `float` | `0.55` | 0.0 to 1.0 |
| `sky_reflection_distortion` | `float` | `0.05` | 0.0 to 0.3 |
| `sky_reflection_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| **refraction** | | | |
| `refraction_strength` | `float` | `0.025` | 0.0 to 0.2 |
| `refraction_mix` | `float` | `0.45` | 0.0 to 1.0 |
| `absorption_tint` | `vec4` | `vec4(0.85, 0.65, 0.55, 1.0)` | color |
| `absorption_strength` | `float` | `0.15` | 0.0 to 1.0 |
| **surface** | | | |
| `normal_strength` | `float` | `0.45` | 0.0 to 2.0 |
| `normal_depth` | `float` | `0.50` | 0.0 to 1.0 |
| `roughness_uv` | `float` | `0.20` | 0.0 to 1.0 |
| `metallic_uv` | `float` | `0.10` | 0.0 to 1.0 |
| `specular_uv` | `float` | `0.55` | 0.0 to 1.0 |
| **volumetric** | | | |
| `volume_dark_color` | `vec4` | `vec4(0.06, 0.10, 0.22, 1.0)` | color |
| `volume_darkness` | `float` | `0.55` | 0.0 to 1.0 |
| `volume_falloff` | `float` | `2.2` | 0.5 to 6.0 |
| `volume_edge_softness` | `float` | `0.18` | 0.0 to 0.5 |
| `volume_calm_boost` | `float` | `0.45` | 0.0 to 1.0 |
| **inner glows** | | | |
| `inner_glow_color` | `vec4` | `vec4(0.75, 0.92, 1.00, 1.0)` | color |
| `inner_glow_intensity` | `float` | `1.2` | 0.0 to 4.0 |
| `inner_glow_scale` | `float` | `3.5` | 0.5 to 12.0 |
| `inner_glow_speed` | `float` | `0.8` | 0.0 to 3.0 |
| `inner_glow_pulse_speed` | `float` | `1.5` | 0.0 to 5.0 |
| `inner_glow_threshold` | `float` | `0.55` | 0.0 to 1.0 |
| `inner_glow_sharpness` | `float` | `5.0` | 1.0 to 12.0 |
| `inner_glow_night_color` | `vec4` | `vec4(0.55, 0.78, 1.00, 1.0)` | color |
| **turbulence** | | | |
| `turbulence_strength` | `float` | `0.55` | 0.0 to 2.0 |
| `turbulence_scale` | `float` | `3.0` | 0.5 to 12.0 |
| `turbulence_speed` | `float` | `1.4` | 0.0 to 4.0 |
| `turbulence_contrast` | `float` | `1.8` | 0.5 to 4.0 |
| **mist** | | | |
| `mist_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `mist_base_strength` | `float` | `0.85` | 0.0 to 2.0 |
| `mist_base_height` | `float` | `0.22` | 0.0 to 0.5 |
| `mist_base_softness` | `float` | `0.18` | 0.05 to 0.5 |
| `mist_edge_strength` | `float` | `0.40` | 0.0 to 1.5 |
| `mist_noise_scale` | `float` | `3.0` | 0.5 to 12.0 |
| `mist_noise_speed` | `float` | `0.6` | 0.0 to 3.0 |
| **foam** | | | |
| `foam_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `foam_top_threshold` | `float` | `0.18` | 0.0 to 1.0 |
| `foam_top_softness` | `float` | `0.12` | 0.01 to 0.5 |
| `foam_top_intensity` | `float` | `1.0` | 0.0 to 3.0 |
| `foam_edge_width` | `float` | `0.06` | 0.0 to 0.4 |
| `foam_edge_intensity` | `float` | `0.6` | 0.0 to 3.0 |
| `foam_base_threshold` | `float` | `0.78` | 0.0 to 1.0 |
| `foam_base_softness` | `float` | `0.18` | 0.01 to 0.5 |
| `foam_base_intensity` | `float` | `1.4` | 0.0 to 3.0 |
| `foam_pattern_contrast` | `float` | `1.6` | 0.5 to 4.0 |
| `foam_hard_strength` | `float` | `0.65` | 0.0 to 1.0 |
| `foam_hard_step` | `float` | `0.55` | 0.0 to 1.0 |
| `foam_hard_softness` | `float` | `0.10` | 0.01 to 0.4 |
| **sparkles** | | | |
| `sparkle_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `sparkle_scale` | `float` | `3.5` | 0.1 to 10.0 |
| `sparkle_speed` | `float` | `1.2` | 0.0 to 5.0 |
| `sparkle_threshold` | `float` | `0.88` | 0.5 to 1.0 |
| `sparkle_intensity` | `float` | `1.2` | 0.0 to 5.0 |
| **crest highlights** | | | |
| `crest_highlights_enabled` | `bool` | `true` |  |
| `crest_highlight_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `crest_highlight_intensity` | `float` | `0.7` | 0.0 to 3.0 |
| `crest_highlight_threshold` | `float` | `0.55` | 0.0 to 1.0 |
| `crest_highlight_softness` | `float` | `0.18` | 0.01 to 0.5 |
| `crest_highlight_fresnel_bias` | `float` | `0.5` | 0.0 to 1.0 |
| **caustic rim** | | | |
| `caustic_rim_enabled` | `bool` | `true` |  |
| `caustic_rim_thickness` | `float` | `0.20` | 0.0 to 1.0 |
| `caustic_rim_sharpness` | `float` | `3.5` | 0.5 to 10.0 |
| `caustic_rim_intensity` | `float` | `1.4` | 0.0 to 3.0 |
| `caustic_rim_color` | `vec4` | `vec4(1.0, 0.98, 0.92, 1.0)` | color |
| `caustic_rim_pulse_speed` | `float` | `1.2` | 0.0 to 5.0 |
| `caustic_rim_pulse_amount` | `float` | `0.25` | 0.0 to 1.0 |
| **veining** | | | |
| `foam_noise` | `sampler2D` |  | color |
| `veining_strength` | `float` | `1.2` | 0.0 to 4.0 |
| `veining_color` | `vec4` | `vec4(1.0, 0.95, 0.92, 1.0)` | color |
| `veining_scale` | `float` | `4.0` | 0.5 to 20.0 |
| `veining_speed` | `float` | `0.18` | 0.0 to 1.0 |
| `veining_sharpness` | `float` | `4.5` | 1.0 to 12.0 |
| `veining_pulse_speed` | `float` | `1.3` | 0.0 to 5.0 |
| `veining_pulse_amount` | `float` | `0.40` | 0.0 to 1.0 |
| **bioluminescence** | | | |
| `bio_color` | `vec4` | `vec4(0.45, 0.95, 1.00, 1.0)` | color |
| `bio_intensity` | `float` | `0.0` | 0.0 to 3.0 |
| `bio_max_intensity` | `float` | `1.2` | 0.0 to 3.0 |
| `bio_threshold` | `float` | `0.6` | 0.0 to 1.0 |
| **ocean response** | | | |
| `ocean_height` | `float` | `0.0` |  |
| `ocean_blend_strength` | `float` | `0.65` | 0.0 to 1.0 |
| `ocean_blend_range` | `float` | `1.4` | 0.0 to 5.0 |
| `ocean_impact_foam_boost` | `float` | `1.6` | 0.0 to 3.0 |
| `ocean_impact_glow_color` | `vec4` | `vec4(1.0, 0.95, 0.88, 1.0)` | color |
| `ocean_impact_glow_intensity` | `float` | `1.8` | 0.0 to 5.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

The base layer rewrites a VisualShader setup (`waterfallvisualshader.tres`, `displacement_n_uvscroll.tres`) in shader code. Where that setup first came from is still being confirmed (see `TODO.md`).
