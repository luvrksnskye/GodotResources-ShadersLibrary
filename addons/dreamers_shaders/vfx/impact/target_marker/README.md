# Target Marker

A targeting icon of constant size on screen, drawn over everything: a quiet cold ring for a soft target and a pulsing diamond with ticks when locked on.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `target_marker.gdshader` | The shader. |
| `target_marker_demo.tscn` | Demo scene for `target_marker.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `target_marker.gdshader`.
3. Use it on a quad at the target's position.
4. `appear` and `locked` are per-instance uniforms; animate them from 0 to 1.
5. Open `target_marker_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `soft_color` | `vec4` | `vec4(0.45, 0.65, 1.0, 1.0)` | color |
| `lock_color` | `vec4` | `vec4(1.0, 0.45, 0.8, 1.0)` | color |
| `screen_size` | `float` | `0.07` |  |
| `glow` | `float` | `2.2` |  |
| `locked` | `float` | `0.0` | per instance |
| `appear` | `float` | `1.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
