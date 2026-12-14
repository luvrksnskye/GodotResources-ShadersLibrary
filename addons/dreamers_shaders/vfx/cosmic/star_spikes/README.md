# Star Spikes

A starburst built from real 3D spikes that shoot out with an elastic snap, thin down into needles of light and vanish.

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
| `star_spikes.gdshader` | The shader. |
| `spike_star_mesh.gd` | `SpikeStarMesh` (MeshInstance3D): builds the spikes with their per-spike data. |
| `star_spikes_demo.tscn` | Demo scene for `star_spikes.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `star_spikes.gdshader`.
3. The spikes need per-spike data in `CUSTOM0`. A `SpikeStarMesh` node (`spike_star_mesh.gd`) builds them; put the material in its *Material Override*.
4. Assign a color ramp to `ramp_tex`.
5. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. Animate it from 0 to 1 over about 0.4 s.
6. Open `star_spikes_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| `ramp_tex` | `sampler2D` |  | color, default white |
| `spike_length` | `float` | `2.4` |  |
| `thickness` | `float` | `1.0` |  |
| `emission` | `float` | `4.0` |  |
| `twist` | `float` | `1.2` |  |
| `progress` | `float` | `0.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

### `spike_star_mesh.gd` exports

| Property | Type | Default | Notes |
|---|---|---|---|
| `count` | `int` | `18` | 4 to 64 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
