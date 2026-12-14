# Waterfall Mist

Dense mist for the base of a waterfall: dense at the bottom and airy on top, distorted by two scrolling noises, soft where it meets geometry, faintly self-lit, tinted by the sky and faded with distance.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `waterfall_mist.gdshader` | The shader. |
| `waterfall_mist_demo.tscn` | Demo scene for `waterfall_mist.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `waterfall_mist.gdshader`.
3. Use it on camera-facing quads in a `GPUParticles3D` for scattered mist, or on a large horizontal plane for low mist.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `waterfall_mist_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **color** | | | |
| `mist_color` | `vec4` | `vec4(0.95, 0.98, 1.0, 1.0)` | color |
| `mist_shadow_color` | `vec4` | `vec4(0.78, 0.88, 0.98, 1.0)` | color |
| `density` | `float` | `0.55` | 0.0 to 1.0 |
| `brightness` | `float` | `1.2` | 0.5 to 2.5 |
| **sky** | | | |
| `sky_phase_weights` | `vec4` | `vec4(0.0, 1.0, 0.0, 0.0)` |  |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_top_color` | `vec4` | `vec4(0.32, 0.62, 0.92, 1.0)` | color |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| **palettes** | | | |
| `mist_dawn` | `vec4` | `vec4(0.98, 0.88, 0.85, 1.0)` | color |
| `mist_noon` | `vec4` | `vec4(0.95, 0.98, 1.0, 1.0)` | color |
| `mist_dusk` | `vec4` | `vec4(0.95, 0.78, 0.82, 1.0)` | color |
| `mist_night` | `vec4` | `vec4(0.42, 0.55, 0.78, 1.0)` | color |
| **noise** | | | |
| `noise_texture` | `sampler2D` |  | color |
| `noise_tiling_a` | `vec2` | `vec2(0.6, 0.6)` |  |
| `noise_tiling_b` | `vec2` | `vec2(1.4, 1.4)` |  |
| `noise_speed_a` | `vec2` | `vec2(0.08, 0.04)` |  |
| `noise_speed_b` | `vec2` | `vec2(-0.06, 0.09)` |  |
| `noise_contrast` | `float` | `1.6` | 0.5 to 4.0 |
| **shape** | | | |
| `height_curve_strength` | `float` | `1.0` | 0.0 to 1.0 |
| `density_peak` | `float` | `0.3` | 0.0 to 1.0 |
| `profile_softness` | `float` | `0.35` | 0.05 to 0.6 |
| **soft particles** | | | |
| `soft_fade_distance` | `float` | `0.8` | 0.0 to 3.0 |
| **distance fade** | | | |
| `fade_start_distance` | `float` | `50.0` | 0.0 to 100.0 |
| `fade_end_distance` | `float` | `250.0` | 10.0 to 500.0 |
| **glow** | | | |
| `self_glow` | `float` | `0.25` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
