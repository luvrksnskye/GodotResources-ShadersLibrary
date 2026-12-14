# Voxel Materialize

Builds any mesh out of light, cell by cell: the surface switches on in voxel cells in a random order that leans bottom-up, each cell flashing cold with a glowing grid as it appears, while small glowing cubes pop out of the surface at the same spots, rise and fade. Then the surface settles into its own material.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `voxel_bits.gdshader` | The shader for the glowing cubes, drawn with a `MultiMesh`. |
| `voxel_materialize.gdshader` | The surface shader: reveals the mesh cell by cell and settles into its own material. |
| `voxel_materialize.gd` | `VoxelMaterialize` node: swaps the materials in and out, builds the cubes from the mesh surface and plays the effect. |
| `voxel_materialize_demo.tscn` | Demo scene for `voxel_materialize.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Add a `VoxelMaterialize` node (`voxel_materialize.gd`) and put your `MeshInstance3D` nodes under it. It reads each surface's material (albedo, vertex color, emission, metallic, roughness) so the end of the effect matches it, and builds the cubes from the mesh surface, so any mesh works, primitives included.
3. Call `play()` or leave *Auto Start* on. `finished` is emitted at the end and, with *Restore On Finish*, the meshes get their own materials back. *Loop* plays it again after *Loop Hold*.
4. `progress` (0 to 1) scrubs the whole effect by hand, in the editor too, and *Editor Animate* loops it in the editor. Press *Rebuild* after you add or change meshes.
5. The two shaders are meant to be driven by the node. The materials it makes are never saved into your scene.
6. Open `voxel_materialize_demo.tscn` to see it running.

## Parameters

### `voxel_bits.gdshader`

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Build** | | | |
| `progress` | `float` | `0.1` | 0.0 to 1.0 |
| `window` | `float` | `0.22` | 0.01 to 1.0 |
| `softness` | `float` | `0.04` | 0.0 to 0.2 |
| `rise` | `float` | `0.01` |  |
| `half_size` | `float` | `0.005` |  |
| **Glow** | | | |
| `cold_color` | `vec4` | `vec4(0.3, 0.78, 1.0, 1.0)` | color |
| `white_color` | `vec4` | `vec4(0.93, 0.97, 1.0, 1.0)` | color |
| `emission_strength` | `float` | `9.0` |  |
| `glitch` | `float` | `0.6` | 0.0 to 1.0 |

### `voxel_materialize.gdshader`

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Build** | | | |
| `progress` | `float` | `0.6` | 0.0 to 1.0 |
| `settle` | `float` | `0.0` | 0.0 to 1.0 |
| `materialize_tail` | `float` | `0.35` | 0.05 to 0.9 |
| `order_bias` | `float` | `0.4` | 0.0 to 1.0 |
| `reveal_softness` | `float` | `0.03` | 0.0 to 0.2 |
| `mesh_min` | `vec3` | `vec3(-0.5)` |  |
| `mesh_size` | `vec3` | `vec3(1.0)` |  |
| `cell_size` | `float` | `0.0625` |  |
| **Glow** | | | |
| `cold_color` | `vec4` | `vec4(0.3, 0.78, 1.0, 1.0)` | color |
| `white_color` | `vec4` | `vec4(0.93, 0.97, 1.0, 1.0)` | color |
| `emission_strength` | `float` | `3.0` |  |
| `glitch` | `float` | `0.6` | 0.0 to 1.0 |
| `line_width` | `float` | `0.04` | 0.0 to 0.5 |
| **Surface** | | | |
| `surface_albedo` | `vec4` | `vec4(1.0)` | color |
| `use_vertex_color` | `bool` | `true` |  |
| `surface_emission` | `vec4` | `vec4(0.0, 0.0, 0.0, 1.0)` | color |
| `surface_emission_energy` | `float` | `0.0` |  |
| `surface_metallic` | `float` | `0.0` | 0.0 to 1.0 |
| `surface_roughness` | `float` | `0.6` | 0.0 to 1.0 |

### `voxel_materialize.gd` exports

| Property | Type | Default | Notes |
|---|---|---|---|
| `progress` | `float` | `1.0` | 0.0 to 1.0 |
| `rebuild_button` |  |  | editor button "Rebuild" |
| **Playback** | | | |
| `auto_start` | `bool` | `true` |  |
| `start_delay` | `float` | `0.2` |  |
| `build_duration` | `float` | `2.4` |  |
| `settle_duration` | `float` | `1.0` |  |
| `loop` | `bool` | `false` |  |
| `loop_hold` | `float` | `1.0` |  |
| `restore_on_finish` | `bool` | `true` |  |
| `editor_animate` | `bool` | `false` |  |
| **Voxels** | | | |
| `voxel_resolution` | `int` | `16` | 2 to 64 |
| `cube_fill` | `float` | `0.82` | 0.2 to 1.0 |
| `protrude_factor` | `float` | `2.2` |  |
| `cube_density` | `float` | `0.35` | 0.0 to 1.0 |
| `max_cubes` | `int` | `8000` |  |
| `order_bias` | `float` | `0.4` | 0.0 to 1.0 |
| **Look** | | | |
| `materialize_tail` | `float` | `0.35` | 0.05 to 0.9 |
| `mesh_glitch` | `float` | `0.6` | 0.0 to 1.0 |
| `cube_glitch` | `float` | `0.6` | 0.0 to 1.0 |
| `mesh_emission` | `float` | `3.0` |  |
| `cube_emission` | `float` | `9.0` |  |
| `cold_color` | `Color` | `Color(0.3, 0.78, 1.0)` |  |
| `white_color` | `Color` | `Color(0.93, 0.97, 1.0)` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
