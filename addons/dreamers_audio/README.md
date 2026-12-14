# Dreamers Audio

The audio system from *Dreamers Journey*: a sound library you fill from an editor dock, a fluent API to play sounds and music, music that follows the time of day, ambience zones, 3D emitters, character voice blips and a beat signal.

| | |
|---|---|
| Type | Editor plugin, autoload and GDScript classes |
| Godot | 4.8 |
| License | MIT |
| Needs | Nothing. Music by time of day uses `addons/dreamers_sky` when it is there. |

## Install

1. Copy `addons/dreamers_audio/` into your project.
2. Enable **Dreamers Audio** in *Project > Project Settings > Plugins*. The plugin adds the `Audio` autoload (`core/audio_manager.gd`) and the **Audio** dock.
3. When the game starts, `Audio` creates the buses it needs if they are missing: `Music`, `Ambience`, `SFX`, `Voice` and `UI`, all sending to `Master`.

## The sound library

Sounds live in an `AudioLibrary` resource: a dictionary of named `AudioEntry` resources. Its path is the project setting `audio/dreamers_audio/library_path` (default `res://audio/audio_library.tres`).

The **Audio** dock has three tabs:

- **Create**: drop clips, give the sound a name, an output bus, tags, loop, volume and pitch range, and save it to the library.
- **Collection**: every sound in the library, with Play, Stop, Edit and Delete.
- **Outputs**: the audio buses with volume and mute, a field to add a bus, and a button that saves the bus layout.

An `AudioEntry` holds one or more clips (a random one plays each time), the output bus, volume, a pitch range, loop, tags, a cooldown, a voice limit, a priority and 3D settings (max distance, unit size, attenuation).

## Playing sounds

```gdscript
Audio.play(&"door_open")
Audio.play_at(&"splash", global_position)

Sound.of(&"footstep").volume(0.8).random_pitch(0.9, 1.1).at(global_position).play()
Sound.of(&"campfire").loop().follow(self).fade_in(1.0).play()

var hum := Sound.of(preload("res://hum.ogg")).output(&"Ambience").loop().play()
hum.stop(2.0)
```

`Sound.of()` takes a library name or an `AudioStream`. The chain methods are `volume`, `pitch`, `random_pitch`, `fade_in`, `fade_out`, `at` (3D), `at_2d`, `follow`, `loop`, `output`, `delay`, `from` and `on_complete`; a playing sound has `stop`, `pause`, `resume` and `is_playing`.

`Audio` also has `play_ui`, `play_sfx` and `play_sfx_3d` for the optional `ui_bank` and `sfx_bank` (`SoundBank` resources of `SoundEffect`), `play_3d(effect, position)` for a single `SoundEffect`, `play_blip(voice)` for dialogue blips from a `CharacterVoice`, and `set_bus_volume`, `get_bus_volume`, `set_bus_muted` and `is_bus_muted`.

## Music

```gdscript
Music.of(&"theme").fade(2.0).play()

var list := Playlist.of([&"song_a", &"song_b", &"song_c"]).shuffle().fade(1.5)
list.play()
list.next()

var layers := DynamicMusic.of([&"drums", &"bass", &"melody"]).fade(1.0)
layers.play()
layers.layer(2, true)
layers.level(0, 0.5, 2.0)
```

- `Music` plays one track with a crossfade. `Playlist` plays a list in order or shuffled and emits `changed(index)`. `DynamicMusic` plays stems in sync and fades each layer in and out.
- `Audio.push_music(track)` plays a `MusicTrack` over the world music (a boss, a menu) and `Audio.pop_music()` returns to what was playing before.

### Music by time of day

`MusicDirector` (child of `Audio`, reachable as `Audio.music`) plays one `MusicTrack` per sky phase from a `MusicPalette` (`dawn`, `noon`, `dusk`, `night`, `deep_night`). It finds the `SkyTimeManager` from `addons/dreamers_sky` through the `sky_time` group and crossfades on `phase_changed`. Without a sky it stays on dawn.

```gdscript
Audio.music.palette = preload("res://audio/world_music.tres")
```

## Ambience

- `AmbienceZone` (Area3D): plays a looping stream while a body in `player_group` (default `player`) is inside. The highest `zone_priority` wins and zones crossfade over `fade_time`.
- `AmbientEmitter3D` (AudioStreamPlayer3D): a looping `SoundEffect` in the world. `preview_in_editor` lets you hear it in the editor.
- `OneShotEmitter3D` (AudioStreamPlayer3D): plays a `SoundEffect` once, and can free itself when it ends.

## Beat signal

`AudioPulse` (child of `Audio`, as `Audio.pulse`) puts a spectrum analyzer on the `Music` bus, listens to the low end and emits `beat` on each kick. When it hears nothing it falls back to `fallback_bpm`.

```gdscript
Audio.pulse.beat.connect(func(): $Logo.scale = Vector2.ONE * 1.1)
```

## Files

| Folder | What's inside |
|---|---|
| `core/` | `audio_manager.gd` (the `Audio` autoload), `MusicDirector`, `AmbienceDirector`. |
| `kit/` | The fluent API: `Sound`, `Music`, `Playlist`, `DynamicMusic`, and `AudioKit` (the voice pool), `MusicChannel` and `AudioPulse`. |
| `nodes/` | `AmbienceZone`, `AmbientEmitter3D`, `OneShotEmitter3D`. |
| `resources/` | `AudioLibrary`, `AudioEntry`, `SoundBank`, `SoundEffect`, `MusicTrack`, `MusicPalette`, `CharacterVoice`. |
| `editor/` | The **Audio** dock. |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
