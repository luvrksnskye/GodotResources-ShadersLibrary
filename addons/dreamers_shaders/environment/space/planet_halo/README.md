# Planet Halo

A planet's atmosphere halo on a slightly larger back-facing sphere: additive cyan that rises toward the limb on the lit side and turns gold at the terminator.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `planet_halo.gdshader` | The shader. |
| `planet_halo_demo.tscn` | Demo scene for `planet_halo.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `planet_halo.gdshader`.
3. Put it on a sphere a little bigger than the planet, around a Planet Toon sphere, and give both the same `sun_dir`.
4. Open `planet_halo_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sun_dir` | `vec3` | `vec3(0.88, 0.36, -0.3)` |  |
| `atmo` | `vec3` | `vec3(0.35, 0.7, 1.0)` | color |
| `atmo_warm` | `vec3` | `vec3(1.0, 0.72, 0.42)` | color |
| `energy` | `float` | `1.6` |  |
| `falloff` | `float` | `1.6` |  |
| `limb` | `float` | `0.34` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
