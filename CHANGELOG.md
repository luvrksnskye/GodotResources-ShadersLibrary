# Changelog

## Unreleased

The first full release: everything from the Godot edition of *Dreamers Journey*, cleaned up to work on its own in Godot 4.8.

### Shaders (`addons/dreamers_shaders`)

- 107 pieces with their own README, the full parameter list and a demo scene built from Godot's primitive meshes.
- VFX: the uber shader, slashes, impacts, surface effects, cosmic effects, volumes, fire, smoke, the beam and misc effects.
- Screen and post: full-screen passes and two CompositorEffects (Lens FX and Space Tone).
- Environment: sky, weather, foliage, water, terrain and space.
- NPR / toon, UI motion and creatures (manta and fish school).
- Core includes: the Catppuccin Mocha palette, sky light, cloud shadows, a space color helper and SDF noise.
- Sky inputs are regular uniforms with defaults, so every shader works without global shader parameters. `SkyTimeManager.bind_material` can drive them.
- Small helper scripts where a shader needs special data: `FishSchoolPath`, `ShardMesh`, `SpikeStarMesh`, `MetaballsOrbit`, `SmokeVolume`, `PondWater`, `OrbGenesis`, `RowFlare` and `WordReveal`.
- Every shader compiles on Forward+ with no errors or warnings.

### Systems

- `addons/dreamers_audio`: sound library and editor dock, fluent `Sound` and `Music` API, playlists, layered music, music by time of day, ambience zones, 3D emitters, voice blips and a beat signal.
- `addons/dreamers_sky`: `SkyTimeManager` with five phases, presets, weather, and nodes for the sun and moon, the environment, rain, god rays and shooting stars.
- `addons/terrabrush_landscape`: an Unreal-style Landscape mode on top of TerraBrush, with procedural grass, water, interaction and atmosphere. Requires TerraBrush, which is not included.

### Repo

- Gallery scene that finds every demo on its own.
- Showcase with screenshots and GIFs from the game in the main README.
- Credits for every adapted piece in `CREDITS.md`, the folder READMEs and the shader headers.
