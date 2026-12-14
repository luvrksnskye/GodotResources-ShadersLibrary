# Slash Arc

An energy slash along a curved shell: a white-hot core with a soft glow falling off across it, fading when seen edge on, a head that races along the arc and a tail that chases it, noise eating the trailing edge and a chromatic fringe.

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
| `slash_arc.gdshader` | The shader. |
| `slash_arc_demo.tscn` | Demo scene for `slash_arc.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `slash_arc.gdshader`.
3. Use it on a curved strip or a partial cylinder. `along_is_v` picks which UV axis runs along the arc.
4. Assign a color ramp to `ramp_tex` and noise to `noise_tex`.
5. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material.
6. Open `slash_arc_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `night_glow_boost` | `float` | `0.3` | 0.0 to 1.0 |
| `ramp_tex` | `sampler2D` |  | color, default white |
| `noise_tex` | `sampler2D` |  | default white |
| `chroma_tex` | `sampler2D` |  | color, default white |
| `across_center` | `float` | `0.5` |  |
| `across_half` | `float` | `0.5` |  |
| `along_is_v` | `bool` | `false` |  |
| `flip_along` | `bool` | `false` |  |
| `core_width` | `float` | `0.08` |  |
| `glow_width` | `float` | `0.55` |  |
| `emission` | `float` | `3.5` |  |
| `head_end` | `float` | `0.35` | 0.05 to 1.0 |
| `tail_start` | `float` | `0.25` | 0.0 to 1.0 |
| `softness` | `float` | `0.18` |  |
| `noise_scale` | `float` | `6.0` |  |
| `noise_bite` | `float` | `0.55` |  |
| `chroma_amount` | `float` | `0.6` |  |
| `taper` | `float` | `0.6` |  |
| `edge_on_fade` | `float` | `0.85` | 0.0 to 1.0 |
| `glow_falloff` | `float` | `2.4` |  |
| `progress` | `float` | `0.0` | per instance |
| `power` | `float` | `1.0` | per instance |
| **sky light** | | | |
| `sky_light_tint` | `vec4` | `vec4(1.0, 1.0, 1.0, 0.0)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
