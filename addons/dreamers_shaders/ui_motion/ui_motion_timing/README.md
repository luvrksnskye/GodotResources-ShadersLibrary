# UI Motion Timing

Timing helpers for the UI motion shaders: piecewise linear ramps, poses held at a fixed frame rate (`VIDEO_FPS`, 33 frames per second) so motion copied from a video keeps its rhythm, a cubic ease-out, and a check for the reduced motion setting.

| | |
|---|---|
| Type | GDScript |
| Godot | 4.8 |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `ui_motion_timing.gd` | Static timing helpers (`ramp`, `pose`, `frame_of`, `cubic_out`, `reduced`). |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Preload it (`const UIMotion := preload("res://addons/dreamers_shaders/ui_motion/ui_motion_timing/ui_motion_timing.gd")`) and call `UIMotion.ramp(keys, t)` or `UIMotion.pose(keys, t)` with keys as `[time, value]` pairs.

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
