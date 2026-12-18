# Step 9: Two players on one keyboard: other ways

Other ways to build what step 9 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: key set B has actions of its own, named `b_` and the action, and a `PlayerInput` on
`KEY_SET_B` plays them in place of the plain ones; both sets are rows in Options > Controls.

Other ways:
- ★ **Left and right modifiers as two keys.** An input's **Physical Location** splits a key the
  keyboard has twice: Left Shift for set A and Right Shift for set B are two different bindings,
  and pressing one never triggers the other. (run)

  ```gdscript
  var right_shift := InputEventKey.new()
  right_shift.physical_keycode = KEY_SHIFT
  right_shift.location = KEY_LOCATION_RIGHT
  InputMap.action_add_event(&"b_action", right_shift)
  ```
- ★ **Keyboard ghosting.** Many keyboards can't report every combination of keys held at once:
  with two players each holding a diagonal and pressing their action, a third or fourth key may
  never arrive. Before you choose set B's keys, hold W, D and F with the Up, Right and Right Ctrl
  keys on your own keyboard and watch both guests. Trade-off: no code fixes it; only keys the
  keyboard can report together do. (not run)
- **Columns instead of rows in Controls.** One row per action with three buttons, Set A, Set B
  and Controller, reads more like a console's options than twelve rows. Trade-off: the shell's
  Controls screen would need a set of columns per game. (not run)
- **A table of keys instead of actions.** A Dictionary from each key to a player and a move
  needs no `b_` actions. Trade-off: the keys can't be bound again in Options > Controls, which
  only knows the Input Map's actions. (not run)
- **Two keyboards.** A second USB keyboard is no help: every keyboard's events carry the same
  device, 16. Two players on two keyboards still need two key sets. (not run)
- **A laptop without Right Ctrl.** Some laptops have no key there. Any key free in both sets
  works: Enter, Right Shift, or a key on the number pad. Options > Controls lets the player move
  it. (not run)
