# Shooting Star

A camera-facing streak for shooting star particles: a soft head stretched into a trail along the particle's direction, shown only at night.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `shooting_star.gdshader` | The shader. |
| `shooting_star_demo.tscn` | Demo scene for `shooting_star.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `shooting_star.gdshader`.
3. Use it on a quad as the draw pass of a `GPUParticles3D`. `ShootingStarSpawner` in `addons/dreamers_sky` sets up the emitter.
4. Assign a soft round texture to `star_texture`.
5. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
6. Open `shooting_star_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| `star_texture` | `sampler2D` |  | color |
| `star_color` | `vec4` | `vec4(1.0, 0.95, 1.0, 1.0)` | color |
| `trail_stretch` | `float` | `6.0` | 1.0 to 16.0 |
| `brightness` | `float` | `3.0` | 0.0 to 8.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
