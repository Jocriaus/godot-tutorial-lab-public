# Step 9: Torches that light sprites: other ways

Other ways to build what step 9 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each fire is a scene with a burning picture and an `OmniLight3D`; a short script
moves the light's energy along `FastNoiseLite` noise, so it drifts up and down smoothly. Wall
torches light the walls and the floor, and braziers in front of the hero light the hero.

Other ways:
- ★ **Flicker with an AnimationPlayer.** Key the Light's Energy at a few times in a looping
  animation (2.0, 2.4, 1.7, 2.2 …) instead of writing a script. Trade-off: you draw the rhythm
  yourself and see it on the timeline, but every torch then pulses in step unless you give each a
  different start (Seek) or speed. (not run)
- ★ **SpotLight3D for wall torches.** A spot light pointing down and out from the wall lights a
  pool on the floor and leaves the ceiling dark, the way a torch in a bracket would. Trade-off:
  the cone has a hard edge unless you soften it with Angle Attenuation, and the hero walking
  under it is lit from above, which a Y-billboard barely shows. (not run)
- **A random jump each frame.** `light_energy = base * randf_range(0.8, 1.2)` in `_process`.
  Trade-off: one line, but a new random value every frame jumps instead of drifting, so the light
  strobes at 60 changes a second; noise moves smoothly between values. (not run)
- **Light the sprites from above too.** A Y-billboard faces the camera, so a light behind the
  hero barely reaches their front. A shader on each layer could bend its normal up toward the
  sky, so lights above and behind count too. Trade-off: a shader on every layer of every doll,
  and lighting that no longer matches the floor's. (not run)
- **Fewer, larger lights.** One light per pair of braziers halves the count. Trade-off:
  Compatibility draws at most 8 lights on one object (Project Settings > Rendering > Limits >
  OpenGL > Max Lights Per Object), so fewer lights leave headroom where several rooms are in
  view, but each brazier no longer has its own glow. (not run)
