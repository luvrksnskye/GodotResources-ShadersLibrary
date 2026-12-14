# Space Sky NPR

A stylized space sky that is never black: a night-blue gradient stepped in soft bands that brightens into a gold-lit zone, a galaxy band hardened and stepped, and three layers of stars in 3D cells (cool and warm, the bright ones twinkling, the brightest with a cross glint).

| | |
|---|---|
| Type | `sky` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `space_sky_npr.gdshader` | The shader. |
| `space_sky_npr_demo.tscn` | Demo scene for `space_sky_npr.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `space_sky_npr.gdshader`.
3. Use it as the `sky_material` of a `Sky`. `zone_dir` points the gold zone.
4. Open `space_sky_npr_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `deep` | `vec3` | `vec3(0.008, 0.014, 0.045)` | color |
| `mid` | `vec3` | `vec3(0.03, 0.055, 0.15)` | color |
| `zone` | `vec3` | `vec3(0.1, 0.15, 0.34)` | color |
| `zone_gold` | `vec3` | `vec3(1.0, 0.7, 0.32)` | color |
| `zone_dir` | `vec3` | `vec3(-0.75, 0.12, -0.65)` |  |
| `zone_size` | `float` | `1.6` |  |
| `zone_gold_amount` | `float` | `0.12` |  |
| `steps` | `float` | `5.0` |  |
| **Galaxy** | | | |
| `galaxy_normal` | `vec3` | `vec3(0.35, 0.85, 0.4)` |  |
| `galaxy_width` | `float` | `0.22` |  |
| `galaxy_inner` | `vec3` | `vec3(0.95, 0.8, 0.6)` | color |
| `galaxy_outer` | `vec3` | `vec3(0.25, 0.4, 0.85)` | color |
| `galaxy_amount` | `float` | `0.35` |  |
| **Stars** | | | |
| `star_cool` | `vec3` | `vec3(0.75, 0.85, 1.0)` | color |
| `star_warm` | `vec3` | `vec3(1.0, 0.85, 0.55)` | color |
| `star_amount` | `float` | `1.0` |  |
| `twinkle` | `float` | `0.45` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
