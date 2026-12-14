# NPR / toon

Toon shading for characters and props, outlines, metal and gold, and glowing screens.

Every folder has its own README with the files, how to use it and every parameter.

| Piece | What it is | Credit |
|---|---|---|
| [Hull Hemispheric](./hull_hemispheric/) | A hull material lit by a hemispheric ambient instead of the engine's. | Technique from The Godot Shaders Bible |
| [Inner Light](./inner_light/) | A glowing core that blends from a danger color to white along the mesh, breathes softly, shines brighter at night and flares when excited. | MIT |
| [LED Screen](./led_screen/) | An LED face screen that shows one cell of a face atlas. | MIT |
| [Outline](./outline/) | An inverted-hull outline as a next pass, with an optional constant width on screen and alpha scissor for cut-out textures. | MIT |
| [Outline Screen Px](./outline_screen_px/) | An inverted-hull ink line as a next pass, pushed out a constant number of pixels on screen and only near the camera (it thins to nothing between `fade_start` and `fade_end`). | MIT |
| [Toon Body](./toon_body/) | A complete toon material for characters and props. | MIT |
| [Toon Body Sway](./toon_body_sway/) | Toon Body with plant wind. | MIT |
| [Toon Face](./toon_face/) | Toon face shading driven by an SDF shadow map. | MIT |
| [Toon Gold Sky](./toon_gold_sky/) | Polished toon gold. | MIT |
| [Toon Metal](./toon_metal/) | Toon metal. | MIT |
| [Toon Stepped](./toon_stepped/) | Stepped toon shading with a set number of light levels, a highlight band, a tint, an optional base texture and an optional ambient occlusion map. | MIT |
