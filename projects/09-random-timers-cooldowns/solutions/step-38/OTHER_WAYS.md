# Step 38: Run the tests: other ways

Other ways to build what step 38 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `run_tests.tscn` starts a headless Godot with `--fixed-fps 60` on
`tests/run_tests.gd` through `OS.create_process()` and shows the lines of its report file.

Other ways:
- ★ **From a terminal**, as the screen does underneath: `godot --headless --fixed-fps 60 --path
  <project> --script res://tests/run_tests.gd`, exit code 0 for a pass; `-- --up-to=33` tests the
  project as it stands after step 33 (the runner's header documents both). Trade-off: text only.
  (not run)
- **Read its output through a pipe.** `OS.execute_with_pipe(path, arguments, false)` returns the
  child's stdout as a FileAccess, so no report file is needed. Trade-off: a pipe must be read without
  blocking the screen; the file is simpler. (API checked)
- **`OS.execute()`**, blocking: the simplest, with the whole output at the end. Trade-off: the window
  freezes for the half minute. (API checked)
- **Test frameworks** such as GUT or gdUnit4 add fixtures and an editor panel, but they are addons,
  which this course doesn't use; worth naming for the learner's own projects. (not run)
