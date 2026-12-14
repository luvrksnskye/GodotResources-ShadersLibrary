# Core

Shader includes that other pieces share. Keep this folder when you copy single pieces that list `core/includes/` under *Needs*.

| File | What it is |
|---|---|
| `includes/catppuccin_mocha.gdshaderinc` | The [Catppuccin](https://catppuccin.com/) Mocha palette as `vec3` constants (`MOCHA_PINK`, `MOCHA_MAUVE` and the rest). |
| `includes/sky_light.gdshaderinc` | The `sky_light_tint` uniform (sky light color in rgb, night amount in alpha) and the `SKY_LIT`, `SKY_SHADOW` and `SKY_NIGHT` macros that tint a color by it. |
| `includes/cloud_shadow.gdshaderinc` | Moving cloud shadows on the ground from `sky_cloud_shadow` and `sky_sun_dir` (`cloud_shadow`, `apply_cloud_shadow`). |
| `includes/space_light.gdshaderinc` | `space_linear`, an sRGB to linear conversion the space shaders use for their palettes. |
| [`includes/sdf_noise/`](./includes/sdf_noise/) | Smooth minimum and maximum plus a fractal sphere-field noise (fBM built from SDF spheres). |

Every uniform these files declare has a default, so a shader that includes them works on its own. `SkyTimeManager` in `addons/dreamers_sky` can drive the `sky_*` ones with `bind_material`.
