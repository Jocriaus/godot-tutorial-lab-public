# Step 30: Run the tests: other ways

Other ways to build what step 30 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy starter/tests, open run_tests.tscn and press F6; it starts a second, headless Godot
with `--fixed-fps 60` and shows 208 passed.

Other ways:
- ★ **From a terminal**: `godot --headless --fixed-fps 60 --path <project> --script
  res://tests/run_tests.gd`, the same run the screen starts; it prints each result and exits with 1
  on a failure, for scripts and CI. (not run)
- ★ **A signal spy**: connect a lambda that records what a signal sends, act, then compare. Tests a
  signal without its listeners. (run: returned true)

  ```gdscript
  # A test function: pull a lever twice and record what it sends.
  func test_lever_says_on_then_off() -> Variant:
  	var lever := (load("res://scenes/lever.tscn") as PackedScene).instantiate() as Lever
  	root.add_child(lever)
  	var heard: Array[bool] = []
  	lever.toggled.connect(func(on: bool) -> void: heard.append(on))
  	lever.call(&"_on_reach_used")
  	lever.call(&"_on_reach_used")
  	lever.queue_free()
  	return heard == [true, false]
  ```
- **`assert()` in the game code** (`assert(_coins_left >= 0)`): checks every play-through in debug,
  stripped from release builds. Trade-off: stops the game where a test would report.
- **GUT or GdUnit4**: test frameworks with runners in the editor. Trade-off: they are addons, which
  the course doesn't use.
