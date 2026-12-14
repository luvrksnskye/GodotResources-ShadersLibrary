# Uber VFX

Piece: [`vfx/uber/uber`](../addons/dreamers_shaders/vfx/uber/uber/)

## The idea

Most combat effects are the same few tricks stacked differently: a texture that scrolls, a color ramp, a dissolve, a soft fade where the card meets the ground. Instead of writing a new shader for every slash and puff, one shader body (`uber.gdshaderinc`) does all of it, and each effect is just a material with different values. `uber_add.gdshader` and `uber_alpha.gdshader` are two thin wrappers that include it with additive and alpha blending.

Every effect also needs to move over its life. The shader reads that life from one place: the per-instance `progress` uniform when you drive a single mesh, or `INSTANCE_CUSTOM.y` (the particle's age from 0 to 1) inside a `GPUParticles3D`. Everything that changes over time (scroll, dissolve, flipbook frame, reveal) hangs off that value.

## Step by step

1. **Life.** In `vertex()`, `v_life` is `progress` if it is 0 or more, otherwise `INSTANCE_CUSTOM.y`. That's why `progress` defaults to -1: particles get their age, and a plain mesh can be animated by hand.
2. **Flipbook.** With `flipbook` set to a grid like `(4, 4)`, the UV is moved to the cell for the current life, so a sprite sheet plays once over the particle's life.
3. **Billboard.** `billboard` 1 turns the card to face the camera and spins it by `INSTANCE_CUSTOM.x` (the particle's rotation); 2 keeps the card's own Y axis and only turns around it, for beams and pillars. The model scale is kept, so stretched cards stay stretched.
4. **Base value.** The fragment reads one channel of `base_tex` (`base_channel`), scrolled by time and by life, optionally in polar coordinates (`polar`, for rings and swirls) and pushed by a normal-map distortion. `black_point` and `contrast` crush it into a clean shape.
5. **Color.** That value looks up `ramp_tex`, a horizontal gradient, so one grey texture becomes a hot core with a cooler edge. `ramp_shift` slides the ramp, `tint` and `emission` scale the result, and vertex color multiplies it (so particle color ramps still work).
6. **Dissolve.** A second texture is compared against `dissolve + dissolve_over_life`. The part above the threshold stays, a thin band right at it becomes `edge_color`, and `dissolve_hardness` sets how crisp that edge is.
7. **Alpha.** The value, `alpha`, `mask_tex`, the dissolve cut and the edge give the alpha, then a set of optional fades trims it: `edge_fade` softens the card border (on by default for billboards so you never see a square edge), `vertical_fade` fades the bottom and top, `reveal_axis` wipes the effect in and out along U or V over its life, `soft_distance` fades it where it meets the scene using the depth buffer, and `fresnel_power` keeps only the rim (or, inverted, only the center).

## Parameters that change the result the most

- `base_tex` plus `ramp_tex`: the shape and the colors. A soft noise with a white to pink to violet ramp already reads as magic.
- `contrast` and `black_point`: from soft smoke to hard graphic shapes.
- `dissolve_over_life` with `dissolve_life_start`: the effect holds its shape, then eats itself away with a glowing edge at the end.
- `polar`: turns a horizontal scrolling texture into a ring or a vortex.
- `reveal_axis`, `reveal_end`, `erase_start`: slash trails that draw in and then erase from the back.
- `soft_distance`: keeps ground effects from showing a hard line where they cut into the floor.
