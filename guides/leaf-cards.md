# Leaf cards

Piece: [`environment/foliage/tree_cards`](../addons/dreamers_shaders/environment/foliage/tree_cards/)

## The idea

A stylized tree crown is hard to model leaf by leaf and hard to shade as a mess of quads. The trick here is to build the crown as a cloud of small cards and let the shader do the work:

- The cards are stored **collapsed**: all four corners of a card sit at the card's center, and the mesh only remembers where the card is, which way its piece of the crown faces, and three numbers in vertex color. The vertex shader rebuilds each quad at runtime, so it can turn it toward the camera, size it by distance and sway it in the wind.
- The **normals are the crown's**, not the cards'. Each card keeps the normal of the round crown surface it came from, so the light falls on the crown as one soft ball with a clean terminator, the way a painter would shade it, while the leaf mask gives it a broken, leafy edge.

`tree_cards.gdshader` draws the cards, `tree_crown_core.gdshader` draws an opaque inner mesh that fills the gaps you would see through the cards, and `tree_bark.gdshader` draws the trunk. All three include `tree_foliage.gdshaderinc` so the colors, light and wind match.

## Step by step

1. **Mesh data.** Each card's vertices share one position (the card center) and one normal (the crown normal there). Vertex color holds a random value per card (red), how deep in the crown the card sits (green) and the card size (blue). UV is the usual 0 to 1 across the card.
2. **Rebuild the quad.** `foliage_card` turns the UV into a corner offset scaled by the size, rolls it by the random value (`card_roll`), and places it either flat on the crown surface or facing the camera (`billboard` blends between the two). It uses the main camera, so shadow passes see the same cards. Far cards grow a little (`distance_grow`) so the crown keeps its volume when cards get small on screen.
3. **Wind.** `foliage_sway` pushes each vertex along the wind by a gust noise. The push grows toward the outside and top of the crown (`radial`, `h`), so the core stays put and the edges move. A small flutter along the normal makes single cards shiver.
4. **Cut the leaf.** The fragment reads `leaf_mask`. Far away the mask's mip level is used to thicken it (`far_keep`), so distant crowns don't dissolve into noise when the texture gets blurry. Cards seen edge on fade out (`edge_fade_start`, `edge_fade_end`), which hides the flat look.
5. **Color.** `foliage_albedo` goes from `leaf_dark` to `leaf_light` with height, varies each card a little, darkens the inner cards toward `shade_color`, and takes the sky's light, tint and cloud shadows.
6. **Light.** The custom `light()` uses a wrapped, softened terminator (`terminator_position`, `terminator_softness`) with a colored shade instead of black, light passing through the leaves when you look toward the sun (`transmit_*`), and a warm bath and backlight when the sun is low at dawn and dusk (`golden_bathe`, `golden_backlight`). Back faces flip their normal so both sides shade alike.
7. **Rims.** A sky-colored rim by day and a cool moon rim at night are added as emission on the outer cards only.

## Parameters that change the result the most

- `card_scale` and `card_size_norm`: how leafy or how clumpy the crown reads.
- `billboard`: 1 always faces the camera (soft, painterly), 0 lies on the crown (more structure, can show gaps).
- `terminator_position` and `terminator_softness`: where the crown turns to shade and how soft that line is.
- `shade_color` and `shade_lift`: the color of the shadow side, the biggest part of the look.
- `alpha_cut` and `far_keep`: how full the crown is up close and far away.
- `wind_strength`, `wind_lean`, `flutter`: calm or windy.
