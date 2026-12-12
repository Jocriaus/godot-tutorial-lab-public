# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy `assets/` and `shell/` in Explorer, set Loop Mode in the Import dock, add the four autoloads one by one.

Other ways:
- **Paste the `[autoload]` block.** With the editor closed, paste the four lines into `project.godot` from game 01's project. It is faster for a returning learner. The trade-off: a typo fails silently until the next start. (not run)
- **Loop in code.** Set `(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD` and `loop_end` to the sample count. Or, simplest, `music.finished.connect(music.play)`. It is better when a song's import settings may be reset. The trade-off: `finished` leaves a tiny gap; the Import dock is gapless. (API checked)
- **Run the title from a terminal.** `"$GODOT" --path <your project> res://shell/title.tscn` shows parse and autoload errors in the terminal instead of the Output panel. (not run)
