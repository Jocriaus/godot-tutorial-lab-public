# Step 21: Rooms that lock until cleared: other ways

Other ways to build what step 21 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an autoload, Events, holds two signals, `foe_woke` and `foe_fell`. Foe emits
`foe_woke` the first time its Machine leaves the state it starts in, and `foe_fell` when it
falls. The bars connect to both in `_ready()`. They drop on the first `foe_woke`. On
`foe_fell` they rise if no other foe is left in the group `foes`. A wake only makes the bars
want to drop: each physics frame they wait until every hero is 0.5 m past them, into the room,
so they never fall on a hero in the doorway. The bars play sprite frames and turn their box
shape on and off. Neither side knows the other exists.

Other ways:

**Who tells the bars**
- ★ **A Room node that counts its foes.** A script on the room (or on a `Node3D` holding the
  room's foes) connects to each foe's own `fell` and to its Machine, and emits `locked` and
  `cleared` itself. The bars connect to the room in the scene. Trade-off: news stays inside one
  room, which matters once a floor has many rooms loaded at once (step 26). On a global bus,
  every room's bars hear every foe, and you need a room id in each signal. (not run)
- **Groups instead of a bus.** Foe calls `get_tree().call_group(&"bars", &"shut_now")`, and the
  bars join the group `bars`. Trade-off: no autoload and no signals to declare, but the foe now
  names what it wants done, which is what the bus avoids. A probe called a method on every node
  of a group this way. (run)

  ```gdscript
  get_tree().call_group(&"bars", &"shut_now")
  ```
- **Connect in the dungeon's script.** The dungeon scene's script loops over its foes and
  connects each `fell` to the bars' method. Trade-off: plain signals, no autoload; but a foe
  spawned later (step 23's spawner) has to be connected too, and the dungeon script grows with
  every new listener. (not run)
- **One signal with a name.** `signal happened(what: StringName, who: Node)` on the bus,
  matched by `what`. Trade-off: one connection for everything, but typos in the name fail
  silently. The lesson's typed signals show up in the editor's Signals dock, and a misspelled
  signal is a parse error. (not run)
- **The signals on Game.** Declare `foe_woke` and `foe_fell` on the Game autoload you already
  have. Trade-off: one autoload fewer; Game is about the run's state, and the bus about news,
  so they read better apart. (not run)

**When the bars move**
- ★ **When the hero walks in.** An `Area3D` just inside the doorway shuts the bars on
  `body_entered` from a hero, if the room still has foes. Trade-off: the classic way, and the
  hero can't back out before the foes notice; the lesson waits for a foe to wake, so a hero
  who sneaks past sleeping foes stays free to leave. (not run)
- **Count instead of search.** Keep a number of foes left: add one for each foe in the room
  at the start, take one away on `foe_fell`. Trade-off: no group search, but the count must
  also follow foes added or removed some other way. (not run)
- **Look again a frame later.** On `foe_fell`, `await get_tree().process_frame`, then rise if
  `get_tree().get_node_count_in_group(&"foes") == 0`. Trade-off: no `other != foe` test, but
  it only works because the fallen foe has been freed by then. A probe showed a node queued
  for deletion is still counted in its group in the same frame, and is gone one frame later.
  (run)
- **Wake on a state's `enter()`.** Emit `foe_woke` from Chase's, Aim's and Swoop's `enter()`
  instead of watching the Machine. Trade-off: each kind of foe chooses what counts as awake,
  but three states must remember to do it; Foe's single test covers every kind. (not run)

**Moving the bars**
- ★ **An AnimationPlayer.** One animation, "drop", with a track for the Picture's animation and
  a track for the Shape's `disabled`, keyed at the same time. Trade-off: timing is set in the
  Animation panel instead of in code; the lesson's `set_deferred()` reads more simply for two
  changes. (not run)
- **A mesh that slides.** Make the bars a 3D mesh and tween its `position.y` down by 2 m.
  Trade-off: smooth motion at any speed, but no pixel-art frames; the HD-2D look keeps props
  as sprites. (not run)
- **An AnimatableBody3D.** Move a real body down into the doorway; it pushes a hero standing
  under it out of the way. Trade-off: physically honest, but it may push the hero out of the
  room, not into it. Without the lesson's wait, a probe showed the shape appearing round a hero
  at z 0.6 or 0.9 pushed them back into the niche (z 0.5), locked out with no way to win.
  (run)
- **A NavigationObstacle3D.** It would make foes' paths avoid the shut doorway. Trade-off: not
  needed here, because the doorway isn't on the navigation mesh. (not run)

**Not dropping on the hero**
- **Push the hero in.** Drop at once, and move any hero in the doorway into the room first.
  Trade-off: no waiting, but the hero jumps half a metre; the lesson's wait lets the player
  step in themselves. (not run)
- **Ask the physics server.** Test the bars' own box against the heroes' layer instead of
  measuring along +Z. Trade-off: exact for any shape of hero, but a hero standing just behind
  the bars, outside the room, passes the test and is locked out. The lesson's test asks
  "is every hero in the room?", the question that matters. (API checked)

  ```gdscript
  var query := PhysicsShapeQueryParameters3D.new()
  query.shape = _shape.shape
  query.transform = _shape.global_transform
  query.collision_mask = 2
  var in_the_way := not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()
  ```

**Connections to an autoload**
- **Disconnect in `_exit_tree()`.** Not needed: when the bars are freed, their connections to
  Events go with them. A probe connected a node to a signal, freed the node, and found no
  connections left and no error on the next emit. (run)
- **`CONNECT_ONE_SHOT` for the drop.** `Events.foe_woke.connect(_on_foe_woke, CONNECT_ONE_SHOT)`
  disconnects after the first wake, so later wakes cost nothing. Trade-off: bars that
  rose for good would need connecting again for a second wave. (API checked)
