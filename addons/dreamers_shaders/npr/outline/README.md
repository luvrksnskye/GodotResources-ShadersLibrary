# Outline

An inverted-hull outline as a next pass, with an optional constant width on screen and alpha scissor for cut-out textures.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `outline.gdshader` | The shader. |
| `outline_demo.tscn` | Demo scene for `outline.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `outline.gdshader`.
3. Add it as the *Next Pass* of the mesh's material.
4. Open `outline_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `outline_color` | `vec4` | `vec4(0.12, 0.09, 0.11, 1.0)` | color |
| `outline_width` | `float` | `0.0035` | 0.0 to 0.05 |
| `screen_constant` | `bool` | `true` |  |
| `opacity_tex` | `sampler2D` |  | default white |
| `alpha_scissor` | `float` | `0.5` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
