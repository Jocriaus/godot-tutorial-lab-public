# Step 37: The last turn and the winner: other ways

This page lists other ways to build what step 37 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The length:** the host's **Action** on the join screen shows three toggle buttons, 10, 15 and 20 turns. The host's own Left and Right, read through a PlayerInput on the host's device, light one, and Action starts. The join screen saves the choice in `"turns"`.
- **The end:** once `turn()` passes `turns()`, the park names the winner on its banner, then opens the shell's EndScreen with the final standings as its extra control. The heading is the win screen's if a person shares first place, or the lose screen's if only CPUs do.

## Choosing the length

- ★ **A ButtonGroup.** Give the three buttons one ButtonGroup (Inspector: **Button Group**, New ButtonGroup, then the same one on the others). Godot then keeps one pressed at a time, and the group's `pressed` signal names the button. `_pick_length()` only sets the chosen one's `button_pressed`. (API checked)

  ```gdscript
  var group := (_lengths.get_child(0) as Button).button_group
  group.pressed.connect(func(button: BaseButton) -> void: _length = button.get_index())
  (_lengths.get_child(_length) as Button).button_pressed = true
  ```

- **In the pause menu.** As the CPU level is, a pause-menu button "Turns: 10" that steps through the lengths during the party, never below the turn being played. Every device reaches the pause menu, and nothing is asked before the party starts. (API checked)

  ```gdscript
  _turns_button = _pause_menu.add_button("")
  _turns_button.pressed.connect(func() -> void:
  	var longer := Party.LENGTHS.filter(func(count: int) -> bool: return count > Party.turns())
  	Party.set_turns(longer[0] if not longer.is_empty() else maxi(Party.LENGTHS[0], Party.turn()))
  	_turns_button.text = "Turns: %d" % Party.turns())
  ```

- **Any length.** A SpinBox from 5 to 30 in steps of 5, or a slider, for the mouse; the host's Left and Right step its `value`. (not run)
- **A default in Options.** The usual length kept in `settings.cfg` with the volumes, and the join screen starts on it. (not run)

## Ending the party

- ★ **A scene of its own.** A podium scene opened with `change_scene_to_file()`: each guest on its place's block, the winner's trophies counting up with a `tween_method()`, and the music's fanfare. The EndScreen is quicker to build, and the shell already has it. (not run)
- **The places in one pass.** `standings()` is sorted already, so walk it once: a seat level with the one before takes its place, any other takes its position. On four standings, ties included, it gave the same places as `place()`. (run)

  ```gdscript
  var places: Array[int] = [0, 0, 0, 0]
  var order := Party.standings()
  for i in order.size():
  	var n := order[i]
  	var level := i > 0 and Party.trophies(n) == Party.trophies(order[i - 1]) and Party.coins(n) == Party.coins(order[i - 1])
  	places[n] = places[order[i - 1]] if level else i + 1
  ```

- **No shared first place.** A tie broken by the party's seed, or by a last minigame for those level. The lesson shares the win, as the outline decided. (API checked)

  ```gdscript
  var winners := Party.winners()
  var winner := winners[Party.rng_for("tie").randi_range(0, winners.size() - 1)]
  ```

- **A table for the standings.** A GridContainer with four columns, place, seat, trophies and coins, lines the numbers up; the lesson's single Labels keep the panel narrow at large text. (API checked)

  ```gdscript
  var table := GridContainer.new()
  table.columns = 4
  for n in Party.standings():
  	for text in [PLACES[Party.place(n) - 1], "P%d" % (n + 1), str(Party.trophies(n)), str(Party.coins(n))]:
  		var cell := Label.new()
  		cell.text = text
  		table.add_child(cell)
  ```

- **Bonus trophies.** Classic console party games hand out a few extra trophies before the standings, such as one for the most coins collected over the party. Keep the counts in the save as `"played"` is kept, and award them in `_end_party()` before `winners()`. (not run)

## People and CPUs

- **The win for people only.** `filter()` keeps the people among the winners; an empty list is the lose screen. It reads the same as `any()`. (API checked)

  ```gdscript
  var people := Party.winners().filter(func(n: int) -> bool: return not Party.is_cpu(n))
  var won := not people.is_empty()
  ```
