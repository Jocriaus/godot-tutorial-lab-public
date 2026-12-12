# 05 Animation Workshop: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

These apply to many steps. Each step's notes refer to them instead of repeating them.

- ★ **Four ways to wait for something to finish.** `await sig` (steps 11, 12) reads top to bottom.
  `sig.connect(callback, CONNECT_ONE_SHOT)` leaves no suspended function behind. A method key at the
  animation's end keeps the timing on the timeline. `tween_await(sig)` (step 16) puts the wait inside
  a Tween's list. They all share one catch: a signal sent before the wait starts is missed. The
  probe emitted a signal during a `tween_interval` before `tween_await`, and the tween never went on.
  So check the state (`_rider_on`) before each wait. (API checked)
  ```gdscript
  _player.animation_finished.connect(func(_name: StringName) -> void: queue_free(), CONNECT_ONE_SHOT)
  _player.play(&"collect")
  ```
- ★ **Watch the animation while it runs.**
  - **Scene dock > Remote** shows the live tree. Its Inspector shows `frame` and `frame_progress` on
    each AnimatedSprite2D, `parameters/playback` on the AnimationTree, script variables such as
    `_landing`, and `Saves.state` on the autoload.
  - Breakpoints: F9, or the `breakpoint` keyword. `print_debug()` adds the file and line.
    `assert()` stops debug runs only.
  - **Debugger > Monitors** shows the frame rate and other counters.

  (not run)
- **Slow time down to inspect it.**
  - `speed_scale` on an AnimatedSprite2D or AnimationPlayer slows one node (step 9).
  - `Tween.set_speed_scale()` slows one tween.
  - `play(name, custom_speed)` slows one play.
  - `Engine.time_scale` slows everything, physics included, and stays set after the scene changes,
    so reset it when you leave.
  - `--time-scale 0.25` on the command line slows a whole run and needs no code to undo.

  (API checked; the CLI flag is from `--help`)
- ★ **Frame-by-frame proof with Movie Maker.**
  `Godot_v4.7.2-stable_win64_console.exe --path . --fixed-fps 60 --write-movie C:/shots/frame.png res://scenes/room_1.tscn`
  writes every drawn frame as a numbered PNG. Use it to check claims such as "no layer is ever a frame
  ahead" (step 10) or "footstep on the contact frame" (step 14) one frame at a time. Trade-off: it
  runs slower than real time, and the input still comes from you. (not run; flags in `--help`)
- **A throwaway scene and F6.** For example `test_door.tscn`, holding a floor, a Runner and a Door.
  It tests one thing without the title, the save slots or the whole room. Delete it, or put it under a
  folder that has a `.gdignore`, before export. (not run)
- **Typed node references.** `door.gd` (steps 12, 13 and 18) connects through untyped
  `$Reach.body_entered`. `@onready var _reach: Area2D = $Reach` is checked when the script is parsed,
  as the course's typing rule asks. `%Reach` (Access as Unique Name) also survives moving the node. (API checked)
- **Tuning in a Resource instead of consts.** The runner's numbers can live in a `.tres` you edit in
  the Inspector, or swap for a second feel. The crate (step 18) repeats `GRAVITY` and `MAX_FALL`, so a
  shared resource (or `get_gravity()`, step 5) keeps the two bodies in step. Trade-off: you can't use
  the values in `const` expressions. (API checked)
  ```gdscript
  class_name RunnerTuning
  extends Resource

  @export var walk_speed := 60.0
  @export var run_speed := 120.0
  @export var jump_height := 52.0
  @export var time_to_apex := 0.386
  ```
- **Event bus.** An `Events` autoload holding only signals can replace the room's group scans (steps
  11 and 19). The HUD then hears coins directly. Trade-off: anything can emit, so it is harder to
  trace. (API checked)
  ```gdscript
  extends Node
  ## An autoload, Events: signals any scene can send or hear.

  signal coin_collected(number: int)
  signal checkpoint_reached(number: int)
  ```
- **Editor-made, code-made or baked by an EditorScript.** The lesson already uses all three: the
  SpriteFrames panel (step 8), the shell's code, and step 17's EditorScript. Rule of thumb: use the
  editor for one-offs you want to see. Use code for many things alike (four layers, three rooms). Use
  an EditorScript or `@tool` when you want both: code makes it, and a `.tres` you can open stays.

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: The first room](step-04/OTHER_WAYS.md)
- [Step 5: The runner, as a box](step-05/OTHER_WAYS.md)
- [Step 6: Title, pause and a camera](step-06/OTHER_WAYS.md)
- [Step 7: Save data for this game](step-07/OTHER_WAYS.md)
- [Step 8: SpriteFrames by hand](step-08/OTHER_WAYS.md)
- [Step 9: Frame timing](step-09/OTHER_WAYS.md)
- [Step 10: The paper doll in step](step-10/OTHER_WAYS.md)
- [Step 11: A coin with AnimationPlayer](step-11/OTHER_WAYS.md)
- [Step 12: Keyframes and easing](step-12/OTHER_WAYS.md)
- [Step 13: Method tracks and audio tracks](step-13/OTHER_WAYS.md)
- [Step 14: Footsteps on the right frame](step-14/OTHER_WAYS.md)
- [Step 15: Moving platforms with Tween](step-15/OTHER_WAYS.md)
- [Step 16: Sequences that wait: `tween_await`](step-16/OTHER_WAYS.md)
- [Step 17: AnimationTree, through the drawn transitions](step-17/OTHER_WAYS.md)
- [Step 18: Land and push, a crate and a switch](step-18/OTHER_WAYS.md)
- [Step 19: The workshop](step-19/OTHER_WAYS.md)
- [Step 20: A 1280 × 800 layout](step-20/OTHER_WAYS.md)
- [Step 21: Text for a small screen](step-21/OTHER_WAYS.md)
- [Step 22: Frame-rate caps for battery](step-22/OTHER_WAYS.md)
- [Step 23: How the art and sounds were made, and export](step-23/OTHER_WAYS.md)
- [Step 24: Run the tests](step-24/OTHER_WAYS.md)
