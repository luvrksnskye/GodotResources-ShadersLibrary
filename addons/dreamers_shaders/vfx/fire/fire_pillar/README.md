# Fire Pillar

One tube of a fire pillar: painted brush strokes that twist up the tube and scroll upward, posterized from coral to red with a dark ink outline, a white-hot core facing the camera, rising from the ground and wearing away at the end.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `fire_pillar.gdshader` | The shader. |
| `fire_pillar_demo.tscn` | Demo scene for `fire_pillar.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `fire_pillar.gdshader`.
3. Use it on an open cylinder with UV.y up the tube and a noise texture in `noise_tex`. Stack a few tubes of different sizes for a full pillar.
4. `progress` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"progress", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `ether` adds cyan strokes at the base.
5. Open `fire_pillar_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `noise_tex` | `sampler2D` |  |  |
| `core_color` | `vec4` | `vec4(1.0, 0.96, 0.9, 1.0)` | color |
| `body_color` | `vec4` | `vec4(1.0, 0.5, 0.45, 1.0)` | color |
| `edge_color` | `vec4` | `vec4(0.9, 0.16, 0.3, 1.0)` | color |
| `ink_color` | `vec4` | `vec4(0.18, 0.03, 0.09, 1.0)` | color |
| `ether_color` | `vec4` | `vec4(0.38, 0.82, 1.0, 1.0)` | color |
| `emission` | `float` | `2.2` |  |
| `tiling` | `float` | `5.0` |  |
| `stretch` | `float` | `0.3` |  |
| `speed` | `float` | `2.2` |  |
| `twist` | `float` | `0.5` |  |
| `density` | `float` | `0.55` |  |
| `core_amount` | `float` | `1.0` |  |
| `ink` | `float` | `0.6` |  |
| `rise_time` | `float` | `0.14` |  |
| `wear_from` | `float` | `0.55` |  |
| `front_only` | `bool` | `false` |  |
| `progress` | `float` | `0.0` | per instance |
| `seed` | `float` | `0.0` | per instance |
| `ether` | `float` | `0.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
