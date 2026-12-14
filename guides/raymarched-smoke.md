# Raymarched smoke

Piece: [`vfx/smoke/smoke_volume`](../addons/dreamers_shaders/vfx/smoke/smoke_volume/)

## The idea

A puff of smoke drawn as a real volume instead of a flat card: from each pixel, the shader walks a ray through a ball of noise, adds up how much smoke it crosses and how lit each bit is, and stops once the smoke is opaque. It runs on a plain sphere mesh, so the mesh only decides which pixels to shade; the shape comes from the noise.

The lighting is stylized on purpose: two flat tones (`shade` and `lit`) instead of a smooth gradient, a fiery glow at the bottom while the puff is young, and a pink rim where it's thin. The way the volume is lit (a short march toward the light to estimate self-shadowing) is a technique from The Godot Shaders Bible by Fabrizio Espíndola.

## Step by step

1. **Work in object space.** The vertex stage stores the vertex position and the camera position in the mesh's own space. Everything after that happens inside a sphere of radius 0.5, and scaling the node stretches the volume into an ellipsoid for free.
2. **Find the ray's way in and out.** The fragment intersects the view ray with that sphere. It renders the back faces (`cull_front`), and the near hit is clamped to 0, so it still works with the camera inside the smoke.
3. **March.** The segment is split into 16 steps (`STEPS`). The start is jittered per pixel with a small hash, which hides the banding of so few steps behind fine noise.
4. **Density.** At each step, `sample_density` takes a soft ball shape, multiplies it by two octaves of the 3D noise (scrolled upward by `rise` and offset by the per-instance `seed`), and subtracts an erosion that grows with `progress`. The puff starts full and frays into wisps as it ages.
5. **Light.** Where there is smoke, two short steps toward the sky (`LIGHT_STEPS`, `light_step`) measure how much smoke sits above. Beer's law (`exp(-occlusion * light_absorb)`) turns that into a light amount, never darker than `darkness`.
6. **Accumulate.** Each step adds its light and a "near the bottom" glow, weighted by how much light still gets through (`transmittance`). The loop stops early when transmittance falls below 3%.
7. **Shade.** The average light picks between `shade` and `lit` through a narrow `band`, giving the two-tone look. The sky tints it (`sky_react`), the bottom glow blends toward `fire` and `hot` while the puff is young (`cool` sets how fast it cools), and the rim color is added where the smoke is thin. `progress` fades the whole puff out at the end.

## Parameters that change the result the most

- `density_scale`: thin haze or thick billowing smoke.
- `noise_scale`: big round lobes or fine wisps.
- `light_absorb` and `darkness`: how deep the self-shadow goes.
- `band`: 0 gives a hard two-tone cut, larger values a softer one.
- `heat_glow` and `cool`: how bright and how long the fire glow lasts.
- The `SmokeVolume.spawn()` helper grows the puff from `grow_from` to full size with an ease-out and lifts it by `lift` per second, which sells the motion more than any shader setting.
