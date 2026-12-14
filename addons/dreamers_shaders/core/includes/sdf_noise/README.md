# SDF Noise

Smooth minimum and maximum plus a fractal sphere-field noise (fBM built from SDF spheres). The volumetric puff and smoke shaders include it.

| | |
|---|---|
| Type | Shader include |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT (functions after Inigo Quilez) |

## Files

| File | What it is |
|---|---|
| `sdf_noise.gdshaderinc` | The include. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Include it with `#include "res://addons/dreamers_shaders/core/includes/sdf_noise/sdf_noise.gdshaderinc"`.

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Smooth min and the sphere-field fBM follow Inigo Quilez's articles: [smooth minimum](https://iquilezles.org/articles/smin) and [fBM with SDFs](https://iquilezles.org/articles/fbmsdf).
