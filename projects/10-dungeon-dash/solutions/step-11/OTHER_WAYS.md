# Step 11: Glow and depth of field: other ways

Other ways to build what step 11 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Environment's glow, with its HDR Threshold at 0.2 so the flames' colours pass
it, blooms the brightest parts of the room. A 2 × 2 quad under the camera, drawn first among the
see-through objects, copies the view through a shader that blurs each pixel by how far its spot
is in front of or behind the hero along the ground, so the blocks in front and behind soften
while the sprites draw over it, sharp.

Other ways:
- ★ **Glow on the flames only.** Put a small mesh with **Emission** on, **Energy Multiplier** 3,
  inside each flame, and leave the glow's **HDR Threshold** at 1. Compatibility keeps colours
  brighter than white for the glow: an emissive quad at energy 3 glowed and one at energy 1 didn't,
  and a sprite's **Modulate** above 1 changed nothing. Trade-off: one more mesh per fire, and its
  bright core shows inside the flame. (run)
- ★ **Blur by height on the screen.** A `ColorRect` over the view with a `canvas_item` shader that
  blurs the top and bottom bands of the screen, the tilt-shift look, needs no depth at all and
  blurs the sprites too, as it runs after the 3D is drawn. Trade-off: it blurs whatever is near
  the top of the screen, even the hero when they walk up to the north wall. (not run)
- **Blur the sprites as well.** Give the sprites **Alpha Cut** Discard, so they draw before the
  screen is copied and the blur sees them. Trade-off: with Opaque Pre-Pass, as the lesson's
  sprites use, the blur's copy holds only their depth, not their colour, which is why the quad
  must draw first (with Render Priority 0 every sprite came out black); with Discard the hero's
  layers lose their Sorting Offset order (step 6). (run)
- **Blur by distance from the camera.** Measure `length()` of the view-space point against the
  hero's distance from the camera, as a camera lens would. Trade-off: looking down at 30°, the
  top of the front wall is nearer the camera than its cap and its foot, so the wall came out
  striped, a blurred band between sharp rows (seen in the probe's blur map). (run)
- **The camera's own depth of field.** **Camera3D > Attributes** with CameraAttributesPractical
  and **DOF Blur Far** and **Near**. Trade-off: Compatibility doesn't draw it, and Godot warns
  that it needs Forward+ or Mobile (checked 2026-12-13), so the Web export would lose it. (run)
- **A wider, smoother blur.** Read the screen with `filter_linear_mipmap` and `textureLod()`, so
  one sample covers a whole patch. Trade-off: a stronger blur than 2 pixels of a 320 × 180 view
  needs, and the blocky mip levels can show at this size. (not run)
