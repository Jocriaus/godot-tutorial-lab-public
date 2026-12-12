# Step 22: Thorn traps from a table: other ways

Other ways to build what step 22 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: TrapPhase Resources (name, time, hurts, animation, sound) in a `phases` array, run in
order from a `start_offset`.

Other ways:
- ★ **A shared pattern Resource.** The whole list of phases as one `.tres` that every trap of a kind
  uses: change the rhythm once. Trade-off: editing it from one trap changes them all (**Make
  Unique** to split one off). (API checked)

  ```gdscript
  # trap_pattern.gd: a whole kind of trap as one file.
  class_name TrapPattern
  extends Resource

  @export var phases: Array[TrapPhase] = []
  ```
- ★ **A looping AnimationPlayer per trap kind.** Frames, the hitbox's `monitoring` and the sound in
  one looping animation; each trap calls `play()` then `seek(start_offset, true)`. Trade-off: a new
  rhythm means a new animation, not a new row in the Inspector. (API checked)
- **The row worked out from the clock.** No per-trap state at all: the row for any moment comes from
  the elapsed time, so every trap stays in step forever, after a pause or a reload too. (run: with
  offsets 0, 0.4 and 0.8, at 0.8 s the rows are 0, 1 and 2, so the 0.8 trap is out first)

  ```gdscript
  # thorn_trap.gd: the row for any moment, from the clock alone.
  func phase_at(seconds: float) -> int:
  	var total := 0.0
  	for phase in phases:
  		total += phase.time
  	var t := fposmod(seconds + start_offset, total)
  	for i in phases.size():
  		t -= phases[i].time
  		if t < 0.0:
  			return i
  	return phases.size() - 1
  ```
- **A `const` Array of Dictionaries.** Quickest to write; trade-off: no Inspector, and a misspelled
  key fails only at run time.
- **JSON or CSV.** A designer's spreadsheet, loaded at start. Trade-off: a loader and checks to
  write (see [P7](../OTHER_WAYS.md)).
