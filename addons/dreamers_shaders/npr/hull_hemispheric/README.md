# Hull Hemispheric

A hull material lit by a hemispheric ambient instead of the engine's: the sky color above, a planet color below, so the hull follows the hour. Mode 0 is a white base with ambient occlusion through a ramp, fresnel edges and dark cavities. Mode 1 is toon plates: three bands from the key light, a hard specular band, a camera matcap for metal, a rim and occlusion.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `core/includes/` |

## Files

| File | What it is |
|---|---|
| `hull_hemispheric.gdshader` | The shader. |
| `hull_hemispheric_demo.tscn` | Demo scene for `hull_hemispheric.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. Create a `ShaderMaterial` and set its shader to `hull_hemispheric.gdshader`.
3. The key light is a directional light with *Specular* at 0.75 or more; other directional lights become colored accents that wrap around the edges.
4. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
5. Open `hull_hemispheric_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_mid_color` | `vec4` | `vec4(0.0)` | color |
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `albedo_tex` | `sampler2D` |  | color, default white |
| `ao_tex` | `sampler2D` |  | default white |
| `mode` | `int` | `1` | 0 to 1 |
| `hull_gain` | `float` | `0.55` |  |
| `accent_wrap` | `float` | `0.35` |  |
| `accent_rim` | `float` | `1.4` |  |
| **Hemisphere** | | | |
| `hemi_axis` | `vec3` | `vec3(0.0, -1.0, 0.0)` |  |
| `hemi_sky` | `float` | `0.68` |  |
| `hemi_planet` | `float` | `0.75` |  |
| `hemi_amount` | `float` | `1.0` |  |
| **Toon** | | | |
| `shadow_tint` | `vec3` | `vec3(0.55, 0.58, 0.68)` | color |
| `mid_tint` | `vec3` | `vec3(0.86, 0.88, 0.93)` | color |
| `lit_gain` | `float` | `2.2` |  |
| `shadow_gain` | `float` | `0.15` |  |
| `spec_gain` | `float` | `1.2` |  |
| `spec_size` | `float` | `0.9` |  |
| `rim_color` | `vec3` | `vec3(0.85, 0.9, 1.0)` | color |
| `rim_amount` | `float` | `0.25` |  |
| `matcap` | `float` | `0.0` |  |
| `matcap_tint` | `vec3` | `vec3(1.0)` | color |
| `ao_strength` | `float` | `0.7` |  |
| **WhiteBase** | | | |
| `wb_ao_mid` | `vec3` | `vec3(0.418, 0.402, 0.563)` | color |
| `wb_edge` | `vec3` | `vec3(0.565, 0.563, 0.753)` | color |
| `wb_cavity` | `vec3` | `vec3(0.03, 0.065, 0.191)` | color |
| `wb_key` | `float` | `0.75` |  |
| `wb_fill` | `float` | `0.25` |  |
| `wb_floor` | `float` | `0.2` |  |
| `wb_glow` | `float` | `0.1` |  |
| `wb_top` | `float` | `0.9` |  |
| `wb_light` | `vec3` | `vec3(1.0, 0.92, 0.95)` | color |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Technique learned from **[The Godot Shaders Bible](https://jettelly.com/store/the-godot-shaders-bible)** by Fabrizio Espíndola (Jettelly). If it helps you, the book is worth buying.
