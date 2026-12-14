# Credits

Everything published here is mine except what's listed on this page. Every piece based on someone else's work carries its credit in three places: here, in its folder's README, and in the header at the top of the shader.

If a credit is missing or wrong, open an issue with the **Missing credit** template and I'll fix it.

## Code adapted from other people

| Piece | Author | Original work | Source | License |
|---|---|---|---|---|
| [Black Hole](./addons/dreamers_shaders/vfx/cosmic/black_hole/) | TTien63 | Quad mesh Black hole | [↗](https://godotshaders.com/shader/3d-space-black-hole/) | CC0 |
| [Bubble Burst](./addons/dreamers_shaders/vfx/impact/bubble_burst/) | TTien63 | Fresnel Bubble smoke (explosion) | [↗](https://godotshaders.com/shader/bubble-smoke-explosion/) | CC0 |
| [Screen Impact](./addons/dreamers_shaders/post/screen_impact/) (threshold pass) | TTien63 | Threshold - Silhouette effect (Impact frame) | [↗](https://godotshaders.com/shader/threshold-silohoutte-effect/) | CC0 |
| [Dissolve Edge](./addons/dreamers_shaders/vfx/surface/dissolve_edge/) | Pixel Dreamer | Dissolve with Glowing Edge | [↗](https://pixeldreamerstudio.itch.io/) | MIT ([notice](./LICENSES/MIT-PixelDreamer.txt)) |
| [Metaballs](./addons/dreamers_shaders/vfx/volume/metaballs/) | Davidoron | Metaballs | [↗](https://godotshaders.com/shader/metaballs/) | CC0 |
| [Noise Decal](./addons/dreamers_shaders/vfx/volume/noise_decal/) | Lateasusual, and graphific's fork | Raymarched 3D Noise Decal | [↗](https://godotshaders.com/shader/raymarched-3d-noise-decal/), [fork](https://godotshaders.com/shader/raymarched-3d-noise-decal-fork/) | CC0 |
| [SDF Noise](./addons/dreamers_shaders/core/includes/sdf_noise/) | Inigo Quilez | Articles on smooth minimum and fBM with SDFs | [smin](https://iquilezles.org/articles/smin), [fbmsdf](https://iquilezles.org/articles/fbmsdf) | Functions written after the articles |
| [Waterfall](./addons/dreamers_shaders/environment/water/waterfall/) (base layer) and [Waterfall Overlay Big](./addons/dreamers_shaders/environment/water/waterfall_overlay_big/) | Being confirmed | A VisualShader setup (`waterfallvisualshader.tres`, `displacement_n_uvscroll.tres`) rewritten in shader code | Being confirmed | Being confirmed |

## Thanks to The Godot Shaders Bible

The chunky and volumetric smoke ([Smoke 3D](./addons/dreamers_shaders/vfx/smoke/smoke_3d/), [Smoke Volume](./addons/dreamers_shaders/vfx/smoke/smoke_volume/)) and the hemispheric hull ([Hull Hemispheric](./addons/dreamers_shaders/npr/hull_hemispheric/)) use techniques I learned in **The Godot Shaders Bible ↗** by Fabrizio Espíndola (Jettelly). If you're into shaders in Godot, I highly recommend it:

**Buy the book:** [https://jettelly.com/store/the-godot-shaders-bible](https://jettelly.com/store/the-godot-shaders-bible)

## TerraBrush

[`addons/terrabrush_landscape`](./addons/terrabrush_landscape/) is built on top of **[TerraBrush](https://github.com/spimort/TerraBrush)** by **spimort** (MIT, Copyright (c) 2023 spimort). TerraBrush is **not included** and must be installed before the Landscape addon is enabled. Its license is in [`LICENSES/MIT-TerraBrush.txt`](./LICENSES/MIT-TerraBrush.txt).

## Other

| What | By | License |
|---|---|---|
| Folder and file icons | [Catppuccin VSCode Icons](https://github.com/catppuccin/vscode-icons) | MIT |
| Color palette | [Catppuccin](https://catppuccin.com/palette) (Mocha) | MIT |
| Engine | [Godot Engine](https://godotengine.org) | MIT |
