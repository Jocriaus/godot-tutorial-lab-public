# 07 Signals and Event Bus: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

These apply to many steps. Each step's notes point to them (P1 to P8) instead of repeating them.

- **P1 ★ More wiring tools than `bind()` and a lambda.** `Callable.unbind(n)` drops a signal's
  arguments so a no-argument function fits (`toggled.connect(_beep.unbind(1))`). The connect flag
  `CONNECT_APPEND_SOURCE_OBJECT` (exists in 4.7.2, value 16) adds the emitter as the handler's last
  argument, so one handler knows which coin, lever or chest spoke without a `bind()` per connection
  (probe: the handler received `Lever1`). `CONNECT_ONE_SHOT`, `CONNECT_DEFERRED` and
  `CONNECT_REFERENCE_COUNTED` combine with `|`. Trade-off: the source object is a plain `Object` to
  the engine, so type the parameter; don't mix it with `bind()` in one connection unless you have
  checked the order. (API checked; run)

  ```gdscript
  # room.gd: the room learns which coin was taken, with no bind().
  func _ready() -> void:
  	for coin: Coin in find_children("*", "Coin"):
  		coin.collected.connect(_on_coin_collected, CONNECT_APPEND_SOURCE_OBJECT)

  func _on_coin_collected(value: int, coin: Coin) -> void:
  	print("%s was worth %d" % [coin.name, value])
  ```
- **P2 ★ Editor connection or code connection.** The lesson does both. A connection made in the
  Signals dock is a `[connection]` line in the .tscn, visible in the Node dock, but nothing checks it
  when the game runs: emitting a signal wired to a misspelt or renamed method prints nothing and does
  nothing (probe, both for a dock connection and for `connect(Callable(self, "name"))`). A code
  connection that names the function itself (`body_entered.connect(_on_body_entered)`) stops the
  script compiling when the name is wrong. The Connect dialog's **Advanced** switch offers what code
  has: Deferred, One Shot, Extra Call Arguments (a bind) and Unbind Signal Arguments. (run; dialog not
  run)
- **P3 Ways to reach another node, nearest first.** A child: `$Name` or `@onready`. Anything in the
  same scene: a `%Unique` name (scene-local, survives moves inside the scene) or an `@export var x:
  Type` picked in the Inspector. The scene's root: `owner`. One of a kind anywhere: a group
  (`get_tree().get_first_node_in_group(&"hud")`) or a static registry (step 17). Many unknown
  listeners: a signal, the bus (step 18) or a group call (step 22). The lesson's rule, "call down,
  signal up", picks among these; absolute paths are the one choice that is never needed.
- **P4 ★ Five ways to wait, and what pausing does to each.** A Timer node pauses with its parent and
  goes with the scene. `await get_tree().create_timer(t).timeout` is one line, but its
  `process_always` defaults to **true**, so it keeps counting under the pause menu unless you pass
  `false` (probe: a 0.1 s timer ended while the tree was paused). A Tween (`tween_interval`,
  `tween_callback`) belongs to the node that made it, pauses with it and dies with it. 4.7's
  `tween_await(signal).set_timeout(s)` waits for a signal inside a tween, with a time limit; it only
  hears the signal once the tween has reached that step, and a signal sent earlier is missed, so the
  step waits out its timeout (probe; the lesson's order in step 11, free then await `tree_exited`,
  is right: the next step ran the frame after the free). A coroutine (`await`) reads as a story, but
  if its node is freed first the rest never runs, silently. (API checked; run)
- **P5 Getting out of a physics callback.** Inside `body_entered` (probes): `monitoring = false`
  prints "Function blocked during in/out signal. Use set_deferred(...)" and stays on; switching a
  shape on prints "Can't change this state while flushing queries" and the shape stays off; adding a
  new area prints the same error but the area works anyway. The ways out: `set_deferred()`,
  `call_deferred()`, `CONNECT_DEFERRED` on the connection, or `await get_tree().process_frame` at the
  top of the handler (run: no error, and an area added after it found its body). Trade-off: each
  delays to the end of the frame; pick one per project so readers know where to look.
- **P6 ★ Seeing the wiring while the game runs.** `node.get_signal_connection_list(&"toggled")` or
  `toggled.get_connections()` lists who listens; `node.get_incoming_connections()` lists who a node
  listens to (probe printed `Node(events.gd)::[signal]coins_changed -> CanvasLayer(Hud)::show_coins`).
  A breakpoint in a handler shows the emitter's function under it in the Stack panel, because `emit()`
  calls each handler at once (not with `CONNECT_DEFERRED`). The Remote tree (Scene dock > Remote)
  shows what is loaded. One scene can be run from a terminal with `godot --path <project>
  res://scenes/rooms/den.tscn`. In a `--script` test script, autoloads are not names you can use in
  the script itself ("Identifier not found: Events"); reach them with `root.get_node("/root/Events")`.
  (run; editor parts not run)
- **P7 State that outlives a scene.** The lesson keeps it in `Saves.state` behind Game's getters. Also
  possible: properties on an autoload; static variables; a Resource (.tres): every `load()` of the same
  path returns the same object, so a signal sent through one reference reaches the others (probe), and
  its values last for the whole run, Return to Title included. `JSON.from_native()` and
  `to_native()` keep StringName, int and Vector2 through a save (probe), at the cost of type-tagged
  text in the file. (API checked; run)
- **P8 What a signal carries.** Typed arguments (the lesson); the emitter, through P1's flag; or one
  payload object, which lets a hit or an ending grow without changing any handler. Neither
  `collected.emit()` nor `emit_signal(&"collected")` is checked against the declaration when the
  script compiles (probe: `collected.emit()` with a value missing compiled); the mistake shows when a
  handler is called ("Method expected 1 argument(s), but called with 0."). (API checked; run)

  ```gdscript
  # hit_info.gd: everything about one hit, sent as one value.
  class_name HitInfo
  extends RefCounted

  var damage := 1
  var knockback := Vector2.ZERO
  var source: Node2D = null
  ```

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: The entrance hall](step-04/OTHER_WAYS.md)
- [Step 5: The adventurer](step-05/OTHER_WAYS.md)
- [Step 6: Title, pause and the dungeon](step-06/OTHER_WAYS.md)
- [Step 7: Save data for this game](step-07/OTHER_WAYS.md)
- [Step 8: A coin and its first signal](step-08/OTHER_WAYS.md)
- [Step 9: A signal of your own](step-09/OTHER_WAYS.md)
- [Step 10: A floor switch opens a door](step-10/OTHER_WAYS.md)
- [Step 11: Doorways and the room loader](step-11/OTHER_WAYS.md)
- [Step 12: Three levers, one gate](step-12/OTHER_WAYS.md)
- [Step 13: Chests, pots and connect flags](step-13/OTHER_WAYS.md)
- [Step 14: Await](step-14/OTHER_WAYS.md)
- [Step 15: Slimes, a sword, and a room cleared](step-15/OTHER_WAYS.md)
- [Step 16: Health and hearts](step-16/OTHER_WAYS.md)
- [Step 17: Coins on the HUD by path (the wrong way, on purpose)](step-17/OTHER_WAYS.md)
- [Step 18: The event bus](step-18/OTHER_WAYS.md)
- [Step 19: The crossing and the vault](step-19/OTHER_WAYS.md)
- [Step 20: A lever that opens a door three rooms away](step-20/OTHER_WAYS.md)
- [Step 21: Saving the dungeon](step-21/OTHER_WAYS.md)
- [Step 22: When not to use a bus](step-22/OTHER_WAYS.md)
- [Step 23: Seeing the signals](step-23/OTHER_WAYS.md)
- [Step 24: Every room runs on its own](step-24/OTHER_WAYS.md)
- [Step 25: A focus cursor](step-25/OTHER_WAYS.md)
- [Step 26: No dead ends](step-26/OTHER_WAYS.md)
- [Step 27: An on-screen keyboard](step-27/OTHER_WAYS.md)
- [Step 28: Naming the save slots](step-28/OTHER_WAYS.md)
- [Step 29: How the art and sounds were made, and export](step-29/OTHER_WAYS.md)
- [Step 30: Run the tests](step-30/OTHER_WAYS.md)
