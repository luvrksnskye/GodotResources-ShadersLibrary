# Space Shatter

Cracks the space around a hit into glass shards that refract the world behind them, then blows every shard outward spinning in 3D.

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
| `space_shatter.gdshader` | The shader. |
| `shard_mesh.gd` | `ShardMesh` (MeshInstance3D): builds a shattered sphere or disc with the per-triangle data the shader needs. |
| `space_shatter_demo.tscn` | Demo scene for `space_shatter.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `space_shatter.gdshader`.
3. The shards need per-triangle data (center and seed in `CUSTOM0`, barycentric coordinates in vertex color). A `ShardMesh` node (`shard_mesh.gd`) builds a shattered sphere or disc for you; put the material in its *Material Override*.
4. Assign a color ramp to `ramp_tex`.
5. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. Animate it from 0 to 1 over about 0.75 s.
6. Open `space_shatter_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_react` | `float` | `0.45` | 0.0 to 1.0 |
| `ramp_tex` | `sampler2D` |  | color, default white |
| `spread` | `float` | `2.2` |  |
| `lift_up` | `float` | `0.0` |  |
| `gravity` | `float` | `0.0` |  |
| `gap` | `float` | `0.14` |  |
| `spin` | `float` | `14.0` |  |
| `refraction` | `float` | `0.07` |  |
| `chroma` | `float` | `0.012` |  |
| `rim_emission` | `float` | `5.0` |  |
| `rim_width` | `float` | `0.07` |  |
| `void_amount` | `float` | `0.6` |  |
| `void_color` | `vec4` | `vec4(0.04, 0.0, 0.1, 1.0)` | color |
| `crack_time` | `float` | `0.12` |  |
| `progress` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

### `shard_mesh.gd` exports

| Property | Type | Default | Notes |
|---|---|---|---|
| `shape` | `Shape` | `Shape.SPHERE` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
