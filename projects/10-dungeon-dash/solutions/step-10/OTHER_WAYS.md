# Step 10: Shadows and depth: other ways

Other ways to build what step 10 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the two wall torches cast shadows (Energy down to 1.5 to make up for it); the
braziers don't, so the light on the hero stays as it was. Each brazier stands on a blob shadow
like the hero's, and depth fog the colour of the background thickens from 28 m to 38 m, so the
back of the room fades into the dark.

Other ways:
- ★ **Shadows on the braziers too.** Turn on **Shadow > Enabled** in `brazier.tscn` as well.
  Trade-off: in Compatibility a light with a shadow is drawn in a pass of its own and added on
  top, so where other light already falls it brightens more than the same light without a
  shadow: with all four fires shadowed at step 9's energies, the front wall went from 0.39 to
  0.43 in brightness and the hero's helmet turned almost white. Two more cube shadow maps to
  draw, too. (run)
- ★ **Exponential fog.** Leave **Mode** at Exponential and set **Density** to about 0.02. Trade-off:
  it thickens with distance from the camera, and the whole room is about 30 m away, so it dims
  the front wall nearly as much as the back (measured: the front wall 0.43 to 0.32, the back
  0.20 to 0.11): a dimmer room, not a deeper one. Depth fog's Begin and End pick out the room's
  own depths. (run)
- **Let the sprites cast shadows.** Set the hero's layers' **Cast Shadow** to On. Trade-off: a
  billboard's shadow is the flat picture, turned toward the camera, so from a torch beside the
  hero it shrinks to a sliver and swings as the camera moves; the blob stays the same under any
  light. (not run)
- **Height fog.** **Fog > Height** 0 and a **Height Density** above 0 thicken the fog below the
  floor, so what lies under the room's edge falls into the dark. Trade-off: this room has nothing
  below the floor yet; it pays off once a room has pits. (not run)
- **Volumetric fog.** The Environment's **Volumetric Fog** gives light shafts through the fog.
  Trade-off: Forward+ draws it and Compatibility doesn't, so the Web export would lose it. (not
  run)
