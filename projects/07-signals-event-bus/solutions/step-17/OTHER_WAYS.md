# Step 17: Coins on the HUD by path (the wrong way, on purpose): other ways

Other ways to build what step 17 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the coin finds the HUD with `get_node("/root/Dungeon/HUD")`, then three ways it breaks.

Other ways:
- ★ **A group lookup**: `get_first_node_in_group(&"hud")` survives renames and moves, and returns null,
  not an error, when the coin runs alone. Trade-off: still a hidden dependency. (API checked)
- ★ **A static registry**: the HUD puts itself in `Hud.current` while in the tree. Typed, no string at
  all. Trade-off: one HUD at a time. (run: null before, the HUD while in the tree, null after free)

  ```gdscript
  # hud.gd: the HUD on show, or null.
  static var current: Hud = null

  func _enter_tree() -> void:
  	current = self

  func _exit_tree() -> void:
  	if current == self:
  		current = null
  ```
- **`get_tree().current_scene.get_node_or_null("HUD")`**: survives the root's rename, not a move.
- **Pass it up a level at a time**: coin to room to dungeon to HUD, as the doorways do. No lookups.
  Trade-off: every level relays; the bus in step 18 removes them.
- **See the real path**: Remote tree while running, or right-click > Copy Node Path. (not run)
