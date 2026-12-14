# Planet Toon

A cel-shaded planet. Layer 0 is the surface: ocean and land in hard bands, a two-step lit side, a blue night side, a narrow gold dusk at the terminator and a fresnel atmosphere on the lit limb. Layer 1 is a hard-edged cloud shell with a lit and a shaded tone.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `planet_toon.gdshader` | The shader. |
| `planet_toon_demo.tscn` | Demo scene for `planet_toon.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `planet_toon.gdshader`.
3. Use `layer` 0 on the planet sphere and `layer` 1 on a slightly larger sphere for the clouds.
4. Open `planet_toon_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sun_dir` | `vec3` | `vec3(0.88, 0.36, -0.3)` |  |
| `layer` | `int` | `0` | 0 to 1 |
| `night` | `vec3` | `vec3(0.05, 0.07, 0.2)` | color |
| `dusk` | `vec3` | `vec3(1.0, 0.62, 0.32)` | color |
| `ocean` | `vec3` | `vec3(0.16, 0.34, 0.72)` | color |
| `land` | `vec3` | `vec3(0.42, 0.5, 0.72)` | color |
| `land_light` | `vec3` | `vec3(0.86, 0.82, 0.7)` | color |
| `cloud` | `vec3` | `vec3(0.95, 0.96, 1.0)` | color |
| `cloud_shade` | `vec3` | `vec3(0.45, 0.58, 0.88)` | color |
| `atmo` | `vec3` | `vec3(0.35, 0.7, 1.0)` | color |
| `atmo_warm` | `vec3` | `vec3(1.0, 0.72, 0.42)` | color |
| `atmo_power` | `float` | `3.0` |  |
| `atmo_energy` | `float` | `2.2` |  |
| `spin` | `float` | `0.003` |  |
| `cloud_cover` | `float` | `0.5` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
