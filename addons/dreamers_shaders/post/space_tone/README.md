# Space Tone

A CompositorEffect after the transparent pass: a bloom of four blurred levels at half size, a tone curve on luminance with a white point, the hottest colors whitened a little, and a vignette.

| | |
|---|---|
| Type | CompositorEffect |
| Godot | 4.8 |
| Renderer | Forward+ or Mobile (compute shaders) |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `space_tone_blur.glsl` | Compute shader for the bloom blur. |
| `space_tone.glsl` | Compute shader for the tone curve, bloom mix and vignette. |
| `space_tone.gd` | `SpaceToneEffect`, the CompositorEffect. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Add a `Compositor` to your `WorldEnvironment` or `Camera3D` and add a `SpaceToneEffect` to its effects. Turn the environment's own glow and tonemap down so they do not stack.
3. `bloom_sigmas` are in pixels at `reference_width`, so the bloom keeps its size at any resolution.
4. It uses compute shaders, so it runs on Forward+ and Mobile, not on Compatibility.

## Parameters

### `space_tone.gd` exports

| Property | Type | Default | Notes |
|---|---|---|---|
| `white` | `float` | `3.2` |  |
| `whiten` | `float` | `0.2` | 0.0 to 1.0 |
| `vignette` | `float` | `0.28` | 0.0 to 1.0 |
| `bloom_threshold` | `float` | `1.0` |  |
| `bloom_weights` | `Vector4` | `Vector4(0.3, 0.25, 0.22, 0.15)` |  |
| `bloom_sigmas` | `Vector4` | `Vector4(3.0, 10.0, 28.0, 70.0)` |  |
| `reference_width` | `float` | `1920.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
