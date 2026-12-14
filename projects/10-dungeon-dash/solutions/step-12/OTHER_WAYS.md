# Step 12: Light through a doorway: other ways

Other ways to build what step 12 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an AreaLight3D the size of the doorway, turned to shine into the room, lays a pale
pool on the floor in front of the door, as if daylight came down the corridor. The crystal scene
carries a second, smaller area light in cool cyan, so the west corner of the room takes its colour.
Neither casts a shadow: Compatibility doesn't draw area light shadows.

Other ways:
- ★ **A SpotLight3D in the doorway.** Point a spot light down and into the room from the top of the
  doorway, with a narrow **Angle** and **Shadow** on, so the pillars throw shadows across the pool.
  Trade-off: a spot light starts from a point, so the pool is round, not the doorway's shape, and
  a shadowed light adds a pass of its own (step 10), which brightens the lit floor again. (not run)
- ★ **The doorway light, wider and softer.** Leave **Range** at 6 and **Energy** at 5, so the light
  reaches the whole room. Trade-off: spread that thin, it barely showed next to the torches: hiding
  the light changed the floor by about 15 of 255 in blue, a change hard to see by eye. Range 3 at
  Energy 16 gives the pool the lesson wants. (run)
- **A shaped light.** Give the area light a picture in **Area > Texture**, such as bars or a
  window frame, so the light carries its pattern. Trade-off: the pattern only tints the light; it
  makes no shadow on the floor, so a barred window doesn't lay bars on the floor. (not run)
- **Area light shadows.** Turn on **Shadow** for the doorway light. Trade-off: in Compatibility it
  changes nothing and Godot prints no warning (measured 2026-12-13); Forward+ draws them. (run)
- **An OmniLight3D in the crystal.** A point light with **Range** 3 inside the crystal lights the
  room around it in every direction, the wall behind it too. Trade-off: it is one more point light
  for the walls and floor, where Compatibility draws at most 8 per object (step 9). (not run)
- **A glowing crystal.** Draw a small mesh with **Emission** inside the crystal, as step 11's other
  ways did for the flames, so the glow blooms around it too. Trade-off: one more mesh, and its bright
  core shows through the sprite's gaps. (not run)
