# Step 25: Run the tests: other ways

Other ways to build what step 25 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `run_tests.tscn` with F6 starts a headless Godot on `tests/run_tests.gd` and shows its
report.

Other ways:
- ★ **Run them from a terminal**, as the screen does underneath:
  `godot --headless --path <project> --script res://tests/run_tests.gd`, exit code 0 for a pass; add
  `-- --up-to=13` to test the project as it stands after step 13 (the runner's own header documents
  both). Good for a pre-commit check. Trade-off: text only. (not run)
- **`assert()` in game code vs returned messages:** an assert stops a debug run at the failing line with
  the debugger open, which suits one bug; the tests' messages let the whole suite finish and report
  every failure. (API checked)
- **Test frameworks** such as GUT or gdUnit4 add fixtures and editor panels, but they are addons, which
  this course doesn't use; worth naming for the learner's own projects. (not run)
