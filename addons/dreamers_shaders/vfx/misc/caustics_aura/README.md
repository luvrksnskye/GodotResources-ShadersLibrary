# Caustics Aura

An additive aura of scrolling caustic veins on an open cylinder around a character: fresnel edges, a soft fade at the top and bottom, and an emerge control to grow it up from the ground.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `caustics_aura.gdshader` | The shader. |
| `caustics_aura_demo.tscn` | Demo scene for `caustics_aura.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `caustics_aura.gdshader`.
3. Use it on an open cylinder around the character and assign a caustics texture to `caustics_texture`.
4. Animate `emerge` and `alpha_fade` to bring it in and out.
5. Open `caustics_aura_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `caustics_texture` | `sampler2D` |  | color |
| `aura_color` | `vec4` | `vec4(0.70, 0.90, 1.00, 1.0)` | color |
| `aura_core` | `vec4` | `vec4(0.96, 0.99, 1.00, 1.0)` | color |
| `intensity` | `float` | `1.15` | 0.0 to 4.0 |
| `scroll_speed` | `float` | `0.20` |  |
| `tiling_x` | `float` | `3.0` | 0.5 to 8.0 |
| `tiling_y` | `float` | `1.5` | 0.5 to 8.0 |
| `distortion` | `float` | `0.14` | 0.0 to 0.5 |
| `vein_contrast` | `float` | `2.4` | 0.5 to 5.0 |
| `top_fade_start` | `float` | `0.30` | 0.0 to 1.0 |
| `bottom_fade` | `float` | `0.10` | 0.0 to 0.5 |
| `emerge` | `float` | `0.0` | 0.0 to 1.0 |
| `fresnel_power` | `float` | `1.7` | 0.1 to 6.0 |
| `base_visibility` | `float` | `0.35` | 0.0 to 1.0 |
| `v_flip` | `float` | `0.0` | 0.0 to 1.0 |
| `alpha_fade` | `float` | `1.0` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
