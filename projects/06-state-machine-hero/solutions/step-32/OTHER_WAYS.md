# Step 32: Run the tests: other ways

Other ways to build what step 32 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy `starter/tests/`, open `run_tests.tscn` and press F6; it starts `--headless
--script res://tests/run_tests.gd` as a child process and lists 170 results.

Other ways:
- ★ **The same command in a terminal.** `godot --headless --path <project> --script
  res://tests/run_tests.gd`; the exit code says pass or fail, ready for a script. (not run)
- **One test in a throwaway scene.** Copy a failing test into a small scene and F6 it: breakpoints
  work there, and they don't in the headless child process.
- **`assert()` in tests.** Shorter, but stops at the first failure and isn't run in a release build;
  the lesson's returned messages list every failure.
- **GUT or gdUnit4.** Test frameworks with an editor panel and reports; the course allows no addons.
