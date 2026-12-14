# TerraBrush Landscape

An Unreal-style Landscape mode built on top of [TerraBrush](https://github.com/spimort/TerraBrush): manage, sculpt, paint, foliage and water tools with a brush gizmo and undo, plus procedural grass and flowers, water bodies, puddles, grass and water interaction, mist, fireflies, petals, rain, god rays, water vapor and a star shower. It is all GDScript and shaders that edit the same zone images TerraBrush saves and send them to the GPU live. TerraBrush itself is not changed.

| | |
|---|---|
| Type | Editor plugin and runtime nodes |
| Godot | 4.8 |
| License | MIT |
| Needs | **TerraBrush** (required, not included), `addons/dreamers_shaders/` (for lake water). `addons/dreamers_sky/` is optional. |

## Requirement: TerraBrush

This addon **does not include TerraBrush** and does nothing without it. Install it first:

1. Get the GDExtension build of TerraBrush from [its repository](https://github.com/spimort/TerraBrush) or the Godot Asset Library.
2. Put it at `res://addons/terrabrush/`. The Landscape shaders include TerraBrush's own shader files from that path, and the tools use its brushes and icons.
3. Enable TerraBrush and restart the editor.

TerraBrush is made by **spimort** and released under the MIT License (copy in [`LICENSES/MIT-TerraBrush.txt`](../../LICENSES/MIT-TerraBrush.txt)). If you use it, give the TerraBrush repository a star.

If the Landscape plugin is enabled without TerraBrush, it shows a warning and stays off.

## Install

1. Install TerraBrush as above.
2. Copy `addons/terrabrush_landscape/` and `addons/dreamers_shaders/` into your project. Add `addons/dreamers_sky/` too if you want the landscape to follow a day and night cycle.
3. Enable **TerraBrush Landscape** in *Project > Project Settings > Plugins*.

When enabled, the plugin declares the global shader parameters its shaders read, under *Project Settings > Shader Globals*:

| Global | Written by |
|---|---|
| `sky_phase_weights`, `sky_top_color`, `sky_horizon_color`, `sky_sun_color`, `sky_sun_dir`, `sky_moon_dir`, `sky_night_strength`, `sky_cloud_shadow`, `sky_light_tint` | `SkyTimeManager` from `addons/dreamers_sky`, when the scene has one. Otherwise they keep their defaults. |
| `sky_fog_color`, `sky_fog_params`, `sky_fog_glow` | `SkyEnvironmentDriver` from `addons/dreamers_sky`. |
| `player_position` | The first node in the `grass_interactors` group. |
| `landscape_interaction`, `landscape_interaction_rect`, `landscape_ripples`, `landscape_ripples_rect` | `LandscapeInteraction`. |
| `landscape_ground`, `landscape_ground_normal`, `landscape_ground_rect` | `LandscapeGrass`, when `match_ground` is on. |
| `landscape_rain`, `landscape_wetness` | `Landscape`. |
| `landscape_star_shower` | `LandscapeStarShower`. |
| `landscape_wet_feet` | `LandscapeInteraction`. |

It also reads three project settings:

| Setting | What it does |
|---|---|
| `terrabrush_landscape/default_grass` | Path to a TerraBrush `FoliageDefinitionResource` used when you add grass. |
| `terrabrush_landscape/flower_sets` | A dictionary of name to scene path for the *Flower Set* list in the Foliage mode. |
| `rendering/landscape/quality` | 0 Low, 1 Medium, 2 High, 3 Ultra. |

## Getting started

- **Existing terrain:** select the TerraBrush node, then *Project > Tools > Landscape: Add Editor To Selected TerraBrush*. A `Landscape` child appears and the Landscape dock opens.
- **New terrain:** *Project > Tools > Landscape: New Landscape...* (zone size, zones X and Z, base height, data folder, texture sets, toon material).
- Select the `Landscape` node to edit. Selecting the TerraBrush node still opens the original TerraBrush tools.
- The dock is in English and Spanish (the ES / EN button in its header). The **?** button shows the getting started guide, and every tool has a card with its mouse and key controls.
- At runtime the `Landscape` node puts characters back on the ground if they spawn or sink below the terrain (`rescue_falling_bodies`, `rescue_lift`).

## Modes and tools

| Mode | Tools |
|---|---|
| Manage | Components (click to add a zone, Shift+Click to remove), zone size and resolution, heightmap import and export, rebuild, save data, quality preview |
| Sculpt | Sculpt, Smooth, Flatten, Ramp, Erosion, Hydro Erosion, Noise, Retopologize, Visibility (holes), Copy and Paste |
| Paint | Paint, Smooth, Flatten and Noise on texture layers (weight blended), foliage density, lake water and custom masks |
| Foliage | Paint, Erase, Single, Fill and Reapply for meshes and whole scenes, procedural grass and flowers, and the atmosphere nodes |
| Water | Lake, River, Edit (drag, Shift+Click delete, Ctrl+Click insert), Carve Terrain, Puddles, Interaction |

Retopologize relaxes points along the slope. A heightmap cannot move vertices sideways, so this evens out stretched slopes instead.

### Shortcuts

With the mouse over the 3D viewport and the `Landscape` node selected:

| Keys | Action |
|---|---|
| Shift+1 to 5 | Manage, Sculpt, Paint, Foliage, Water |
| 1 to 9, 0 | Tool in the current mode |
| `[` and `]` | Brush size |
| Shift+`[` and `]` | Strength |
| Alt+`[` and `]` | Falloff |
| Ctrl+Wheel, Ctrl+Shift+Wheel | Size, strength |
| Shift while painting | Invert (lower, erase, refill holes) |
| Ctrl+Click (Flatten) | Pick the target height |
| Enter, Esc (Ramp) | Build, reset |
| Ctrl+C, Ctrl+V, Esc (Copy and Paste) | Copy, paste mode, cancel |
| L (Paint) | Layer view overlay (texture layers while Alt is held) |

Every stroke, fill, import, zone change, mask change and resize is one undo step. Edited images are written to the TerraBrush data folder when the scene is saved, or with *Manage > Save Data*.

## Foliage

Drop meshes or scenes on the Foliage Types list (or use *Add Type* and *Add Selected Files*), select the types to paint and brush. Each type has its own density, spacing, scale range, yaw, slope alignment, z offset, slope, height and texture-layer filters, shadows, cull distance and simple collision. *Center Pivot* fixes models whose pivot is far from the mesh. Instances are drawn as MultiMesh cells with distance culling, follow the ground when you sculpt, never land in water and are saved to `LandscapeFoliage.res` in the TerraBrush data folder.

## Procedural grass and flowers

`LandscapeGrass` grows from a texture layer, a mask, a TerraBrush foliage layer or everywhere (`source`). Placement, height, density, wind and bending run on the GPU, so sculpting and painting show live. A ring of chunks follows the camera with three levels of detail.

- `style`: `DREAMERS` (a painterly look with a color gradient, variation noise, trails where characters walked, two-noise wind, lights and shadows) or `TERRABRUSH_SHADER` (TerraBrush's own foliage shader).
- `size`: `SHORT`, `NORMAL`, `TALL` or `CUSTOM` (`size_multiplier`).
- *Natural Variation*: density, per-clump scale and width, random tilt, slope alignment and burial depth. In the Foliage mode, *Natural Look* applies values that suit grass, flowers or clovers, and *Even Look* resets them.
- `match_ground`: the grass reads the terrain material, takes the ground color at its roots, fades into it far away and at the edges of the painted area.
- `definition`: a TerraBrush `FoliageDefinitionResource`; the grass takes its mesh, palette and wind texture (*Add Grass From TerraBrush Foliage* does this from the panel).
- `clover`: low clover patches under the grass, with a light procedural mesh.
- The grass follows the sky: soft terminator, cool shadows at night, light through the tips against the sun, golden hour, dew at dawn, bioluminescent tips at night, and a darker, droopier, shinier look in the rain.

## Water, puddles and interaction

- `LandscapeWaterBody`: a lake (closed shape) or a river (path with width). By default its surface uses the `pond_water` shader and `PondWater` script from `addons/dreamers_shaders`, with ripples from the interaction. With `use_pond_water` off it uses its own `landscape_water` shader. *Carve Terrain* digs the bed and raises the banks.
- `LandscapePuddles`: puddles wherever the `puddles` mask is painted, with wet edges, sky reflection, rain drops and footstep ripples.
- `LandscapeInteraction`: small GPU fields around the camera. Grass bends on a spring under the feet and springs back, keeps a trail where characters walked, and lies down in a nest where one sits. Water and puddles get a ripple simulation, splashes and a 3D water crown on hard landings.

**Making a character interact:** add any `Node3D` that follows it (for example a child at its feet) to the `grass_interactors` group. Optional `radius` and `strength` properties on that node set its size and push. If an ancestor of that node has the signals `landed(fall_speed)`, `jumped(double)`, `dodged()` or `boosted()`, or a descendant has `hit_world(point, normal)`, they are connected on their own and send a shockwave through the grass and water. Any script can also call:

```gdscript
LandscapeInteraction.burst(get_tree(), global_position, 4.0, 1.0)
```

`LandscapeGrass` adds a `LandscapeInteraction` at runtime when the scene has none.

## Atmosphere

All of these follow the sky (phase weights, sky colors, rain), so they change with the hour and the weather. Add them from *Foliage > Atmosphere*:

| Node | What it does |
|---|---|
| `LandscapeMist` | Thin layers that hug the terrain around the camera, gather in valleys, drift and part around the player. |
| `LandscapeFireflies` | Fireflies and glowing motes at night, golden pollen by day. They hide in the rain. |
| `LandscapePetals` | Petals and grass bits in the grass colors and wind, more at dusk and in gusts. |
| `LandscapeRain` | Rain streaks around the camera while the sky rains (`force_rain` to preview). |
| `LandscapeGodRays` | Soft shafts along the sun, or the moon at night, warm and long at dawn and dusk. |
| `LandscapeWaterVapor` | Wisps rising from lakes and rivers near the camera, thickest at dawn. |
| `LandscapeStarShower` | Between night and deep night, star fragments fall, burst on landing, push the grass and rest glowing for a while. Set `fragment_mesh` to your own mesh; without one it uses a small octahedron. `force_shower` triggers it by hand. |

*Add Test Kit* adds what is missing (mist, fireflies, petals, rain and a `LandscapeTester`). Play the scene and use:

| Key | Action |
|---|---|
| E | Star shower on or off |
| B | Splash and shockwave at the player |
| T | Rain on or off (through the sky's weather, when there is a `SkyTimeManager`) |
| Q | Next quality level |
| H | Hide the help |

## Rain and the sky

The `Landscape` node finds the sky through the `sky_time` group (`SkyTimeManager` from `addons/dreamers_sky` joins it) and reads `get_weather_value("rain_intensity")`. It publishes `landscape_rain`, and `landscape_wetness` rises in `wet_seconds` while it rains and dries in `dry_seconds`. `rain_override` forces rain for testing. Without a sky, everything stays dry and at its default hour.

## Quality

```gdscript
Landscape.set_quality(get_tree(), Landscape.Quality.LOW)
```

Or set `rendering/landscape/quality`. It scales grass distance and density, the ground map, grass shadows, the interaction and ripple fields, mist layers, fireflies and petals at runtime without changing saved values. `LandscapeRenderQuality` applies the same level to the scene's environment and shadows while the game runs, starting from the values the scene was made with. *Manage > Quality* previews it in the editor.

## For your own modules

The `Landscape` node is the hub:

- Signals: `heights_changed(world_rect)`, `layers_changed(kind, index, world_rect)`, `landscape_rebuilt`.
- Queries: `get_height(position)`, `get_normal(position)`, `get_layer_weight(texture_index, position)`, `get_mask(&"puddles", position)`, `get_world_rect()`.
- Materials: add a `ShaderMaterial` to `bound_materials` or call `bind_material(material)`. Nodes in the `landscape_listeners` group get `_on_landscape_bind(landscape)` after every rebuild.
- The bound arrays (heights, splatmaps, water, foliage, masks) exist only at runtime. A node that owns a bound material calls `LandscapeData.strip_runtime(material)` on `NOTIFICATION_EDITOR_PRE_SAVE` and `LandscapeData.restore_runtime(material, kept)` on `NOTIFICATION_EDITOR_POST_SAVE`, so scenes never store them.
- In a shader, `#include "res://addons/terrabrush_landscape/shaders/landscape_sampling.gdshaderinc"` gives `landscape_height`, `landscape_normal`, `landscape_is_hole`, `landscape_layer_weight`, `landscape_mask` and `landscape_water_depth`. Do not combine it with TerraBrush's clipmap include in the same shader.
- Masks: `mask_layers` holds `LandscapeMaskLayer` resources (name, preview color, default value), saved as `Mask_<name>_<x>_<y>.res` in the data folder.

## Messages that come from TerraBrush

With some TerraBrush builds on Godot 4.8, the output shows lines like `Object 'AngleRangeSelector' already has member 'value'` (and the same for `TextureSetResource` and `MetaInfoLayerResource`) when the editor starts, and the shader editor lists unused uniforms such as `NumberOfZones` in TerraBrush's include files. Both come from TerraBrush, not from this addon, and do not affect it.

## Files

| Folder | What's inside |
|---|---|
| `core/` | Runtime: the `Landscape` hub, `LandscapeData` (zone grid, GPU and collision sync, raycast), IO, manage, masks, foliage, grass, interaction, water, puddles and the atmosphere nodes. |
| `editor/` | The plugin, dock, brush, gizmo, layer view, stroke recorder and the English and Spanish texts (`landscape_i18n.gd`). |
| `tools/` | One file per tool, all extending `LandscapeTool`. |
| `shaders/` | Grass, flowers, clover, water, puddles, mist, fireflies, petals, rain, god rays, star shower, the GPU fields and the sampling include. |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.

Built on [TerraBrush](https://github.com/spimort/TerraBrush) by **spimort** (MIT), which this addon requires but does not include.
