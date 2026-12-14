# Step 13: Pixels that hold still: other ways

Other ways to build what step 13 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the camera glides after the hero, no further than Reach from the room's middle,
and slides only across its own view (its X and Y, never its Z), rounded to whole texels: steps of
one pixel of the 320 × 180 picture at the depth of the spot it looks at. While the hero walked
west, the east of the room either held still or moved exactly one pixel each frame, with at most
about 5% of its pixels changing.

Other ways:
- ★ **Smooth motion with the leftover.** Draw the 3D into a SubViewport one pixel larger than the
  view on each side, snap the camera as the lesson does, and move the SubViewportContainer by the
  part of the move the snap threw away, in window pixels: at 4× the picture can slide in quarter
  pixels, smooth, while its pixels still hold still. Trade-off: the 3D moves into a SubViewport,
  so the step 5 scaling and the depth blur's screen read move with it. (not run)
- ★ **An orthographic camera.** With **Projection** Orthogonal, everything moves the same number
  of pixels whatever its depth, so the snap is exact everywhere, not only at the spot looked at.
  Trade-off: the room loses its perspective: the side walls' faces vanish and the back of the room
  is no smaller than the front, which is half of the HD-2D look. (not run)
- **No snapping.** Let the camera glide freely. Trade-off: measured over the same walk, 7 to 30%
  of the pixels in the east of the room changed every frame as the blocks' pixels crawled, against
  at most about 5% with the snap. (run)
- **Follow along the ground.** Move the camera by the hero's own move on the ground, keeping its
  offset. Trade-off: walking north then moves the camera toward the room as well as up, so the
  picture grows as it slides; in a probe, moving the camera 12 cm north (two texels) matched a
  one-pixel shift in only 81% of its pixels, against over 99% when it slid one texel up its own
  Y. (run)
- **A fixed camera per room.** Leave the camera where step 5 put it, as steps 5 to 12 did. A
  camera that never moves never shimmers. Trade-off: the room feels flat, as nothing moves against
  the walls, and the co-op camera of step 36 needs a moving one anyway. (not run)
- **Snap the sprites too.** Round each sprite's drawn position to the texel grid as well, so the
  hero's own pixels step with the room's. Trade-off: the hero's walk looks steppy at low speed,
  and the doll's layers must all move together. (not run)
