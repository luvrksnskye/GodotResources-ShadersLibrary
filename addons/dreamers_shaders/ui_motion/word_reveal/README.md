# Word Reveal

Reveals a word drawn in a texture in four beats: a dotted ghost, bands that slide in, a short smear, and the final fill and outline.

| | |
|---|---|
| Type | `canvas_item` shader |
| Godot | 4.8 |
| Renderer | Made and tested on Forward+ |
| License | MIT |
| Needs | `ui_motion/ui_motion_timing/` |

## Files

| File | What it is |
|---|---|
| `word_reveal.gdshader` | The shader. |
| `word_reveal.gd` | `WordReveal` (TextureRect): draws a word into the texture the shader reads and plays the reveal. |
| `word_reveal_demo.tscn` | Demo scene for `word_reveal.gdshader`. |

## How to use it

1. Copy `addons/dreamers_shaders/` into your project, or at least this folder and the ones listed under *Needs*.
2. `WordReveal` (`word_reveal.gd`) does the setup: `set_word(word, font)` draws the word into its texture, `place(baseline, scale)` positions it and `at(t)` sets the reveal time.
3. Use it on a `TextureRect` whose texture holds the word: red is the fill and green the outline.
4. Animate `t` from 0 to about 0.7; below 0 nothing is drawn, and past 0.69 the word stays.
5. Open `word_reveal_demo.tscn` to see it running.

## Parameters

| Uniform | Type | Default | Notes |
|---|---|---|---|
| `t` | `float` | `10.0` |  |
| `seed` | `float` | `0.0` |  |
| `cell` | `float` | `9.0` |  |
| `fill_alpha` | `float` | `0.1` |  |
| `line_alpha` | `float` | `0.3` |  |
| `alpha_k` | `float` | `1.0` |  |

## Credits

By Skye ([@luvrksnskye](https://github.com/luvrksnskye)), made for *Dreamers Journey*. MIT License.
