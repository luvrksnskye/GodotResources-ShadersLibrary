# Sky by phases

Pieces: [`environment/sky/sky_dynamic`](../addons/dreamers_shaders/environment/sky/sky_dynamic/) and [`addons/dreamers_sky`](../addons/dreamers_sky/)

## The idea

A real-time sky usually picks colors from the sun's height. That gives a physically plausible sky, but not an art-directed one: you can't paint a pink dawn and a violet dusk with the sun at the same height. Here the day is split into **phases** instead (dawn, noon, dusk, night and deep night), each with its own painted palette, and the sky is a weighted mix of those palettes. The weights move smoothly as time passes, so dawn melts into noon without ever showing a seam.

The split is clean: `SkyTimeManager` only computes numbers (the weights, the sun and moon directions, a few colors), and every shader that wants to follow the hour reads them as plain uniforms. The sky, the trees, the water and the smoke all agree on what time it is, and each one decides on its own what that time looks like.

## Step by step

1. **The clock.** `SkyPhaseStateMachine` keeps a cycle time and the length of each phase (from the `SkyPreset`). `SkyTimeManager` advances it so a phase lasts `minutes_per_phase` real minutes.
2. **The weights.** For each phase, the state machine measures how far the cycle time is from the phase's center and gives it a weight of 1 inside the phase, falling smoothly to 0 over a band of 15% of the phase past each edge. The five weights are normalized to add up to 1, so at most two phases share the sky at any moment.
3. **Five into four.** The shaders get `sky_phase_weights` as a `vec4`: dawn, noon, dusk, and night plus deep night together. Deep night travels separately as `sky_deep_night_weight`, so shaders that don't care about it can treat it as night.
4. **The sun and the moon.** The sun direction comes from the cycle time with a latitude and a declination, so it rises and sets on a tilted arc. The moon sits exactly opposite. Both go out as `sky_sun_dir` and `sky_moon_dir`.
5. **Publishing.** As time moves, the manager sends the values to the materials in its `materials` list and to any material bound with `bind_material`, setting only the uniforms each shader declares. If the project declares them as global shader parameters, they are set there too.
6. **In the sky shader.** `sky_dynamic` builds the gradient of each phase from five painted stops (horizon, lower, mid, upper, zenith), mixes night toward deep night by `sky_deep_night_weight`, and then adds them up: `dawn * w.x + noon * w.y + dusk * w.z + night * w.w`. The same weights drive everything else in it: the sun's glow, the stars fading in with night, the moon, auroras only in deep night, the meteor shower.
7. **In other shaders.** A shader that just needs "day, twilight or night" uses a helper like `phase_mix(day, twilight, night)`, which is `day * w.y + twilight * (w.x + w.z) + night * w.w`. The `sky_light_tint` uniform from `core/includes/sky_light.gdshaderinc` is even simpler: one color and one night amount that any surface can multiply in with the `SKY_LIT` and `SKY_SHADOW` macros.

## Parameters that change the result the most

- The five palettes in `sky_dynamic` (`dawn_*`, `noon_*`, `dusk_*`, `night_*`, `deep_night_*`): this is where the art direction lives.
- The phase lengths in the `SkyPreset`: a long golden dusk or a short one.
- `minutes_per_phase` on `SkyTimeManager`: how fast a day goes by.
- `latitude_degrees` and `sun_declination_degrees`: how high the sun climbs and how long its shadows are.
- `jump_to_phase("Dusk", "Mid")` and `set_hour()`: the quickest way to check a palette while you paint it.
