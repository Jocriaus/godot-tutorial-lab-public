# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy `assets` and `shell`, set Loop Mode in the Import dock, and register four autoloads.

Other ways:
- ★ **Look inside the ready-made SpriteFrames now.** Double-click
  `assets/art/char_runner_1out_wear_v01.tres`: the SpriteFrames panel opens, so pick an animation and
  press play. Or drop the file on an AnimatedSprite2D in a throwaway scene and tick Autoplay. This
  shows what step 8 builds by hand. (not run)
- **Check the autoloads in the Remote tree.** While the title runs, `/root` shows `Settings`,
  `Prompts`, `Toast` and `Saves`, so a misnamed autoload shows up before any script error. (not run)
- **Loop in code.** `_music.finished.connect(_music.play)` restarts the song when it ends. Use it only
  as a stop-gap: there is a gap at the seam, and the Import dock's Loop Mode is seamless. (API checked)
