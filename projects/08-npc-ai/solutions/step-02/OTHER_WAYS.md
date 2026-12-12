# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the folders are copied in Explorer. Loop Mode is set in the Import dock, the bus
layout in Project Settings, and five autoloads in the Autoload tab.

Other ways:
- ★ **Autoloads as text.** Paste the `[autoload]` block from `solutions/step-02/project.godot`, for
  example `Settings="*res://shell/settings.gd"`. The `*` means enabled, and the order of the lines is
  the load order. Trade-off: the same caveats as editing `project.godot` in step 1. (not run)
- **Bus layout by its default name.** `audio/buses/default_bus_layout` defaults to
  `res://default_bus_layout.tres` (measured), so a copy of the shell's layout at the project root needs
  no setting. **Load** in the Audio bottom panel does the same. Trade-off: the shell's copy and yours
  can drift apart. (run)
- **Import from the command line.** `godot --headless --path . --import` imports every new file and
  quits. Useful after copying a rebuilt `starter/assets` into a big project. (not run)
- **Loop by restarting.** For a player you own, `_music.finished.connect(_music.play)` needs no import
  setting. Trade-off: there is a short gap at the loop point, and the title's player is the shell's,
  not yours. (API checked)
- **Check the autoloads at run time.** With the title running, the Remote tree lists
  `/root/Settings`, `Prompts`, `Toast`, `Saves` and `FocusCursor` above the scene, in load order. A
  misnamed one shows up here before any script error. (not run)
