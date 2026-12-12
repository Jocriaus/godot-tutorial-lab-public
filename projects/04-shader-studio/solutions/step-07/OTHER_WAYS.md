# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Game` stores plain values in `Saves.state`, and `collected()` turns JSON's floats back into ints one by one.

Other ways:
- ★ **`Array[int].assign()`** converts the loaded floats in one call: `assign([3.0, 5.0])` gave `[3, 5]` with int type in 4.7.2. (API checked)
  ```gdscript
  func collected() -> Array[int]:
  	var numbers: Array[int] = []
  	numbers.assign(Saves.state.get("collected", []) as Array)
  	return numbers
  ```
- **`JSON.from_native()` and `JSON.to_native()`** keep every Godot type, ints included. The trade-off: the file becomes type-tagged (`{"args":["s:collected",["i:3","i:5"]],"type":"Dictionary"}`), which defeats the step's "edit it in Notepad" checkpoint. (API checked, run)
- **A bitmask** (`collected |= 1 << number`) stores the twelve spirits in one number (still `int()` it after loading). The trade-off: it is unreadable in Notepad. (not run)
