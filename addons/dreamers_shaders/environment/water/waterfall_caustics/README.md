# Waterfall Caustics

Radial caustics that expand from a waterfall's impact point, with Voronoi cell detail on the edges so each ring bubbles instead of being a clean circle.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `waterfall_caustics.gdshader` | The shader. |
| `waterfall_caustics_demo.tscn` | Demo scene for `waterfall_caustics.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `waterfall_caustics.gdshader`.
3. Use it on a horizontal plane the size of the pool, slightly above the water surface. `impact_uv` is where the fall hits.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `waterfall_caustics_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **sky** | | | |
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| **color** | | | |
| `caustics_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `base_color` | `vec4` | `vec4(0.62, 0.88, 0.98, 1.0)` | color |
| `brightness` | `float` | `1.6` | 0.5 to 4.0 |
| `sky_tint_strength` | `float` | `0.4` | 0.0 to 1.0 |
| **palettes** | | | |
| `base_dawn` | `vec4` | `vec4(0.85, 0.72, 0.78, 1.0)` | color |
| `base_noon` | `vec4` | `vec4(0.62, 0.88, 0.98, 1.0)` | color |
| `base_dusk` | `vec4` | `vec4(0.78, 0.55, 0.72, 1.0)` | color |
| `base_night` | `vec4` | `vec4(0.18, 0.28, 0.55, 1.0)` | color |
| **impact** | | | |
| `impact_uv` | `vec2` | `vec2(0.5, 0.5)` |  |
| `max_radius` | `float` | `0.85` | 0.1 to 1.5 |
| `expansion_speed` | `float` | `0.55` | 0.0 to 5.0 |
| `edge_falloff` | `float` | `2.5` | 0.5 to 8.0 |
| **rings** | | | |
| `rings_density` | `float` | `14.0` | 2.0 to 40.0 |
| `rings_sharpness` | `float` | `3.5` | 0.5 to 8.0 |
| `rings_quantize` | `float` | `0.4` | 0.0 to 1.0 |
| **voronoi** | | | |
| `voronoi_scale` | `float` | `9.0` | 1.0 to 40.0 |
| `voronoi_smoothness` | `float` | `0.5` | 0.0 to 2.0 |
| `voronoi_strength` | `float` | `0.85` | 0.0 to 2.0 |
| `voronoi_rotation_speed` | `float` | `0.4` | 0.0 to 3.0 |
| **secondary** | | | |
| `movement_texture` | `sampler2D` |  | color |
| `secondary_tiling` | `vec2` | `vec2(4.0, 4.0)` |  |
| `secondary_strength` | `float` | `0.7` | 0.0 to 2.0 |
| `secondary_speed` | `vec2` | `vec2(0.2, 0.3)` |  |
| **depth fade** | | | |
| `fade_distance` | `float` | `0.5` | 0.0 to 5.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
