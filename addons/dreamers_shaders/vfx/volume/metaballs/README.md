# Metaballs

Raymarched blobs that melt together inside a unit box, lit by a glowing fresnel rim. Ball positions and sizes come from script.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT (adapted from CC0) |

## Files

| File | What it is |
|---|---|
| `metaballs.gdshader` | The shader. |
| `metaballs_orbit.gd` | `MetaballsOrbit` (MeshInstance3D): animates the eight balls on an orbit. |
| `metaballs_demo.tscn` | Demo scene for `metaballs.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `metaballs.gdshader`.
3. Use it on a `BoxMesh` of size 1. Set `ball_pos` (8 positions inside the box, from -0.5 to 0.5) and `radi` (8 radii) from a script.
4. `MetaballsOrbit` (`metaballs_orbit.gd`) animates them for you: use it as the `MeshInstance3D` that holds the box.
5. Open `metaballs_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `ball_pos` | `vec3[BALLS]` |  |  |
| `radi` | `float[BALLS]` |  |  |
| `blend_r` | `float` | `0.15` |  |
| `base_color` | `vec3` | `vec3(0.12, 0.05, 0.3)` | color |
| `fresnel_color` | `vec3` | `vec3(1.0, 0.45, 0.85)` | color |
| `fresnel_strength` | `float` | `2.0` |  |
| `fresnel_emission` | `float` | `3.0` |  |

### `metaballs_orbit.gd` exports

| Property | Type | Default | Notes |
|---|---|---|---|
| `level` | `float` | `0.6` | 0.0 to 1.0 |
| `speed` | `float` | `1.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Adapted from [Metaballs](https://godotshaders.com/shader/metaballs/) by **Davidoron** (CC0).
