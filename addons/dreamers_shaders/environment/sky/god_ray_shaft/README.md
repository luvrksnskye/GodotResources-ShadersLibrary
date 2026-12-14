# God Ray Shaft

A soft additive light shaft: brightest along its axis, faded along its length and at the edges, dimmed when seen head on, softened where it meets geometry and near the camera, with drifting dust in it.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `god_ray_shaft.gdshader` | The shader. |
| `god_ray_shaft_demo.tscn` | Demo scene for `god_ray_shaft.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `god_ray_shaft.gdshader`.
3. Use it on an open cone or cylinder. `GodRayShaft` in `addons/dreamers_sky` builds that mesh and aims it along the sun for you.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `god_ray_shaft_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| **godray color** | | | |
| `ray_color` | `vec4` | `vec4(1.0, 0.95, 0.75, 1.0)` | color |
| `intensity` | `float` | `1.5` | 0.0 to 10.0 |
| `invert_along` | `bool` | `false` |  |
| `length_falloff` | `float` | `1.6` | 0.1 to 6.0 |
| **godray soft** | | | |
| `edge_softness` | `float` | `0.45` | 0.0 to 1.0 |
| `head_on_fade` | `float` | `0.6` | 0.0 to 1.0 |
| `depth_fade_distance` | `float` | `2.5` | 0.01 to 20.0 |
| `camera_fade_near` | `float` | `1.0` | 0.01 to 20.0 |
| **godray dust** | | | |
| `dust_noise` | `sampler2D` |  | default white |
| `dust_scale` | `vec2` | `vec2(2.0, 1.0)` |  |
| `dust_scroll` | `vec2` | `vec2(0.0, -0.05)` |  |
| `dust_strength` | `float` | `0.35` | 0.0 to 1.0 |
| **godray time** | | | |
| `night_dim` | `float` | `0.85` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
