# Screen Grade

A screen grade drawn as a full-screen quad after the opaque world and before the effects: it reads the depth to find what lies farther than `keep_depth` and greys it out with a cool tint or washes it in a color, leaving the near world and the effects untouched.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `screen_grade.gdshader` | The shader. |
| `screen_grade_demo.tscn` | Demo scene for `screen_grade.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `screen_grade.gdshader`.
3. Use it on a 2x2 `QuadMesh` placed anywhere in view, with a big *Extra Cull Margin* so it is never culled. Lower the material's `render_priority` so effects draw on top.
4. Animate `grey` or `wash` from 0 to 1.
5. Open `screen_grade_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `grey` | `float` | `0.0` | 0.0 to 1.0 |
| `wash` | `float` | `0.0` | 0.0 to 1.0 |
| `grey_tint` | `vec4` | `vec4(0.74, 0.78, 0.92, 1.0)` | color |
| `wash_color` | `vec4` | `vec4(1.0, 0.56, 0.72, 1.0)` | color |
| `keep_depth` | `float` | `6.0` |  |
| `keep_soft` | `float` | `2.5` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
