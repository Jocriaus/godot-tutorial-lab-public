# 01 Input Lab: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

These apply to many steps. Each step's notes refer to them instead of repeating them.

- ★ **Scene-unique nodes (`%Name`).** Right-click a node, choose **Access as Unique Name**, then write
  `@onready var _time: Label = %Time`. The reference survives moving the node into another container,
  which is the cause of the "Node not found" errors in steps 11, 14 and 15. Trade-off: the name must be
  unique within its scene, and `%` doesn't reach into instanced scenes. (API checked: `Node.unique_name_in_owner`)
- **Exported node references.** `@export var hud: Hud`, set in the Inspector, needs no path string.
  Trade-off: a slot nobody fills is null at run time, so add an `assert(hud != null)`.
- **Connect signals in the editor.** **Node dock > Signals > Connect** does the same job as `.connect()`
  in `_ready` (Button `pressed` in steps 5 to 8). Beginners can see every connection. Trade-off: a
  reader of the code can't see it.
- **Event bus.** An `Events` autoload holding only signals (`signal parcel_picked_up(parcel: Parcel)`)
  can replace the group scans (step 10) and `save_requested` (step 8). The root CLAUDE.md names it as
  the alternative to node paths. Trade-off: anything can emit, so it is harder to trace.
- **Tween vs AnimationPlayer.** The fades (steps 5 and 11), the toast (step 13) and the slide (step 5)
  could each be an AnimationPlayer animation. You get an editable timeline with a preview in the
  editor and no code. Trade-off: it is one fixed animation per player, and harder to vary per button
  or per message.
- ★ **Checking tools while the game runs.**
  - **Scene dock > Remote** shows the live tree, autoloads included. Its Inspector shows and edits
    live values such as `Game.state` and `Courier.velocity`.
  - **Breakpoints:** F9 in the script editor, or the `breakpoint` keyword. Then read **Stack Variables**.
  - `print_debug()` adds the file and line; `push_warning()` and `push_error()` go to the Debugger's
    Errors tab with a stack; `assert(cond, "msg")` stops in debug runs only.
  - **Debugger > Monitors**, plus a monitor of your own:

  ```gdscript
  Performance.add_custom_monitor(&"game/carried", func() -> int: return (Game.state["carried"] as Array).size())
  ```
  (API checked)
- **Other ways to run.**
  - **F6** runs the open scene, which suits a throwaway test scene (for example, only the courier
    and two walls).
  - From a terminal: `godot --path <project>`, or add `--scene res://scenes/world.tscn`, plus
    `--debug-collisions` and `--quit-after 300`. `--headless --script res://x.gd` runs a script, and
    `--check-only --script` only parse-checks it. All these flags are in 4.7.2's `--help`.

  (not run)
- **Simulated input.** `Input.action_press(&"interact")` and `action_release`, or
  `Input.parse_input_event()` with an InputEventAction, test game logic without a pad. Trade-off: the
  real device, deadzone and focus paths are skipped. (API checked)

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: Move the courier](step-04/OTHER_WAYS.md)
- [Step 5: Title screen](step-05/OTHER_WAYS.md)
- [Step 6: Pause menu](step-06/OTHER_WAYS.md)
- [Step 7: Options](step-07/OTHER_WAYS.md)
- [Step 8: Save slots](step-08/OTHER_WAYS.md)
- [Step 9: The town](step-09/OTHER_WAYS.md)
- [Step 10: Parcels and mailboxes](step-10/OTHER_WAYS.md)
- [Step 11: The day clock, win and lose](step-11/OTHER_WAYS.md)
- [Step 12: Prompts that follow the last-used device](step-12/OTHER_WAYS.md)
- [Step 13: Controller hot-plug](step-13/OTHER_WAYS.md)
- [Step 14: Rebind keyboard and controller](step-14/OTHER_WAYS.md)
- [Step 15: Clash warnings and reset to defaults](step-15/OTHER_WAYS.md)
- [Step 16: How the art and audio were made](step-16/OTHER_WAYS.md)
- [Step 17: Export for Windows](step-17/OTHER_WAYS.md)
- [Step 18: Run the tests](step-18/OTHER_WAYS.md)
