# Step 28: Naming the save slots: other ways

Other ways to build what step 28 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the keyboard emits `answered(text: Variant)` (null for cancel), the slot picker awaits
it, and Saves stores the name.

Other ways:
- ★ **One call that asks and answers**: `ask()` opens the keyboard and returns the text, so callers
  never see the signal. (run: awaiting it gave "MIRA")

  ```gdscript
  # keyboard.gd: one call that opens the keyboard and gives back the answer.
  func ask(heading: String, start_text := "") -> Variant:
  	open(heading, start_text)
  	return await answered
  ```
- **Two signals**, `answered(text: String)` and `canceled`, so the text is typed. Trade-off: one
  `await` can't wait for either; it takes two one-shot connections.
- **Names in an index file** (`user://saves/index.cfg`), so the slot list doesn't read each save.
  Trade-off: two files to keep in step.
