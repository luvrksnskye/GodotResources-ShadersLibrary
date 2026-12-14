# Fire Cracks

A burning-cracks shell: a slightly inflated additive copy of a mesh that draws two layers of Voronoi cracks in the mesh's own space (so they ride along when it moves), colored by heat from white through coral and gold to dark red, with patches that cool first and a warm rim.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `fire_cracks.gdshader` | The shader. |
| `fire_cracks_demo.tscn` | Demo scene for `fire_cracks.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `fire_cracks.gdshader`.
3. Add it as the *Next Pass* of the mesh's material, or on a duplicate of the mesh.
4. `heat`, `cells` and `seed` are per-instance uniforms.
5. Open `fire_cracks_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `inflate` | `float` | `0.006` |  |
| `width` | `float` | `0.07` |  |
| `hot` | `vec4` | `vec4(1.0, 0.95, 0.82, 1.0)` | color |
| `warm` | `vec4` | `vec4(1.0, 0.45, 0.3, 1.0)` | color |
| `cool` | `vec4` | `vec4(0.5, 0.05, 0.12, 1.0)` | color |
| `emission` | `float` | `2.3` |  |
| `rim_glow` | `float` | `0.22` |  |
| `heat` | `float` | `1.0` | per instance |
| `cells` | `float` | `5.0` | per instance |
| `seed` | `float` | `0.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
