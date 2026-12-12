# Step 30: How the art and sounds were made, and export: other ways

Other ways to build what step 30 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the course's build scripts, then a Windows Desktop preset in the Export dialog, and
Windows' per-program graphics setting to run the build on each GPU.

Other ways:
- ★ **Export from the command line.** `"$GODOT" --headless --path . --export-release "Windows Desktop"
  "build/NPC AI.exe"` makes the same build as a repeatable command. Trade-off: it needs the templates and
  the preset, and the `build` folder must exist. (not run)
- **Try the other GPU without exporting.** Pressing F5 starts the game as another copy of the editor's
  own Godot executable. Windows' per-program setting on that executable picks the GPU for test runs too.
  Trade-off: the editor moves to that GPU as well. Take the setting off afterwards. (not run)
- **Try the ANGLE path.** `--rendering-driver opengl3_angle` runs Compatibility on Direct3D 11 through
  ANGLE. Godot falls back to it on some Windows GPUs: `rendering/gl_compatibility/fallback_to_angle` is
  on by default. Trade-off: not what most players get. (not run)
- **A debug build to read errors on the other machine.** **Export With Debug** also writes a
  `.console.exe` that shows errors in a console window. Trade-off: slower, so never ship it. (not run)
- **Leave the test scene out.** Add `scenes/crowd_test.tscn` to the exclude filter beside `tests/*`.
  `AiStats` must stay, as the guards and villagers call it. (not run)
