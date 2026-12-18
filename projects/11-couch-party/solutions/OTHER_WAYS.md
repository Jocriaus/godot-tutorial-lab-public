# 11 Couch Party: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps, and points to the step pages that try them.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch. A pattern below that sums up other pages carries the marks those pages give.

## Patterns across the lesson

### Part 1: a game that starts, pauses and saves (steps 1 to 7)

- **P1 ★ The editor, text or code.** Most of what the editor sets up can also be written: the
  `[display]` and `[rendering]` lines of `project.godot` (step 1). Text suits a second project set up
  the same way, and code suits things made from data. Trade-off: a mistyped key in `project.godot` is
  ignored without a warning, and an open editor writes over the file. The `[autoload]` list can be
  pasted the same way (step 2). (steps 1 and 2: not run)
- **P2 Running without the editor.** `godot --path <project>` runs the game from a terminal and prints
  to it; `--headless` runs it with no window, which is how this lesson's tests run. (step 1: not run)
