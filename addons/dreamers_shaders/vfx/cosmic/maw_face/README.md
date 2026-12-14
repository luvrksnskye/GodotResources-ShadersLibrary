# Maw Face

The face of a void maw: a few faint twinkles inside a black core, neon rings collapsing inward and speed lines being sucked into the hole.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `maw_face.gdshader` | The shader. |
| `maw_face_demo.tscn` | Demo scene for `maw_face.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `maw_face.gdshader`.
3. Use it on a camera-facing QuadMesh.
4. `power` is a per-instance uniform: set it on the node with `set_instance_shader_parameter(&"power", value)` (or under *Instance Shader Parameters* in the inspector), so many instances can share one material. `seed` varies each instance.
5. Open `maw_face_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `neon` | `vec4` | `vec4(1.0, 0.32, 0.85, 1.0)` | color |
| `neon_cold` | `vec4` | `vec4(0.45, 0.65, 1.0, 1.0)` | color |
| `white` | `vec4` | `vec4(1.0, 0.96, 1.0, 1.0)` | color |
| `core_frac` | `float` | `0.3` |  |
| `emission` | `float` | `2.6` |  |
| `power` | `float` | `1.0` | per instance |
| `seed` | `float` | `0.0` | per instance |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
