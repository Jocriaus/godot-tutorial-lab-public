# Step 38: Saving a party: other ways

This page lists other ways to build what step 38 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The save:** the park calls the shell's `Saves.autosave()` as each turn begins: once as the party starts, and again each time a minigame sends the party back to the park. The save holds every seat, the turn and whose go it is, but no devices.
- **Continue:** a party with a seed has started. On its join screen every seat keeps its guest. A person's Action takes the first open seat a person played, and their Left and Right move them to another open seat. Start goes straight to the park; a person's seat nobody took goes to a CPU.

## When to save

- ★ **As the minigame ends.** Call `Saves.autosave()` in `Minigame.end()`, right after the pay and `Party.finish_minigame()`. The save is written before the scene changes. The party's first turn then has no save until its first minigame ends, so add one in the park as the party starts. (API checked)

  ```gdscript
  Party.finish_minigame(id)
  Saves.autosave()
  ```

- **After every go.** Since step 34 a go reaches the party all at once, with `next_mover()`, so a save right after it is a good save: Continue goes on with the next seat's go. That means four icons a turn instead of one. (API checked)

  ```gdscript
  Party.next_mover()
  Saves.autosave()
  ```

- **No icon.** `Saves.save_run()` writes at once and shows nothing. It is quicker, but players are never told when it is safe to switch off. (API checked)
- **Only from the pause menu.** No autosave: players save with the pause menu's **Save**. A party of 20 turns lasts an evening, so one forgotten save costs a lot. (not run)

## The end of a party

- **Forget the party.** The lesson saves nothing once the party is over, so the slot keeps the start of its last turn, and Continue plays that turn again. To empty the slot instead, remove its files as the party ends: the title's Continue then dims if no other slot has a save. (API checked)

  ```gdscript
  DirAccess.remove_absolute(Saves.slot_path(Saves.slot))
  DirAccess.remove_absolute(Saves.slot_path(Saves.slot) + ".bak")
  ```

- **Keep the result.** Save once more in `_end_party()`, so Continue on a finished party shows the final standings again, or a slot picker that labels the slot "Party over". (not run)

## Telling a party carried on from a new one

- **A flag of its own.** `Party.start()` could set `"started": true` in the state, instead of the lesson's test on the seed. The seed works because only `start()` sets it, and never to 0. A flag says what it means. (API checked)

  ```gdscript
  Saves.state["started"] = true
  var carried_on := bool(Saves.state.get("started", false))
  ```

- **The title says so.** The title knows whether New Game or Continue was chosen, and could set a property on an autoload before it opens the join screen. The save already knows, though, and the join screen can also be opened with F6. (not run)

## Who sits where

- ★ **Seats kept for people.** The lesson lets a person move onto a CPU's open seat, so a friend who has just arrived can take one over. To keep the CPUs in their seats, skip their seats when moving, as `_open_seat()` does when joining. (API checked)

  ```gdscript
  if Party.device(at) == PlayerInput.NOBODY and not Party.is_cpu(at):
  ```

- **Each controller's model.** `Input.get_joy_guid(device)` names a controller's make and model, and stays the same between evenings. Save it per seat, and on Continue seat a controller of that model at once. Two pads of the same model have the same GUID, though, so the join screen would still have to ask. (API checked)

  ```gdscript
  (Saves.state["seats"] as Array)[n]["guid"] = Input.get_joy_guid(device)
  ```

- **Choose by character.** Up and Down could step through the waiting characters instead of Left and Right through the seats: "Which guest were you?". It does the same thing, with a picture to go by. (not run)

## A stick held down

- **A time lock.** Ignore moves for a quarter of a second after arriving, as a menu's key repeat does, instead of waiting for the stick to come back. A stick held longer then moves on, seat by seat. (API checked)

  ```gdscript
  if Time.get_ticks_msec() - _arrived_at < 250:
  	return
  ```

- **One reader per device.** Read the moves on the join screen with one PlayerInput per device rather than one per card. It never changes device, so it always knows what is held. (not run)
