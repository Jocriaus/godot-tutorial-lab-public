# Step 23: How the art and sounds were made: other ways

Other ways to build what step 23 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: rebuild everything from the Lua, Bfxr and Boscaceoil sources with the course's build
scripts.

Other ways:
- ★ **Make a SpriteFrames by hand:** the SpriteFrames panel's "Add frames from a Sprite Sheet" button,
  with the grid size set to the cell size, does by clicks what `make_resources.gd` does in code.
  Trade-off: per-animation clicking; speed and loop are easy to get wrong. (not run)
- **Reimport from a terminal:** `godot --headless --path <project> --import` imports copied-in files
  and quits, without opening the editor. (not run; flag in `--help`)
- **Hand-drawn art outside the course:** Aseprite's own `--sheet` and `--data` options export a sheet
  and JSON from a `.aseprite` file. Trade-off: needs a loader for the JSON, and the course draws its
  art with scripts. (not run)
