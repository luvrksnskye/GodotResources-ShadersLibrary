# Space Stream

A glowing ribbon across open space: a camera-facing strip with a wide soft glow, a wavering ribbon of vertical curtains that drift and a bright heart, faded at both ends, shown only over open sky.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `space_stream.gdshader` | The shader. |
| `space_stream_demo.tscn` | Demo scene for `space_stream.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `space_stream.gdshader`.
3. Use it on a long strip mesh along the path you want. It uses world coordinates and hides wherever something is closer than `open_sky_distance`.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `space_stream_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `glow_tint` | `vec3` | `vec3(0.0685, 0.0497, 0.4793)` |  |
| `glow_high` | `vec3` | `vec3(0.1981, 0.1441, 0.7454)` |  |
| `ribbon_tint` | `vec3` | `vec3(0.3968, 0.3325, 1.0)` |  |
| `heart_tint` | `vec3` | `vec3(0.7758, 0.7305, 1.0)` |  |
| `glow_amount` | `float` | `0.2` |  |
| `ribbon_amount` | `float` | `0.75` |  |
| `heart_amount` | `float` | `1.3` |  |
| `curtain_scale` | `float` | `70.0` |  |
| `curtain_drift` | `float` | `-0.05` |  |
| `flow_speed` | `float` | `0.066` |  |
| `night_boost` | `float` | `0.0` |  |
| `open_sky_distance` | `float` | `60000.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
