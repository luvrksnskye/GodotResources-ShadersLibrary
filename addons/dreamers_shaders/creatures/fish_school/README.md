# Fish School

A GPU fish school that swims along a `Path3D`. Every fish follows the baked curve at its own speed, sits at its own offset inside a soft tube around the path, sways its tail, yaws and banks into turns.

| | |
|---|---|
| Type | `particles` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `fish_school.gdshader` | The shader. |
| `fish_school_path.gd` | `FishSchoolPath` node: bakes a `Path3D` into the textures the shader reads and sets up the particles. |
| `fish_school_demo.tscn` | Demo scene for `fish_school.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `fish_school.gdshader`.
3. Add a `Path3D`, a `GPUParticles3D` with a `ShaderMaterial` using `fish_school.gdshader` as its process material and a fish mesh as its draw pass, and a `FishSchoolPath` node.
4. Point `FishSchoolPath.path_node` and `fish_particles` at them. It bakes the curve into two float textures (`path_positions`, `path_tangents`) and sets the particle count, lifetime and visibility box. It rebakes when the curve changes; *Rebake* forces it.
5. Set `model_forward` and `model_up` to the axes your fish mesh uses, and `fish_scale` to the size you want.
6. Open `fish_school_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Path** | | | |
| `path_positions` | `sampler2D` |  | default black |
| `path_tangents` | `sampler2D` |  | default black |
| `path_length` | `float` | `1.0` |  |
| `loop_mode` | `int` | `0` | 0 to 1 |
| **Motion** | | | |
| `flow_speed` | `float` | `0.03` |  |
| `speed_variation` | `float` | `0.35` | 0.0 to 1.0 |
| `path_coverage` | `float` | `1.0` | 0.05 to 1.0 |
| **SchoolVolume** | | | |
| `school_radius` | `float` | `3.0` |  |
| `school_radius_vertical` | `float` | `1.5` |  |
| `volume_shimmer` | `float` | `0.35` |  |
| `volume_shimmer_speed` | `float` | `0.6` |  |
| **Swim** | | | |
| `swim_sway_amplitude` | `float` | `0.18` |  |
| `swim_sway_frequency` | `float` | `3.0` |  |
| `swim_yaw_amplitude` | `float` | `0.35` |  |
| `bank_strength` | `float` | `0.6` |  |
| **Appearance** | | | |
| `model_forward` | `vec3` | `vec3(0.0, 1.0, 0.0)` |  |
| `model_up` | `vec3` | `vec3(0.0, 0.0, 1.0)` |  |
| `fish_scale` | `float` | `45.0` |  |
| `fish_scale_variation` | `float` | `0.3` | 0.0 to 1.0 |
| `tint_a` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `tint_b` | `vec4` | `vec4(0.82, 0.9, 1.0, 1.0)` | color |
| **Dust** | | | |
| `dust_interval` | `float` | `0.18` |  |
| `dust_spawn_chance` | `float` | `0.5` | 0.0 to 1.0 |
| `dust_inherit_velocity` | `float` | `0.4` |  |
| `dust_color` | `vec4` | `vec4(0.82, 0.9, 1.0, 1.0)` | color |

### `fish_school_path.gd` exports

| Property | Type | Default | Notes |
|---|---|---|---|
| `path_node` | `Path3D` |  |  |
| `fish_particles` | `GPUParticles3D` |  |  |
| `bake_resolution` | `int` | `256` | 16 to 1024 |
| `loop_mode` | `LoopMode` | `LoopMode.WRAP` |  |
| `aabb_padding` | `float` | `8.0` |  |
| `fish_amount` | `int` | `600` |  |
| `fish_lifetime` | `float` | `3600.0` |  |
| `rebake_action` |  |  | editor button "Rebake" |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
