# 06 State Machine Hero: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

These apply to many steps. Each step's notes point to them (P1 to P8) instead of repeating them.

- ★ **P1 The shapes a state machine can take, and when each pays.** The lesson walks them in order:
  flags (step 9), an enum with `match` (10, and the falling log in 21), one node per state (13 on),
  rows of data (22), a stack (24), and an AnimationTree that follows the code (18). Two more forms:
  states as plain RefCounted objects held by the body (step 13 has a snippet), with no nodes and no
  `await`, but nothing to see in the Remote tree or set in the Inspector; and a coroutine that
  `await`s each stage (step 21), which reads top to bottom but can't be interrupted or saved
  half-way. An AnimationTree's AnimationNodeStateMachine can also be the whole machine, with
  `advance_expression` on its transitions; that suits props whose behaviour is their animation, not
  gameplay rules a test must reach. Rule of thumb: an enum until about six states or until two
  bodies share states; nodes when states are wired in the editor; objects when there are hundreds of
  instances. Addons such as LimboAI and Godot State Charts do the same jobs; the course allows no
  addons.
- **P2 Polling or signals for transitions.** The lesson's states poll: each physics frame a state
  checks `Input` and the body and calls `transition_to()`. One-off events come in as signals instead
  (`Hurtbox.hit` → Hurt, `Timer.timeout`, `area_entered`). Polling keeps every decision in one place
  and one order; a signal saves the per-frame check, but when it arrives is set by its emitter (the
  physics flush, the animation player's step), not by the state's own update. Mix them as the lesson
  does: signals for events, polling for "while held" and "while on the floor".
- **P3 Naming states.** The lesson names states with StringName literals that must match the node
  names (`&"Fall"`); a typo is found only when that transition runs. A constants class lets the
  editor autocomplete and turns a typo into a parse error. Trade-off: one more file to keep in step
  with the node names. Step 15 adds picking states as nodes and checking every name at start.
  (API checked)

  ```gdscript
  # hero_states.gd: the hero's state names in one place.
  class_name HeroStates

  const IDLE := &"Idle"
  const RUN := &"Run"
  const JUMP := &"Jump"
  const FALL := &"Fall"
  const ATTACK := &"Attack"

  # In a state: machine.transition_to(HeroStates.JUMP)
  ```
- **P4 Timing inside a state.** The lesson uses four: float countdowns (`_invincible`, coyote time),
  the machine's `time_in_state` against each state's `time_limit`, a Timer node (the dash cooldown),
  and `create_timer(DROP_TIME, false, true)` (step 26). The others: a `Time.get_ticks_msec()`
  timestamp needs no per-frame code but ignores the pause and the time scale (step 14 has a snippet);
  a Tween's `tween_interval` pauses with its node and dies with it. Watch `create_timer`: its
  `process_always` argument defaults to **true**, so a bare `create_timer(t)` keeps counting under
  the pause menu; the lesson passes `false`, which is right. (API checked)
- **P5 Input as events instead of polling.** The lesson polls `Input.is_action_just_pressed()` in
  each state's `handle_input()`. The machine can instead hand each `_unhandled_input` event to the
  state. Better when a menu or a speech bubble must take a press first (the GUI sees events before
  `_unhandled_input`), and needed once two players share a keyboard and pads, since only events carry
  4.7's device IDs. Polling is what lets step 27's bot drive the hero with `Input.action_press()`,
  and it fits the fixed physics tick. (API checked; `handle_event()` is a new virtual you add to
  `State`)

  ```gdscript
  # state_machine.gd: hand each input event to the current state.
  func _unhandled_input(event: InputEvent) -> void:
  	if state != null:
  		state.handle_event(event)
  ```
- **P6 How a state reaches its body.** The lesson's `@onready var hero := owner as Hero` works only
  while the hero is the root of the scene the states are saved in, and it makes the machine wait on
  `await owner.ready`. Alternatives: `@export var hero: Hero` filled on each state (explicit, works
  when the hero is nested in another scene, but one field per state to fill); or the body hands
  itself over in a `start()` call (step 13 has a snippet). Avoid `get_parent().get_parent()`: it
  breaks when a parent state is added in step 16. (API checked)
- **P7 Data as a Resource, a Dictionary or a file.** The lesson uses typed Resources for trap rows
  (step 22), Dictionaries in the save (7) and ConfigFile for settings (30). A `const` Array of
  Dictionaries is quicker to type but has no Inspector and no type checks; JSON or CSV suits a
  designer's spreadsheet but needs a loader and validation; a Resource gives exports, ranges and
  sharing between scenes. Never load a `.tres` from `user://`: a Resource file can carry a script
  that runs when it loads, which is why the saves are JSON.
- ★ **P8 Running and checking a step.** F5 runs the main scene, F6 the open one; a throwaway
  `test_hero.tscn` with a floor and the hero checks a state without the menus. While the game runs,
  Scene dock > **Remote** shows the tree, and selecting `Hero/Machine` shows `state` and
  `time_in_state` changing in the Inspector. A breakpoint (F9) in the machine's `_change()` stops on
  every transition with the call stack; `print_debug()` adds the file and line to a print.
  **Debug > Visible Collision Shapes** (or `--debug-collisions`) draws hitboxes and rays. From a
  terminal, `--fixed-fps 60` makes runs repeatable and `--time-scale 0.25` slows the game enough to
  see coyote time and swing frames. `push_warning()` and `push_error()` report and carry on;
  `assert()` stops a debug run and isn't run at all in a release build. (not run)

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: The first forest](step-04/OTHER_WAYS.md)
- [Step 5: The hero runs and jumps](step-05/OTHER_WAYS.md)
- [Step 6: Title, pause, camera and parallax](step-06/OTHER_WAYS.md)
- [Step 7: Save data for this game](step-07/OTHER_WAYS.md)
- [Step 8: The hero's paper doll](step-08/OTHER_WAYS.md)
- [Step 9: Attacking with flags (the wrong way, on purpose)](step-09/OTHER_WAYS.md)
- [Step 10: An enum state machine](step-10/OTHER_WAYS.md)
- [Step 11: Getting hurt](step-11/OTHER_WAYS.md)
- [Step 12: Dash and stun in the enum](step-12/OTHER_WAYS.md)
- [Step 13: Refactor: one node per state](step-13/OTHER_WAYS.md)
- [Step 14: Dash and stun as nodes](step-14/OTHER_WAYS.md)
- [Step 15: Rules for adding states safely](step-15/OTHER_WAYS.md)
- [Step 16: Parent states: Grounded and Airborne](step-16/OTHER_WAYS.md)
- [Step 17: Two machines at once: invincibility](step-17/OTHER_WAYS.md)
- [Step 18: The AnimationTree follows the states](step-18/OTHER_WAYS.md)
- [Step 19: Hit frames, sounds and a dash trail](step-19/OTHER_WAYS.md)
- [Step 20: Guard: a new state by the checklist](step-20/OTHER_WAYS.md)
- [Step 21: A falling log: the smallest machine](step-21/OTHER_WAYS.md)
- [Step 22: Thorn traps from a table](step-22/OTHER_WAYS.md)
- [Step 23: The thornback: the hero's machine, a new body](step-23/OTHER_WAYS.md)
- [Step 24: The hermit: a state stack](step-24/OTHER_WAYS.md)
- [Step 25: The gate and the level's flow](step-25/OTHER_WAYS.md)
- [Step 26: The forest](step-26/OTHER_WAYS.md)
- [Step 27: No state can get stuck](step-27/OTHER_WAYS.md)
- [Step 28: Which controller is this?](step-28/OTHER_WAYS.md)
- [Step 29: Glyphs for each brand](step-29/OTHER_WAYS.md)
- [Step 30: Remaps that survive a restart](step-30/OTHER_WAYS.md)
- [Step 31: How the art and sounds were made, and export](step-31/OTHER_WAYS.md)
- [Step 32: Run the tests](step-32/OTHER_WAYS.md)
