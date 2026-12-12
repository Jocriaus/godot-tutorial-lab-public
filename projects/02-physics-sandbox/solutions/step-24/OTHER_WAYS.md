# Step 24: Run the tests: other ways

Other ways to build what step 24 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the ready-made test screen (F6) starts a second, headless Godot running
`tests/run_tests.gd` and shows its report.

Other ways:
- ★ **Run the runner directly.** `"$GODOT" --headless --path . --script res://tests/run_tests.gd`
  exits 0 when all pass, ready for a `.bat` file or CI. Add `-- --up-to=17` for a project still at
  step 17: the runner reads `--up-to=` from the user arguments. (not run)
- **`--fixed-fps 60`.** The physics tests then run frame per tick instead of waiting for real time.
  Trade-off: the runner's own 600 ms real-time wait at the end doesn't shrink. (not run)
- **`assert` vs returned messages.** `assert()` stops in the debugger at the first failure and is
  stripped from release builds. The lesson's returned strings report every test in one run. Use
  asserts while writing a test, strings in the suite. (API checked)
- **One-off checks as an EditorScript.** For example, print every LevelInfo's par and shots with
  File > Run, no game launch needed (pattern as in step 22). (API checked)
