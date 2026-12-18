# Step 24: CPU players: other ways

Other ways to build what step 24 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the frame gives each seat a Brain node, made by the minigame's `_new_brain()`.
While nobody holds the seat, the brain works the guest's PlayerInput as hands would: it points
`steer` and calls `press(&"action")`, at physics priority -1 so the press is there when its
guest reads it. Every 0.2 s (Normal) or 0.6 s (Easy) its `think()` picks a goal and a victim;
between thoughts it walks to the goal, or turns to face the victim and shoves. The level is
kept in the run's state and set from a pause menu button.

## How a CPU moves its guest

- **Move the guest from the brain.** Give Guest a `steer_to(direction)` and call it, or set its
  `velocity`. Trade-off: the CPU then skips the guest's own rules, the stagger after a knock,
  the shove's cooldown and the water, unless the guest checks each one twice; working the
  input keeps a CPU exactly as fast as a person. (not run)
- **`Input.action_press()`.** Godot's own way to press an action from code. Trade-off: Input
  is one for every device, so it presses the action for every player at once, and a player
  with a device of its own, as each guest here has, never sees it. (run: after
  `Input.action_press(&"action")`, Input and an All Devices player had it pressed; a keyboard
  player's strength stayed 0)
- **Feed events.** `Input.parse_input_event()` with an InputEventAction, as the tests do for
  a person. Trade-off: PlayerInput ignores InputEventActions, which carry no real device, so a
  CPU's would need a device number of its own and a change to `pressed_by()`. (run: an
  InputEventAction with device -2 did not press Action for a player with device NOBODY)
- **A fake device per CPU.** Number each CPU seat 20 to 23 and have its brain send key events
  with that device. Everything downstream works unchanged, the HUD's prompts too, which would
  then need to show nothing for 20 to 23. Trade-off: more plumbing than `steer` and `press()`
  for the same result. (not run)

## Where the brains come from

- ★ **An exported script.** In place of the virtual `_new_brain()`, give Minigame
  `@export var brain_script: Script` and drag `hill_brain.gd` onto it in the Inspector:
  `brain_script.new(_hill)` passes its arguments to `_init()`, as `HillBrain.new()` does.
  Trade-off: each minigame's arguments differ, so the frame can't make the call; pass the
  minigame instead (`brain_script.new(self)`) and let each brain find what it needs. (run: a
  script made with `GDScript.new()` and `new("the hill")` had its `_init()` set from the
  argument)

  ```gdscript
  @export var brain_script: Script

  func _new_brain() -> Brain:
  	return brain_script.new(self) as Brain if brain_script != null else null
  ```
- **A brain as the guest's child.** Add the brain under its guest, beside PlayerInput.
  Trade-off: a child's `_physics_process()` runs after its parent's at the same priority, so the
  priority of -1 is still needed; and the guest scene would carry a brain in the park, where
  CPUs only stand. (run: a parent's physics step ran before its child's)
- **Brains in the scene.** Put `Brain1` to `Brain4` in each minigame's scene with their script
  and wire `guest` and `seat` as exports. Trade-off: four nodes to set by hand in every
  minigame, and a test minigame with none needs a check for missing brains. (not run)

## How a brain decides

- ★ **A state machine.** Each brain keeps a state, such as CLIMB, FIGHT and REST for the
  hill, and `think()` matches on it; the hill's `_rest` is a state machine of two states
  already. Worth it once a brain has three or more modes. (API checked)

  ```gdscript
  # In a brain that extends HillBrain; _rivals() is yours: the others on the hill.
  enum Mode { CLIMB, FIGHT, REST }
  var mode := Mode.CLIMB

  func think() -> void:
  	match mode:
  		Mode.REST:
  			_rest -= THINK_TIME[Party.cpu_level()]
  			if _rest <= 0.0:
  				mode = Mode.CLIMB
  		Mode.CLIMB, Mode.FIGHT:
  			victim = nearest(_rivals(), REACH * 2)
  			mode = Mode.FIGHT if victim != null else Mode.CLIMB
  ```
- ★ **Scores for each choice (utility).** Score every option and take the best: for a coin,
  how near it is less how near the nearest other guest is, so a CPU leaves a coin someone else
  will reach first. Trade-off: weights to tune by playing. (API checked)

  ```gdscript
  func _worth(coin: Node2D) -> float:
  	var mine := guest.position.distance_to(coin.position)
  	var theirs := INF
  	for other in others():
  		theirs = minf(theirs, other.position.distance_to(coin.position))
  	return theirs - mine
  ```
- **NavigationAgent2D.** A navigation region and an agent per guest steer round obstacles.
  The arenas here are open, and water is no obstacle to the physics, so the raft would need a
  navigation polygon per whole plank, from the TileSet's **Navigation Layers**, rebuilt as
  planks sink. Worth it for a minigame with walls. (not run)
- **Groups.** `get_tree().get_nodes_in_group("coins")` in place of passing `Coins` to the
  brain. Trade-off: a coin must join the group, and a second Coin Grab open at once, as in
  tests, would mix the two. (not run)

## How hard the CPUs are

- ★ **Mistakes on purpose.** An easy CPU that sometimes doesn't shove, drawn from its own
  generator so the seed still decides. Reads more like a person than slowness alone.
  (API checked)

  ```gdscript
  const MISS: Array[float] = [0.4, 0.0]

  func _shove() -> void:
  	if rng.randf() >= MISS[Party.cpu_level()]:
  		guest.input.press(&"action")
  ```
- **A level per seat.** Keep the level in each seat's entry, with the colour and character,
  and let the join screen's seat card choose it. Trade-off: the card's inputs are all in use,
  up and down for the character, left and right for the colour, so the level would need a
  button of its own. (not run)
- **Reaction time.** Let the brain see where the others were a moment ago: keep the last few
  positions in an Array, and think about the oldest. Slower CPUs then chase where you were.
  (not run)
- **In Options.** Put the level in the shell's Options with the volumes, in
  `settings.cfg`. Trade-off: every game shares the shell, and the level belongs to this
  party, so a saved party with Easy CPUs would come back at the player's current setting.
  (not run)

## When a brain acts

- **`process_priority`.** Only orders `_process()`: physics steps go by
  `process_physics_priority`. A brain that thought in `_process()` would press between
  physics steps, and its press could be cleared before the guest saw it. (run: a node with
  `process_priority` -1 still had its `_physics_process()` after the other; with
  `process_physics_priority` -1 it came first)
- **A Timer for thinking.** A Timer node per brain, its timeout calling `think()`, pauses with
  the tree as the count in `_physics_process()` does. For the first thought at a moment of
  its own, `start(first)` and then set `wait_time`: `start(time)` keeps the time it is given
  for every later timeout too, as found in step 21. (not run)
- **Think every step.** Drop `THINK_TIME` and think on every physics step. Trade-off: CPUs
  then react at once, 60 times a second, which feels unfair, and Easy and Normal differ only
  in speed. (not run)
