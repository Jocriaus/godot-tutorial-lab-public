# Step 24: Run the tests: other ways

Other ways to build what step 24 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a test screen starts a second headless Godot and shows its report.

Other ways:
- ★ **From a terminal.** `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd -- --up-to=17`
  tests the project as it stands after a step (`run_tests.gd` supports `--up-to`). Exit code 0 means
  pass. (not run)
- **`assert()` in a throwaway scene** for a quick check while building a step, before the full tests
  (see Patterns). (API checked)
