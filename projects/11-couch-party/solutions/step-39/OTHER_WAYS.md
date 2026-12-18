# Step 39: Best scores: other ways

This page lists other ways to build what step 39 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Records:** when a minigame ends, the highest score a person got is offered to `Records`. If it beats the best, it becomes the record, and the results say "Record!" by each person on that score. Free Play shows each minigame's best.
- **Parties won:** a person sharing first place counts one more party won here, shown on the win screen.
- **Looks:** `Party.start()` keeps each person's character and colour by seat, and in a new party `join()` offers that look first.

## What counts as a record

- ★ **A time for a race.** In Balloon Pump the first to pop wins, so the winner's score is always 40 pumps, and once someone pops first, no one can beat the best. A race's record would be better as its time, where lower is better. Give `MinigameData` a flag, `@export var lower_is_better := false`, and turn the test round for those minigames. (API checked)

  ```gdscript
  func offer_time(minigame: StringName, seconds: int) -> bool:
  	if _best.has(minigame) and seconds >= _best[minigame]:
  		return false
  	_best[minigame] = seconds
  	return true
  ```

- **A record for each CPU level.** A best set against easy CPUs is easier than one against hard CPUs. Keep a record for each level by adding the level to the key. (API checked)

  ```gdscript
  func record_key(level: int) -> StringName:
  	return StringName("%s:%d" % [data.id, level])
  ```

- **A top three.** Keep each minigame's three best scores, each with the character that set it, as arcade games do. `offer_to_table()` adds the score, sorts the table best first and keeps three; it returns the score's place, or -1 if it didn't make the table. (API checked)

  ```gdscript
  func offer_to_table(minigame: StringName, score: int, character: String) -> int:
  	var table: Array = _tables.get(minigame, [])
  	table.append([score, character])
  	table.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
  	_tables[minigame] = table.slice(0, 3)
  	return _tables[minigame].find([score, character])
  ```

- **The CPUs count too.** Offer every seat's score, so the record is the couch's best against anyone. A hard CPU's score would then be hard to beat, and Record! would show by a robot. (not run)

## Where the records are kept

- **JSON, as the saves are.** `JSON.stringify()` and `FileAccess` write the records as the slots are written. ConfigFile was chosen because its sections, `best`, `parties` and `looks`, are easy to read in a text editor. (API checked)

  ```gdscript
  var file := FileAccess.open(path, FileAccess.WRITE)
  if file != null:
  	file.store_string(JSON.stringify({"best": _best}, "\t"))
  ```

- **A Resource file.** A `Resource` with `@export` fields, saved with `ResourceSaver.save()`, keeps the types. But a `.tres` or `.res` can hold a script, which can run when the file is loaded, so a file a player can change, or download from someone else, should not be a resource. ConfigFile and JSON hold only data. (not run)
- **In the save slot.** Records kept in the slot would start again with every New Game. The lesson keeps them apart so a couch's bests outlive any one party. (not run)
- **The platform's own.** Steam, consoles and phones have leaderboards and stats of their own, through their SDKs. They need the platform's plugin and account, so they are beyond this course. (not run)

## Showing a record

- ★ **Make it pulse.** A looping tween grows and shrinks the label. Its `pivot_offset` must be its middle, or it grows from its top-left corner. (API checked)

  ```gdscript
  _record.pivot_offset = _record.size / 2.0
  var tween := _record.create_tween().set_loops()
  tween.tween_property(_record, "scale", Vector2(1.2, 1.2), 0.3)
  tween.tween_property(_record, "scale", Vector2.ONE, 0.3)
  ```

  A container puts its children's scale back to 1 each time it lays them out, but the tween sets it again on the next frame, so the pulse goes on. (run)
- **Say what it beat.** Read `Records.best()` before `offer()`, and show the old best with the new one. (API checked)

  ```gdscript
  func record_text(old_best: int) -> String:
  	return "Record! (was %d)" % old_best if old_best > 0 else "Record!"
  ```

- **A toast.** The shell's toast, which shows achievements, could also announce a record. The toast is an autoload, so it stays on screen as the results close and the scene changes. (API checked)

  ```gdscript
  Toast.show_message("New record in %s!" % data.display_name)
  ```

## Parties won

- **Count by character.** Keep a count for each character instead of one for the couch: "Wren has won 3 parties". (API checked)

  ```gdscript
  func count_win(n: int) -> int:
  	var id := Party.character(n)
  	_wins[id] = _wins.get(id, 0) + 1
  	return _wins[id]
  ```

- **Count a party once.** A party isn't saved once it is over, so Continue plays its last turn again, and a second win counts again. To count it only once, keep the seed of the last party counted, in `records.cfg`, and skip a party with the same seed. (API checked)

  ```gdscript
  func count_once() -> bool:
  	if Party.party_seed() == _last_won_seed:
  		return false
  	_last_won_seed = Party.party_seed()
  	return true
  ```

## Each seat's look

- ★ **By controller, not by seat.** The lesson keeps a look for each seat, which suits a couch where people sit in the same places. Keyed by the controller instead, a pad gets its look back in any seat. `Input.get_joy_guid()` names a controller by its model, the same from one evening to the next, so two pads of the same model share a key. The keyboard's two key sets, 16 and 17, aren't controllers, so they keep their own numbers. (API checked)

  ```gdscript
  func look_key(player_device: int) -> String:
  	if player_device in Input.get_connected_joypads():
  		return Input.get_joy_guid(player_device)
  	return "keys_%d" % player_device
  ```

- **Profiles.** Let each player type a name, with the keyboard on screen from game 08's shell, and keep a look, wins and records for each name. (not run)
- **No swap.** When a seat's colour is taken, keep the seat's own colour instead of swapping with an open seat. It is simpler, but the look comes back only half. (not run)
