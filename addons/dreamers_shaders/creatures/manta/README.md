# Manta

Shaders for a glowing manta ray: a toon body with a soft colored terminator, subsurface tint, rim and a night glow that pulses only on bright, saturated parts of the texture, plus three particle materials (a soft glow mote, a fresnel ring pulse and additive trail motes).

| | |
|---|---|
| Type | `spatial` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |

## Files

| File | What it is |
|---|---|
| `manta_glow_particle.gdshader` | Shader. |
| `manta_ring_pulse.gdshader` | Shader. |
| `manta_trail_particle.gdshader` | Shader. |
| `manta.gdshader` | Shader. |
| `manta_demo.tscn` | Demo scene for `manta.gdshader`. |
| `manta_glow_particle_demo.tscn` | Demo scene for `manta_glow_particle.gdshader`. |
| `manta_ring_pulse_demo.tscn` | Demo scene for `manta_ring_pulse.gdshader`. |
| `manta_trail_particle_demo.tscn` | Demo scene for `manta_trail_particle.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or just this folder.
2. Create a `ShaderMaterial` for each shader you need (`manta_glow_particle.gdshader`, `manta_ring_pulse.gdshader`, `manta_trail_particle.gdshader`, `manta.gdshader`).
3. `manta.gdshader` goes on the body mesh. Its textures (albedo, normal, emission, matcap) are optional.
4. The particle shaders go on the draw pass mesh of a `GPUParticles3D` (a small quad or sphere).
5. With `glow_use_sky_night` or `use_sky_night` on, the glow follows `sky_night_strength`; turn it off to use the manual value instead.
6. The `sky_*` uniforms are the sky inputs (colors, sun and moon direction, night strength, phase weights). Leave them at their defaults, set them by hand, or let `SkyTimeManager` from `addons/dreamers_sky` drive them with `bind_material(material)`.
7. Open `manta_demo.tscn`, `manta_glow_particle_demo.tscn`, `manta_ring_pulse_demo.tscn`, `manta_trail_particle_demo.tscn` to see them running.

## Parameters

### `manta_glow_particle.gdshader`

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Glow** | | | |
| `glow_color` | `vec4` | `vec4(0.65, 0.85, 1.0, 1.0)` | color |
| `glow_intensity` | `float` | `2.2` | 0.0 to 8.0 |
| `glow_falloff` | `float` | `2.5` | 0.5 to 6.0 |
| `core_boost` | `float` | `1.6` | 0.0 to 4.0 |

### `manta_ring_pulse.gdshader`

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Look** | | | |
| `pulse_color` | `vec4` | `vec4(0.5, 0.8, 1.0, 1.0)` | color |
| `intensity` | `float` | `4.0` | 0.0 to 20.0 |
| `fresnel_power` | `float` | `3.0` | 0.5 to 8.0 |
| `core_opacity` | `float` | `0.1` | 0.0 to 1.0 |
| **Animation** | | | |
| `shell_alpha` | `float` | `0.0` | 0.0 to 1.0 |
| **Night** | | | |
| `use_sky_night` | `bool` | `true` |  |
| `night_boost` | `float` | `1.5` | 0.0 to 4.0 |
| `night_manual` | `float` | `1.0` | 0.0 to 1.0 |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |

### `manta_trail_particle.gdshader`

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Look** | | | |
| `mote_color` | `vec4` | `vec4(0.55, 0.8, 1.0, 1.0)` | color |
| `intensity` | `float` | `3.0` | 0.0 to 20.0 |
| `softness` | `float` | `2.5` | 0.5 to 8.0 |
| **Night** | | | |
| `use_sky_night` | `bool` | `true` |  |
| `night_boost` | `float` | `1.2` | 0.0 to 4.0 |
| `night_manual` | `float` | `1.0` | 0.0 to 1.0 |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |

### `manta.gdshader`

<details>
<summary>44 uniforms</summary>

| Uniform | Type | Default | Notes |
|---|---|---|---|
| **Color** | | | |
| `albedo_tex` | `sampler2D` |  | color, default white |
| `base_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `alpha_from_albedo` | `bool` | `false` |  |
| **Normals** | | | |
| `normal_tex` | `sampler2D` |  | normal map |
| `normal_strength` | `float` | `0.0` | 0.0 to 2.0 |
| **Lighting** | | | |
| `light_tint_strength` | `float` | `0.5` | 0.0 to 1.0 |
| **Terminator** | | | |
| `terminator_position` | `float` | `0.555` | 0.0 to 1.0 |
| `terminator_hardness` | `float` | `0.7` | 0.0 to 1.0 |
| `terminator_gradient_enabled` | `bool` | `true` |  |
| `terminator_start_color` | `vec4` | `vec4(1.0, 0.956, 0.658, 1.0)` | color |
| `terminator_end_color` | `vec4` | `vec4(1.0, 0.896, 0.665, 1.0)` | color |
| `terminator_width` | `float` | `0.1` | 0.0 to 0.5 |
| **Subsurface Shadow** | | | |
| `sss_color` | `vec4` | `vec4(0.745, 0.509, 0.509, 1.0)` | color |
| `shadow_color` | `vec4` | `vec4(0.546, 0.597, 0.768, 1.0)` | color |
| `shadow_transition` | `float` | `0.3` | 0.0 to 1.0 |
| **Shadow Maps** | | | |
| `occlusion_tex` | `sampler2D` |  | default white |
| `unshaded_tex` | `sampler2D` |  | default black |
| **Metal Specular** | | | |
| `matcap_tex` | `sampler2D` |  | color, default white |
| `metallic_tex` | `sampler2D` |  | default black |
| `metal_matcap_color` | `vec4` | `vec4(0.5, 0.5, 0.5, 1.0)` | color |
| `metal_matcap_boost` | `float` | `2.0` | 0.0 to 4.0 |
| `specular_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `specular_intensity` | `float` | `0.0` | 0.0 to 5.0 |
| `specular_size` | `float` | `0.25` | 0.0 to 1.0 |
| **Emission** | | | |
| `emission_tex` | `sampler2D` |  | default black |
| `emission_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `emission_strength` | `float` | `0.0` | 0.0 to 50.0 |
| **Rim** | | | |
| `rim_enabled` | `bool` | `false` |  |
| `rim_color` | `vec4` | `vec4(1.0, 1.0, 1.0, 1.0)` | color |
| `rim_strength` | `float` | `0.6` | 0.0 to 4.0 |
| `rim_power` | `float` | `3.0` | 0.5 to 8.0 |
| **Opacity** | | | |
| `opacity_tex` | `sampler2D` |  | default white |
| `alpha_scissor` | `float` | `0.5` | 0.0 to 1.0 |
| **Night Glow** | | | |
| `glow_enabled` | `bool` | `true` |  |
| `glow_color` | `vec4` | `vec4(0.58, 0.82, 1.0, 1.0)` | color |
| `glow_strength` | `float` | `6.0` | 0.0 to 50.0 |
| `glow_threshold` | `float` | `0.6` | 0.0 to 1.0 |
| `glow_softness` | `float` | `0.14` | 0.001 to 0.5 |
| `glow_saturation_gate` | `float` | `0.55` | 0.0 to 1.0 |
| `glow_use_sky_night` | `bool` | `true` |  |
| `glow_night_manual` | `float` | `1.0` | 0.0 to 1.0 |
| `glow_pulse_amount` | `float` | `0.15` | 0.0 to 1.0 |
| `glow_pulse_speed` | `float` | `1.2` | 0.0 to 8.0 |
| `sky_night_strength` | `float` | `0.0` | 0.0 to 1.0 |

</details>

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
