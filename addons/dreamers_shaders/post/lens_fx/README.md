# Lens FX

A CompositorEffect for space scenes: from the sun direction it finds the sun on screen and draws sun rays, ghosts, a halo ring and a streak at half size, then adds them to the HDR frame before the glow, with a vignette and grain, so the bloom catches them.

| | |
|---|---|
| Type | CompositorEffect |
| Godot | 4.8 |
| Renderer | Forward+ or Mobile (compute shaders) |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `lens_fx.glsl` | Compute shader the effect runs. |
| `lens_fx.gd` | `LensFxEffect`, the CompositorEffect. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Add a `Compositor` to your `WorldEnvironment` or `Camera3D` and add a `LensFxEffect` to its effects. Set `sun_direction` to the direction toward the sun.
3. It uses compute shaders, so it runs on Forward+ and Mobile, not on Compatibility.

## Parameters

### `lens_fx.gd` exports

| Property | Type | Default | Notes |
|---|---|---|---|
| `sun_direction` | `Vector3` | `Vector3(0.88, 0.36, -0.3)` |  |
| `rays` | `float` | `0.9` | 0.0 to 3.0 |
| `flare` | `float` | `1.0` | 0.0 to 3.0 |
| `threshold` | `float` | `1.4` |  |
| `decay` | `float` | `0.965` | 0.8 to 1.0 |
| `vignette` | `float` | `0.35` | 0.0 to 1.0 |
| `grain` | `float` | `0.04` | 0.0 to 0.2 |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
