# Step 18: Run the tests: other ways

Other ways to build what step 18 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the test screen starts a second headless Godot with `OS.create_process` and reads `user://test_report.txt` every frame.

Other ways:
- **Read the output through a pipe.** `OS.execute_with_pipe(path, args)` returns `stdio`, `stderr` and
  `pid` (probe), so no report file is needed. Trade-off: reading an empty pipe blocks the frame, which
  the lesson's file polling avoids. (API checked)
- ★ **A test of your own with simulated input.** The return type is Variant, as the course's runner
  requires.
  ```gdscript
  func test_interact_press() -> Variant:
  	Input.action_press(&"interact")
  	var pressed := Input.is_action_pressed(&"interact")
  	Input.action_release(&"interact")
  	return "" if pressed else "interact did not register"
  ```
  (API checked)
- **`assert()` for quick checks.** `assert(Game.state.has("carried"), "default_state lost carried")`
  stops in the debugger at that line. Trade-off: it is stripped from release builds and stops at the
  first failure, unlike the PASS/FAIL list.
- **Parse-check a script from the terminal.** `godot --headless --path <project> --check-only --script res://tests/run_tests.gd`
  catches parse errors without running anything. (not run)
