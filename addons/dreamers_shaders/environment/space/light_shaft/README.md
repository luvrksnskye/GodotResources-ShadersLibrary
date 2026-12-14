# Light Shaft

A long soft beam of light: a quad that turns around its own axis to face the camera, soft across, faded at both ends, with slow drifting noise.

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `light_shaft.gdshader` | The shader. |
| `light_shaft_demo.tscn` | Demo scene for `light_shaft.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` and set its shader to `light_shaft.gdshader`.
3. Use it on a QuadMesh. The node's Y axis is the beam axis; its X and Y scale set the width and the length.
4. Open `light_shaft_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `color` | `vec3` | `vec3(1.0, 0.78, 0.48)` | color |
| `energy` | `float` | `0.35` |  |
| `speed` | `float` | `0.03` |  |
| `seed` | `float` | `0.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
