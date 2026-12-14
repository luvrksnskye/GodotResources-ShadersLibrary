# Template

A starting point for adding a shader to the library. The gallery skips folders whose name starts with `_`, so this one never shows up next to the real pieces.

| File | What it is |
|---|---|
| `template.gdshader` | A small fresnel glow with the header, a palette include, grouped uniforms and a `progress` uniform. |
| `template_demo.tscn` | A demo scene: camera, light, environment and a sphere using the template. |

## Adding a shader

1. Make a folder for it in the right group, for example `vfx/fire/my_flame/`, and put `my_flame.gdshader` in it.
2. Start the file with the header from `template.gdshader`: the SPDX line, the copyright and the *Part of* line. If the piece is based on someone else's work, add a line after them:
   `// Based on "<work>" by <author> (<license>), <link>`
3. Keep the code free of project-specific paths, autoloads and events. Every uniform needs a sensible default, and an effect with a timeline should expose a `progress` uniform from 0 to 1 so it can be animated from an AnimationPlayer.
4. Duplicate `template_demo.tscn` into the folder as `my_flame_demo.tscn` and swap the shader. Only use Godot's primitive meshes in demos. The gallery (`gallery/gallery.tscn`) finds every `*_demo.tscn` on its own.
5. Write a `README.md` for the folder like the other pieces have: what it does, files, how to use it, parameters and credits.
6. Add a `preview.gif` or `preview.png` to the folder if you have one, and an entry in `CHANGELOG.md`.
