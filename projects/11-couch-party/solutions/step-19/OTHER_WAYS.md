# Step 19: A minigame from start to end: other ways

Other ways to build what step 19 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: every minigame is a scene inherited from `minigame.tscn` plus a `MinigameData`
resource (name, kind, rules, action, time and the scene's path). The frame's script seats a
party if none has started, makes a guest per seat that takes no input, shows the rules card
until each person presses their own Action, counts down with a tween, gives each guest its
seat's device at Go!, and ends on the Clock's timeout or `end()`: places from the scores (a tie
shares a place), coins from `PAY`, the results, and the Return Scene.

Other ways:
- ★ **A PackedScene on the data instead of a path.** `@export var scene: PackedScene` lets you
  drag the scene in and catches a typo at once. Trade-off: here the scene's root holds the data
  and the data would hold the scene, a cycle, and Godot can't load a cycle of resources. Keep a
  path (or a uid:// path) on one side of it. (run: a `holder.tres` whose PackedScene's root
  held `holder.tres` loaded with "Parse Error: [ext_resource] referenced non-existent resource
  at: res://d/holder.tres", and the scene's root came out with its data null)
- ★ **`@export_file_path` for the path.** Godot 4.4 added it beside `@export_file`: it keeps the
  `res://` path as typed, where `@export_file` keeps the file's `uid://` path when it has one
  (so says Godot's own reference for `@export_file`).
  Trade-off: a raw path breaks when the file is moved; a uid:// path follows it.
  `change_scene_to_file()` and `load()` take either. (API checked: the line below parses in
  4.7.2 and saved the path as written)

  ```gdscript
  @export_file_path("*.tscn") var scene := ""
  ```
- ★ **The countdown with `await` instead of a tween.** The same four frames in a loop, each
  waiting on a timer that pauses with the game (`process_always` false). Trade-off: shorter
  and reads top to bottom, but nothing can stop it halfway, while a tween can be killed; and
  an `await` in a node that is freed meanwhile simply never resumes. (API checked)

  ```gdscript
  func _count_down() -> void:
  	for frame in 4:
  		_show_count(frame)
  		await get_tree().create_timer(COUNT_TIME, false).timeout
  	_countdown.hide()
  ```
- **The countdown in an AnimationPlayer.** An animation on `Countdown` keys the AtlasTexture's
  `region`, the two sounds (Audio Playback tracks) and a Call Method track for `_go()`.
  Trade-off: you can see and nudge the timing in the editor, and add a scale pop to each
  number, but the flow is split between the script and the animation. (not run)
- ★ **Dense places: 1, 1, 2, 3.** A tie shares a place and the next place is not skipped, so
  four seats always get some medal and a fourth place only when it's earned. Trade-off: with
  `PAY` as it is, a dense second after a tie pays 5 coins instead of 3: choose with the coins
  in mind. (run: scores 3, 5, 5, 0 gave 2, 1, 1, 3; four zeros gave 1, 1, 1, 1)

  ```gdscript
  static func dense_places(seat_scores: Array[int]) -> Array[int]:
  	var distinct: Array[int] = []
  	for score in seat_scores:
  		if not distinct.has(score):
  			distinct.append(score)
  	distinct.sort()
  	distinct.reverse()
  	var out: Array[int] = []
  	for score in seat_scores:
  		out.append(distinct.find(score) + 1)
  	return out
  ```
- **Break ties instead of sharing them.** A sudden-death second of play, or a coin flip from
  the party's seed (step 7's `Party.party_seed()`), so every place is different. Trade-off: one
  winner every time, but a tie that ends in a flip feels unfair; sharing is kinder at a party.
  (not run)
- **The pay table on the data.** `@export var pay: Array[int] = [10, 5, 3, 0]` on
  `MinigameData`, so a hard minigame can pay more. Trade-off: one more number per minigame to
  balance; the board steps later count on the same pay for every minigame. (API checked)
- **A minigame as a child, not a base.** The frame stays its own scene, and each minigame is a
  separate scene instanced under it, talking to the frame only by signals (`scored(n)`,
  `finished`). Trade-off: no inherited scene, so no greyed nodes to work round and the
  minigame can be tried with no frame at all; but every minigame repeats the wiring, and the
  frame has to reach into the minigame to hand it the guests. (not run)
- **The clock in `_process()`.** `time_left -= delta` and `end()` at 0, instead of a Timer node.
  Trade-off: one node fewer and easy to slow down or add time to, but pausing and the label's
  rounding become your code's job; a Timer node pauses with the tree for free. (API checked)
- **The rules card as a Window or AcceptDialog.** A dialog is focusable and closes on its own
  OK. Trade-off: it answers one person's ui_accept, not each seat's own Action, and a Window is
  harder to theme like the course's cards. (not run)
- **Ready by holding, or by anyone.** Each person holds Action for half a second (a ring fills),
  or one press from anyone starts. Trade-off: holding stops a mashed button from skipping the
  rules for a friend; one press from anyone is faster but leaves someone unready. (not run)
- **`change_scene_to_node()` for the way back.** Build the next scene, set what it needs, then
  hand it over, instead of `change_scene_to_file()`. Trade-off: the next scene can be
  configured before it's ready, but the minigame must know how to build the park; a path keeps
  them apart. Don't `preload()` the park in a minigame and a minigame in the park: that's a
  cycle again. (run in this step's probes: `change_scene_to_node()` exists in 4.7.2 and kept a
  property set before the change)
