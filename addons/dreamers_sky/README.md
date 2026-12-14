# Dreamers Sky

The day and night system from *Dreamers Journey*: a clock that walks the sky through five phases, presets with the colors of each phase, weather, and nodes for the sun and moon, the environment, rain, god rays and shooting stars. It feeds the `sky_*` uniforms of the shaders in `addons/dreamers_shaders`.

| | |
|---|---|
| Type | GDScript classes (no plugin to enable) |
| Godot | 4.8 |
| License | MIT |
| Needs | `addons/dreamers_shaders/` for `sky_dynamic` and the `god_ray_shaft` shader |

## Quick start

1. Copy `addons/dreamers_sky/` and `addons/dreamers_shaders/` into your project.
2. Add a `WorldEnvironment` with a `Sky` whose material is a `ShaderMaterial` using `environment/sky/sky_dynamic/sky_dynamic.gdshader`. Give it the `SkyEnvironmentDriver` script.
3. Add a `SkyTimeManager` node. Set `default_preset` to `presets/deep_forest.tres` (or your own `SkyPreset`), and add the sky material to `materials`. Time starts flowing on its own when the game runs (`flow_in_game`).
4. Add a `DirectionalLight3D` with the `SkySunLight` script for the sun, and a second one with `role` set to the moon.
5. Run the scene. With `preview_in_editor` on, the editor shows the sky at `start_time`, so you can scrub the hour from the inspector.

## SkyTimeManager

The clock. Its day has five phases, `Dawn`, `Noon`, `Dusk`, `Night` and `DeepNight`, each split into the subphases `Early`, `Mid` and `Late`. A phase lasts `minutes_per_phase` real minutes, and the phase lengths come from the preset.

Each frame it computes the sun and moon directions (from `sun_azimuth_degrees`, `latitude_degrees` and `sun_declination_degrees`), the phase weights, the sky colors, the night strength, cloud shadows and star trails, and publishes them as shader parameters:

`sky_phase_weights`, `sky_top_color`, `sky_mid_color`, `sky_horizon_color`, `sky_sun_color`, `sky_sun_dir`, `sky_moon_dir`, `sky_night_strength`, `sky_deep_night_weight`, `sky_light_tint`, `sky_cloud_shadow`, `sky_day_time`, `sky_meteor_intensity`, `sky_star_axis`, `sky_star_trail_active`, `sky_star_trail_angle`, `sky_star_trail_arc`.

They reach a shader in two ways:

- **Per material.** Add the material to `materials`, or call `bind_material(material)` from code (`unbind_material` to stop). Only the uniforms the shader declares are set.
- **As global uniforms.** If your project declares any of those names under *Project Settings > Shader Globals*, they are set as globals too. This is optional; the Landscape addon declares them for you.

```gdscript
var sky := SkyTimeManager.current
sky.bind_material($Lake.material_override)
sky.set_hour(18.5)
sky.jump_to_phase("Night", "Mid")
sky.phase_changed.connect(func(phase, sub): print(phase, " ", sub))
```

Other useful calls: `set_day_time(t)` (0 to 1), `set_paused`, `get_hour`, `get_clock_text`, `get_phase_name`, `get_phase_weights`, `get_day_count`, `transition_to_preset(preset, seconds)`, `set_weather_override(name, value)` and `get_weather_value(name, default)`.

Signals: `phase_changed`, `subphase_changed`, `milestone_reached`, `day_completed`, `time_changed`, `hour_changed`.

The first `SkyTimeManager` in the tree becomes `SkyTimeManager.current` and joins the `sky_time` group, which is how the other addons find it. A second one placed later forwards its settings to the first instead of running its own clock.

## SkyPreset

A resource with the length of each phase and, for each phase, the sky top, horizon and sun colors, plus the ambient light settings. `presets/deep_forest.tres` is the one the game used. Use `SkyZone` or `transition_to_preset` to blend to another preset.

## Weather

`WeatherDirector` moves between five weathers: `clear`, `cloudy`, `drizzle`, `rain` and `storm`. It blends cloud cover, grey, rain, sun dimming and wind, holds each weather for a while, picks the next one on its own when `automatic` is on and throws lightning during storms. It tells the sky through `set_weather_override`, so `get_weather_value("rain_intensity")` gives the current rain anywhere.

```gdscript
$WeatherDirector.force(&"storm")
$WeatherDirector.set_automatic(false)
print($WeatherDirector.label(), $WeatherDirector.values())
```

`suspend(node)` and `resume(node)` pause the weather (for an indoor scene); while suspended the sky has no weather on it. It emits `weather_changed(weather)`.

## Nodes

| Node | Extends | What it does |
|---|---|---|
| `SkySunLight` | DirectionalLight3D | Follows the sun (or the moon, with `role`), with the energy and color of the hour. |
| `SkyEnvironmentDriver` | WorldEnvironment | Ambient light, exposure and desaturation per phase, extra fog while it rains, and the `sky_fog_*` parameters other shaders can read. |
| `SkyZone` | Area3D | Blends to its `preset` while a body in `player_group` is inside, or for the whole scene with `is_global`. |
| `SkyRain3D` | GPUParticles3D | Rain that follows the camera and emits by the weather's rain intensity. Give it your own process and draw materials; a child named `SkyRainSplash3D` becomes the splash sub-emitter (the `rain_splash` shader fits it). |
| `GodRayShaft` | MeshInstance3D | Builds a cone mesh with the `god_ray_shaft` shader and aims it along the sun. |
| `ShootingStarSpawner` | GPUParticles3D | Emits shooting stars in bursts at night. Use the `shooting_star` shader for its draw pass. |
| `SkyDebugController` | Node | Keys for testing: `1` to `6` jump between phases, `Space` toggles time, hold `F` to fast-forward (`Shift+F` faster), `R` stops time, `D` toggles the HUD. |

## Files

| Folder | What's inside |
|---|---|
| `core/` | `SkyTimeManager` and `SkyPhaseStateMachine`. |
| `resources/` | `SkyPreset`. |
| `presets/` | `deep_forest.tres`. |
| `weather/` | `WeatherDirector`. |
| `nodes/` | The nodes in the table above. |
| `tools/` | `SkyDebugController`. |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
