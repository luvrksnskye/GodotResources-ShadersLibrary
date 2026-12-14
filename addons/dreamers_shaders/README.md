# Dreamers Shaders

Every shader in the library. Copy this whole folder into your project's `addons/`, or copy only the piece folders you want plus anything their README lists under *Needs* (usually `core/includes/`).

| Folder | What's inside |
|---|---|
| [core/](./core/) | Shared includes: palette, sky light, cloud shadows, space color helper, SDF noise. |
| [vfx/](./vfx/) | The uber shader, slashes, impacts, surface effects, cosmic effects, volumes, fire, smoke, a beam and misc effects. |
| [post/](./post/) | Full-screen passes and two CompositorEffects. |
| [environment/](./environment/) | Sky, weather, foliage, water, terrain and space. |
| [npr/](./npr/) | Toon shading, outlines, metal and gold, glowing screens. |
| [ui_motion/](./ui_motion/) | `canvas_item` shaders for animated UI and their timing helpers. |
| [creatures/](./creatures/) | A glowing manta and a GPU fish school. |
| [_template/](./_template/) | A template for adding new pieces. |

## Things every piece shares

- **No setup needed.** Every uniform has a default, so a material with just the shader already shows something. There are no global shader parameters to declare.
- **Sky inputs.** Uniforms named `sky_*` (colors, sun and moon direction, night strength, phase weights) describe the current sky. Leave them at their defaults, set them yourself, or let `SkyTimeManager` from [`addons/dreamers_sky`](../dreamers_sky/) drive them with `bind_material(material)`.
- **Animation.** Effects with a timeline expose `progress` from 0 to 1. Many make it a per-instance uniform, set with `set_instance_shader_parameter`, so one material can serve many instances. Particle shaders read the particle's age instead when `progress` is left at -1.
- **Demos.** Every shader has a `*_demo.tscn` next to it, built only from Godot's primitive meshes. Open `res://gallery/gallery.tscn` to browse them all.
