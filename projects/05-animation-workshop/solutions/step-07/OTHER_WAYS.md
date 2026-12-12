# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Game` autoload keeps JSON-safe values in `Saves.state`, and `int()` turns the loaded
floats back into whole numbers.

Other ways:
- ★ **Inspect the save without Notepad.** In the Remote tree, select `/root/Saves` and read `state` in
  the Inspector. Or call `print(JSON.stringify(Saves.state, "\t"))`. (API checked)
- **`JSON.from_native` / `to_native`** keep ints as ints, and also Vector2 and Color. The probe printed
  `{"args":["s:coins",{"args":["i:3","i:5"],...}],"type":"Dictionary"}`. Trade-off: the file can no
  longer be hand-edited as the checkpoint does, and the shell writes plain JSON. So the lesson's
  `int()` is right here; know `from_native` for richer data. (API checked)
- **A bitmask for the coins.** One number holds which of the 24 coins are collected, in any order,
  and JSON's numbers are exact far past 2^24. Trade-off: the number in the file is unreadable.
  (API checked)
  ```gdscript
  func _collect(number: int) -> void:
  	_coin_mask |= 1 << number

  func _has_coin(number: int) -> bool:
  	return _coin_mask & (1 << number) != 0
  ```
