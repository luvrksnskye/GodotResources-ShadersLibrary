# Space Rock

Painted rocks in space: the value of the rock's texture (or one flat tone) is laid between a deep tone and a lifted horizon tone, the sun lights it in two soft tones with a rim on the lit edge, the shadow side takes a hemispheric ambient (sky above, planet below) and far rocks fade into the sky. With `tumble` on, every fragment of an asteroid field turns slowly around its own center, read from vertex color.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `space_rock.gdshader` | The shader. |
| `space_rock_demo.tscn` | Demo scene for `space_rock.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `space_rock.gdshader`.
3. For `tumble`, vertex color must store each vertex's offset from its fragment center and the fragment size.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `space_rock_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_mid_color` | `vec4` | `vec4(0.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_sun_color` | `vec4` | `vec4(1.0, 0.97, 0.9, 1.0)` | color |
| `albedo_tex` | `sampler2D` |  | color, default white |
| `detail` | `float` | `1.0` | 0.0 to 1.0 |
| `body_dark` | `float` | `0.45` |  |
| `body_light` | `float` | `1.0` |  |
| `lift` | `float` | `0.3` | 0.0 to 1.0 |
| `wrap` | `float` | `0.35` |  |
| `band_lo` | `float` | `0.0` |  |
| `band_hi` | `float` | `1.0` |  |
| `sun_gain` | `float` | `1.6` |  |
| `rim_gain` | `float` | `1.2` |  |
| `rim_power` | `float` | `3.0` |  |
| `hemi_axis` | `vec3` | `vec3(0.0, -1.0, 0.0)` |  |
| `sky_ambient` | `float` | `0.35` |  |
| `planet_ambient` | `float` | `0.6` |  |
| `accent_gain` | `float` | `1.0` |  |
| `gain` | `float` | `1.0` |  |
| `fade_start` | `float` | `2500.0` |  |
| `fade_end` | `float` | `9000.0` |  |
| `tumble` | `bool` | `false` |  |
| `tumble_speed` | `float` | `0.05` |  |
| `drift` | `float` | `0.0` |  |
| `variety` | `float` | `0.0` | 0.0 to 1.0 |
| `tone_mid` | `vec3` | `vec3(0.4475, 0.4275, 0.6425)` |  |
| `tone_low` | `vec3` | `vec3(0.56, 0.555, 0.75)` |  |
| `tone_sun` | `vec3` | `vec3(0.7, 0.66, 0.815)` |  |
| `hero_mid` | `vec3` | `vec3(0.0941, 0.1608, 0.3725)` |  |
| `hero_low` | `vec3` | `vec3(0.1412, 0.2235, 0.498)` |  |
| `hero_sun` | `vec3` | `vec3(0.9098, 0.9333, 1.0)` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
