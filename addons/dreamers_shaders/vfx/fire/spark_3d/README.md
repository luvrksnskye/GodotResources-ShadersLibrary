# Spark 3D

Faceted 3D stars and ember diamonds that catch the light: a bright cream face turning to coral and pink along the facets that look away, glowing past white for the bloom.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `core/includes/` |

## Files

| File | What it is |
|---|---|
| `spark_3d.gdshader` | The shader. |
| `spark_3d_demo.tscn` | Demo scene for `spark_3d.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `spark_3d.gdshader`.
3. Use it on small faceted meshes, for example as the draw pass of a `GPUParticles3D`.
4. Open `spark_3d_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `core` | `vec4` | `vec4(1.0, 0.945, 0.855, 1.0)` | color |
| `edge_color` | `vec4` | `vec4(1.0, 0.478, 0.302, 1.0)` | color |
| `rim_color` | `vec4` | `vec4(1.0, 0.31, 0.545, 1.0)` | color |
| `glow` | `float` | `1.7` |  |
| `night_glow` | `float` | `1.6` |  |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
