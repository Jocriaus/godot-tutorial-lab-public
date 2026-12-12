# Step 31: Run the tests: other ways

Other ways to build what step 31 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the test screen (F6) starts a second Godot, headless with `--fixed-fps 60`, running
`tests/run_tests.gd`, and lists its report.

Other ways:
- ★ **Run the runner directly.** `"$GODOT" --headless --fixed-fps 60 --path . --script
  res://tests/run_tests.gd -- --up-to=27` exits 0 when all pass. `--up-to=` (read by the runner) tests a
  project as it stands after that step, and `--report=<file>` writes the lines to a file. Trade-off: no
  colours and no scrolling list. (not run)
- ★ **Breakpoints in a command-line run.** With the editor open, add `--remote-debug
  tcp://127.0.0.1:6007` (the editor's default debug port) to the line above. The run joins the editor's
  debugger, so a breakpoint in a test or in `guard.gd` stops there. Trade-off: the editor must be open on
  the same project. (not run)
- **`assert()` while writing a test, messages in the suite.** `assert()` stops at the first failure and
  is stripped from release builds. The runner's returned messages report every test in one run. (API
  checked)
- **A test framework.** GUT or gdUnit4 add fixtures, mocks and a panel in the editor. Trade-off: both are
  addons, which this course doesn't use. (not run)
