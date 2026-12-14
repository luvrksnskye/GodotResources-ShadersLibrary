# Waterfall Overlay Big

A simple scrolling overlay for very large waterfalls: a displacement texture pushes the vertices and two water textures scroll over a base color, with denser UV scales so huge falls keep their detail.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `waterfall_overlay_big.gdshader` | The shader. |
| `waterfall_overlay_big_demo.tscn` | Demo scene for `waterfall_overlay_big.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `waterfall_overlay_big.gdshader`.
3. Use it on the waterfall mesh and assign the base, water and displacement textures.
4. Open `waterfall_overlay_big_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **textures** | | | |
| `base_color_texture` | `sampler2D` |  | color, default white |
| `water_texture` | `sampler2D` |  | color |
| `water_texture2` | `sampler2D` |  | color |
| `displacement_tut` | `sampler2D` |  |  |
| `uv_scale` | `vec2` | `vec2(2.5, 2.5)` |  |
| `uv_scale2` | `vec2` | `vec2(2.5, 2.5)` |  |
| `uv_dis_scale` | `vec2` | `vec2(2.5, 2.5)` |  |
| `scroll` | `vec2` | `vec2(0.0, -1.0)` |  |
| `scroll2` | `vec2` | `vec2(0.0, -1.0)` |  |
| `dis_scroll` | `vec2` | `vec2(0.0, -0.4)` |  |
| `overlay_alpha` | `float` | `1.0` | 0.0 to 1.0 |
| `displace_parameter` | `float` | `0.15` | -2.0 to 2.0 |
| **surface** | | | |
| `roughness_uv` | `float` | `0.20` | 0.0 to 1.0 |
| `metallic_uv` | `float` | `0.10` | 0.0 to 1.0 |
| `specular_uv` | `float` | `0.55` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

A shader code version of a VisualShader setup (`waterfallvisualshader.tres`). Where that setup first came from is still being confirmed (see `TODO.md`).
