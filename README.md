<div align="center">

<img src="./Log/Assets/banner.png" alt="Banner" width="100%">

# Godot Resources · Shaders Library

### Shaders, VFX, environment and the systems behind Dreamers Journey, free to use in Godot

<br>

![License](https://img.shields.io/badge/license-MIT-a6e3a1?style=for-the-badge&labelColor=1e1e2e)
![Godot](https://img.shields.io/badge/Godot-4.8-89b4fa?style=for-the-badge&labelColor=1e1e2e&logo=godotengine&logoColor=cdd6f4)
![Language](https://img.shields.io/badge/language-English-cba6f7?style=for-the-badge&labelColor=1e1e2e)
![Maintained](https://img.shields.io/badge/maintained_by-Skye-f5c2e7?style=for-the-badge&labelColor=1e1e2e)

</div>

<br>

## <img src="./Log/Assets/catppuccin--folder-github-open.svg" width="36" alt="Icon" align="left"> About this repo

Oh hey look at that! *Dreamers Journey Pre-Alpha* was my big project in Godot, and now it’s making the leap to Unreal for its initial development stages over the coming year. Before closing that chapter, I want everything I built for the Godot version to be useful to someone else, so now releasing the entire shader setup, along with some other juicy bits I created back then: environment shaders, combat VFX, sky, water, foliage, space, screen passes, UI motion, and the audio, sky and landscape systems that held the game together.

Every piece is adapted to work on its own, without the game: no autoloads it doesn't bring with it, no project paths, defaults for every parameter, and a `progress` uniform on the effects so you can animate them by hand. All of my own work is shared under the MIT license, so you can use it in your projects, commercial or not, as long as you keep the copyright notice.

Anything based on other people's work keeps its credit and its original link. If a credit is missing or something's wrong, let me know by opening an issue. My progress has been slow, given that I have a serious issue with my wrist and had to rebuild many things from the ground up, hehe. Now it’s your chance to take this and expand it toward new horizons for other devs.

From me, Skye ([@luvrksnskye](https://github.com/luvrksnskye)).

<br>

## Contents

- [Showcase](#showcase)
- [What's inside](#whats-inside)
- [Systems](#systems)
- [Installation](#installation)
- [How it's organized](#how-its-organized)
- [Anatomy of a folder](#anatomy-of-a-folder)
- [Guides](#guides)
- [Credits and license](#credits-and-license)

<br>

## <img src="./Log/Assets/catppuccin--folder-images-open.svg" width="36" alt="Icon" align="left"> Showcase

Screenshots and clips from Dreamers Journey, the game all of this was made for.

<img src="./Log/Showcase/dynamicsky.gif" alt="dynamic sky showcase" width="100%">

<table>
<tr>
<td width="50%"><img src="./Log/Showcase/ark.jpg" alt="The Ark in orbit" width="100%"></td>
<td width="50%"><img src="./Log/Showcase/pause_menu.jpg" alt="The pause menu" width="100%"></td>
</tr>
<tr>
<td width="50%"><img src="./Log/Showcase/field.gif" alt="Walking through the flower field" width="100%"></td>
<td width="50%"><img src="./Log/Showcase/ark.gif" alt="The Ark turning in orbit" width="100%"></td>
</tr>
<tr>
<td>The flower field: the <a href="./addons/dreamers_shaders/environment/sky/sky_dynamic/">dynamic sky</a>, a <a href="./addons/dreamers_shaders/environment/foliage/tree_cards/">leaf card</a> tree, and grass and petals from the <a href="./addons/terrabrush_landscape/">Landscape</a> tools.</td>
<td>The Ark in orbit: toon planet and halo, nebula, rocks and light shafts from the <a href="./addons/dreamers_shaders/environment/space/">space</a> pieces.</td>
</tr>
<tr>
<td width="50%"><img src="./Log/Showcase/pause_menu.gif" alt="Pause menu transitions" width="100%"></td>
<td width="50%"><img src="./Log/Showcase/landscape_foliage.gif" alt="Painting foliage with the Landscape tools" width="100%"></td>
</tr>
<tr>
<td>Pause menu motion, made with the <a href="./addons/dreamers_shaders/ui_motion/">UI motion</a> pieces.</td>
<td>Painting foliage in the editor with the <a href="./addons/terrabrush_landscape/">Landscape</a> tools.</td>
</tr>
<tr>
<td width="50%"><img src="./Log/Showcase/waterfall.gif" alt="The waterfall" width="100%"></td>
<td width="50%"><img src="./Log/Showcase/memory_cube.gif" alt="The Memory Cube" width="100%"></td>
</tr>
<tr>
<td>The <a href="./addons/dreamers_shaders/environment/water/waterfall/">waterfall</a> with its mist and pool.</td>
<td>The Memory Cube materializing, made with <a href="./addons/dreamers_shaders/vfx/surface/voxel_materialize/">Voxel Materialize</a>.</td>
</tr>
</table>

<br>

## <img src="./Log/Assets/catppuccin--shader.svg" width="36" alt="Icon" align="left"> What's inside

107 shader pieces in [`addons/dreamers_shaders`](./addons/dreamers_shaders/), each with its own README (what it does, how to use it and every parameter) and a demo scene.

| Group | Pieces | What it brings |
|---|---|---|
| [VFX](./addons/dreamers_shaders/vfx/) | 43 | The uber shader, slashes, impacts, surface effects, cosmic effects, volumes, fire, smoke and a beam. |
| [Screen and post](./addons/dreamers_shaders/post/) | 9 | Full-screen passes and two CompositorEffects. |
| [Environment](./addons/dreamers_shaders/environment/) | 36 | Sky, weather, foliage, water, terrain and space. |
| [NPR / toon](./addons/dreamers_shaders/npr/) | 11 | Toon shading, outlines, metal and gold, glowing screens. |
| [UI motion](./addons/dreamers_shaders/ui_motion/) | 5 | `canvas_item` shaders for animated UI and their timing helpers. |
| [Creatures](./addons/dreamers_shaders/creatures/) | 2 | A glowing manta and a GPU fish school that swims along a path. |
| [Core](./addons/dreamers_shaders/core/) | 1 | Shared includes: palette, sky light, cloud shadows, SDF noise. |

<br>

## <img src="./Log/Assets/catppuccin--folder-plugins-open.svg" width="36" alt="Icon" align="left"> Systems

| Addon | What it is | Needs |
|---|---|---|
| [Dreamers Audio](./addons/dreamers_audio/) | A sound library with an editor dock, a fluent API for sounds and music, playlists and layered music, music by time of day, ambience zones, 3D emitters, voice blips and a beat signal. | Nothing |
| [Dreamers Sky](./addons/dreamers_sky/) | The day and night clock with five phases, presets, weather, and nodes for the sun and moon, the environment, rain, god rays and shooting stars. It drives the `sky_*` uniforms of the shaders. | `dreamers_shaders` |
| [TerraBrush Landscape](./addons/terrabrush_landscape/) | An Unreal-style Landscape mode for TerraBrush terrains: sculpt, paint, foliage and water tools, procedural grass and flowers, lakes, puddles, interaction and atmosphere. | **[TerraBrush](https://github.com/spimort/TerraBrush)** (required, not included), `dreamers_shaders` |

> **TerraBrush Landscape needs TerraBrush.** This repo does not include TerraBrush. Install it at `res://addons/terrabrush/` from [its repo](https://github.com/spimort/TerraBrush) or the Asset Library before you enable the Landscape plugin. All credit for TerraBrush goes to spimort.

<br>

## <img src="./Log/Assets/catppuccin--godot.svg" width="36" alt="Icon" align="left"> Installation

**To try the shaders:** clone the repo and open `project.godot` in Godot 4.8. A gallery opens; use the left and right arrow keys to go from one demo to the next.

**To use them in your game:** copy `addons/dreamers_shaders/` into your project's `addons/` folder, or just the folders you want. Each README lists under *Needs* any other folder a piece uses (usually `core/includes/`).

**To use the systems:** copy the addon folder and follow its README. Dreamers Audio is an editor plugin you enable in *Project Settings > Plugins*; Dreamers Sky is a set of nodes with no plugin to enable; TerraBrush Landscape is a plugin you enable after installing TerraBrush.

Made and tested on **Godot 4.8** with **Forward+**.

<br>

## <img src="./Log/Assets/catppuccin--folder-config-open.svg" width="36" alt="Icon" align="left"> How it's organized

```text
GodotResources-ShadersLibrary/
├── addons/
│   ├── dreamers_shaders/
│   │   ├── _template/         shader and demo template
│   │   ├── core/              shared includes
│   │   ├── vfx/               uber, slash, impact, surface, cosmic, volume, fire, smoke, beam, misc
│   │   ├── post/              full-screen passes and CompositorEffects
│   │   ├── environment/       sky, weather, foliage, water, terrain, space
│   │   ├── npr/               toon shading, outlines, screens
│   │   ├── ui_motion/         UI shaders and their timing
│   │   └── creatures/         manta and fish school
│   ├── dreamers_audio/        audio system and editor dock
│   ├── dreamers_sky/          day and night, weather and sky nodes
│   └── terrabrush_landscape/  Landscape mode for TerraBrush
├── gallery/                   scene that shows every demo
├── guides/                    walkthroughs
├── LICENSES/                  third-party licenses
├── Log/Assets/                banner and icons
├── CREDITS.md
├── TODO.md
└── CHANGELOG.md
```

<br>

## <img src="./Log/Assets/catppuccin--folder-templates-open.svg" width="36" alt="Icon" align="left"> Anatomy of a folder

```text
slash_arc/
├── slash_arc.gdshader     the shader, with its license and credit header
├── slash_arc_demo.tscn    a scene to see it running
└── README.md              what it does, how to use it, parameters and credits
```

Some folders also have a `.gdshaderinc` shared by their shaders, or a small script for pieces that need special mesh data or drive the shader from code. To add a new piece, follow the [template](./addons/dreamers_shaders/_template/).

<br>

## <img src="./Log/Assets/catppuccin--folder-docs-open.svg" width="36" alt="Icon" align="left"> Guides

In [`guides/`](./guides/) I explain how some of the most interesting pieces work: the uber VFX shader, the raymarched smoke, the leaf-card trees and the sky by phases.

<br>

## <img src="./Log/Assets/catppuccin--license.svg" width="36" alt="Icon" align="left"> Credits and license

<div align="center">

<img src="./Log/Assets/support.png" alt="Support" width="40%">

</div>

My code is released under the **MIT** license ([LICENSE](./LICENSE)). Pieces based on other people's work keep their license and credit; the full list with links is in **[CREDITS.md](./CREDITS.md)**.

- **Adapted code:** TTien63, Davidoron, Lateasusual and graphific (CC0), Pixel Dreamer (MIT) and Inigo Quilez's articles, each with their original link.
- **The Godot Shaders Bible:** the smoke and the hemispheric hull use techniques from this book by Fabrizio Espíndola (Jettelly). [You can buy it here](https://jettelly.com/store/the-godot-shaders-bible).
- **TerraBrush:** by [spimort](https://github.com/spimort/TerraBrush), MIT. Required by the Landscape addon and not included.
- **Style:** icons from [Catppuccin VSCode Icons](https://github.com/catppuccin/vscode-icons) and the [Catppuccin Mocha](https://catppuccin.com/palette) palette, MIT.

![MIT](https://img.shields.io/badge/license-MIT-a6e3a1?style=for-the-badge&labelColor=1e1e2e)

<br>

<div align="center">

**Made with love and care!**

<img src="./Log/Assets/SkyeJourneyExport.png" alt="Skye" width="30%">

</div>
