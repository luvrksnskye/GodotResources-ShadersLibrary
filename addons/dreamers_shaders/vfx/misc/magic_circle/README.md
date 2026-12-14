# Magic Circle

An additive magic circle: a circular pattern revealed around the ring with a glowing leading edge, slow rotation and swirl, and a soft radial falloff.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `magic_circle.gdshader` | The shader. |
| `magic_circle_demo.tscn` | Demo scene for `magic_circle.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `magic_circle.gdshader`.
3. Use it on a flat quad on the ground and assign the circle pattern to `base_texture`.
4. Animate `reveal` from 0 to 1 to draw the circle in.
5. Open `magic_circle_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `base_texture` | `sampler2D` |  | color |
| `tint_color` | `vec4` | `vec4(0.55, 0.80, 1.00, 1.0)` | color |
| `core_color` | `vec4` | `vec4(0.90, 0.96, 1.00, 1.0)` | color |
| `intensity` | `float` | `1.35` | 0.0 to 4.0 |
| `reveal` | `float` | `0.0` | 0.0 to 1.0 |
| `reveal_feather` | `float` | `0.14` | 0.001 to 0.5 |
| `lead_glow` | `float` | `1.6` | 0.0 to 4.0 |
| `lead_width` | `float` | `0.07` | 0.01 to 0.4 |
| `rotation_speed` | `float` | `0.30` |  |
| `pattern_swirl` | `float` | `0.55` | -2.0 to 2.0 |
| `radial_softness` | `float` | `0.18` | 0.0 to 1.0 |
| `inner_cut` | `float` | `0.05` | 0.0 to 0.5 |
| `alpha_fade` | `float` | `1.0` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
