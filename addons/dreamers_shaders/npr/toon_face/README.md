# Toon Face

Toon face shading driven by an SDF shadow map: the shadow on the face follows the light's angle around the head along the SDF instead of the mesh normals, for clean anime face shadows.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `toon_face.gdshader` | The shader. |
| `toon_face_demo.tscn` | Demo scene for `toon_face.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `toon_face.gdshader`.
3. Assign the face texture to `albedo_tex` and the SDF shadow map to `face_sdf`. Use `flip_forward` and `flip_right` if your rig faces another axis.
4. Open `toon_face_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_sun_dir` | `vec3` | `vec3(0.4, 0.7, -0.6)` |  |
| `albedo_tex` | `sampler2D` |  | color, default white |
| `base_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `face_sdf` | `sampler2D` |  | default white |
| `face_shadow_color` | `vec4` | `vec4(0.546, 0.597, 0.768, 1.0)` | color |
| `sdf_softness` | `float` | `0.02` | 0.0 to 0.2 |
| `flip_forward` | `bool` | `false` |  |
| `flip_right` | `bool` | `false` |  |
| `sun_dir_points_to_light` | `bool` | `false` |  |
| `opacity_tex` | `sampler2D` |  | default white |
| `alpha_scissor` | `float` | `0.5` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
