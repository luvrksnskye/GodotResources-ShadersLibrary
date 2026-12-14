# Leaf Card

A single falling leaf card: a procedural leaf shape with veins (or your own leaf texture), a top and base color, a flutter that flips the card as it falls, and a tint that follows the sky.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `leaf_card.gdshader` | The shader. |
| `leaf_card_demo.tscn` | Demo scene for `leaf_card.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `leaf_card.gdshader`.
3. Use it on the draw pass quad of the Leaf Drift or Leaves Rain particles.
4. Turn `use_procedural_leaf` off to use `leaf_texture` instead.
5. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
6. Open `leaf_card_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `sky_horizon_color` | `vec4` | `vec4(0.85, 0.93, 1.0, 1.0)` | color |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |
| **Leaf** | | | |
| `leaf_texture` | `sampler2D` |  | color, default white |
| `use_procedural_leaf` | `bool` | `true` |  |
| `leaf_color_top` | `vec4` | `vec4(0.86, 0.63, 0.29, 1.0)` | color |
| `leaf_color_base` | `vec4` | `vec4(0.58, 0.30, 0.17, 1.0)` | color |
| `vein_strength` | `float` | `0.35` | 0.0 to 1.0 |
| `roughness_value` | `float` | `0.9` | 0.0 to 1.0 |
| `alpha_clip` | `float` | `0.4` | 0.0 to 1.0 |
| **Flutter** | | | |
| `card_flutter_strength` | `float` | `0.05` | 0.0 to 0.3 |
| `card_flutter_speed` | `float` | `7.0` | 0.0 to 20.0 |
| **SkyTint** | | | |
| `sky_tint_enabled` | `bool` | `false` |  |
| `sky_tint_strength` | `float` | `0.3` | 0.0 to 1.0 |
| `sky_night_desaturation` | `float` | `0.35` | 0.0 to 1.0 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
