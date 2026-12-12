# 09 Random, Timers and Cooldowns: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

### Timers and Cooldowns, steps 1 to 17

These apply to many steps. Each step's notes point to them (P1 to P7) instead of repeating them.

- **P1 ★ Which timer for what.** The lesson uses three: adding up `delta` (the clock, step 8), a Timer
  node (the hens, step 16) and `create_timer()` (the cluck, the end of the week), plus `await` on
  signals. What the probes measured in 4.7.2:
  - A **Timer node** pauses with its node and times out **at most once per frame**: at 10 frames a
    second, a 0.05 s Timer fired 21 times in 2.1 s of `delta`, not 41 (run). Never drive a clock with a
    Timer faster than the frame rate; adding `delta` can't lose time.
  - **`create_timer(t)`** keeps running under the pause unless its second argument is `false` (after
    0.4 s paused, a default 0.5 s timer had run down to 0 while a Tween held still; run). Its
    `time_left` can be written: set back to 1.2 at 0.6 s, the timeout came at 1.79 s (run).
  - **Counting `delta`** in `_process` is one float, pauses with the node and follows `Engine.time_scale`
    (at time scale 8, `delta` added up to 8.12 s in one real second; run).
  - **`Time.get_ticks_msec()`** timestamps need no per-frame code but ignore both the pause and the time
    scale: right for real-time cooldowns (Part 4), wrong for game time.
  - **A Tween** (`tween_interval`, `tween_method` over a whole span, 4.7's `tween_await`) is bound to its
    node: it pauses and dies with it, and `set_speed_scale()` fast-forwards it.
  - **An AnimationPlayer** is a timeline you play or `seek()`; method and audio tracks fire at exact
    moments.
  Timer, `create_timer()` and Tween each have an `ignore_time_scale` switch, so a debug fast-forward can
  leave menu timings alone. (API checked)
- **P2 Game time as one number.** The lesson keeps `day` and `minute` apart in `Saves.state`. Keeping
  the week as minutes since day 1 makes "has the fair closed?" or "is it after 18:00 on day 6?" one
  comparison, and a schedule a sorted list. Trade-off: the night jumps from 24:00 to 06:00, so the
  number skips; the day and minute stay what the HUD shows. A third choice, as real-time farming games
  do, is the player's own clock (`Time.get_datetime_dict_from_system()`): no pause or fast-forward, and
  a player can change it. (API checked)

  ```gdscript
  # game.gd: the whole week as one number of minutes since day 1, 00:00.
  func week_minute() -> float:
  	return (day() - 1) * 1440.0 + minute()
  ```
- **P3 Polling or signals.** The HUD's clock label and `DayLight` read `Game` every frame: cheap, and
  right at once after a load or a jump. The church, the lights and the farm listen to `hour_changed` and
  `day_started`: they act once, at the moment. A listener must also be right when it starts in the
  middle of a day; `NightLight` reads the time in `_ready()` for that, and `set_minute()` announces every
  hour a jump passes. Alternatives: a `minute_changed` signal (step 8), or one call to a group
  (`get_tree().call_group()`, step 11) in place of many connections.
- **P4 ★ `await`, and what can stop it.** An `await` goes on only if the signal comes and its object
  still exists. A freed hen's cluck simply ends, which is fine; but an animation replaced by another
  never sends `animation_finished`, so a flag set before the `await` stays set (probe: a 1.12 s row
  replaced at 1.02 s, still "busy" 3 s later). Safer: wait on something that always ends (a timer of
  the row's length, step 13), check a counter after the wait (as `cluck()` does), or make whatever
  interrupts also leave the state right. (run)
- **P5 Data as Resources, state in the save.** What never changes during play is a Resource
  (`CropData`); what does is JSON-friendly Dictionaries in `Saves.state`, keyed `"x,y"` and never changed
  in place. Alternatives: typed structures in memory (`Dictionary[Vector2i, ...]`) turned into JSON
  only when saving; `JSON.from_native()` and `to_native()` keep Godot types (a `{Vector2i(3, 4): {...}}`
  came back with a Vector2i key; run) at the cost of a Godot-flavoured file; `FileAccess.store_var()`
  keeps them in binary; a Resource saved to `user://` is typed but can carry a script, so it is unsafe
  for files players share.
- **P6 Finding things, and naming them.** Signals go up (Door to Map to Farm; Reach to Map, with the
  node's name bound on), `Game`'s signals reach any scene, and maps find their doors with
  `find_children()` by class. Alternatives: an exported id on Reach and Door, so a rename in the Scene
  dock can't break the match (steps 10 and 17 both warn about names); groups
  (`add_to_group(&"doors")`); `%UniqueName` inside one scene. Trade-off: an export must be filled in,
  a group is global to the tree.
- **P7 ★ Running and checking a step.** F5 runs the title, F6 the open scene. A day takes 4.5 real
  minutes and the fair is a week away, so:
  - From a terminal (not run; flags in `--help`): `godot --path <project> --time-scale 8` runs
    everything eight times faster (walking, hens and fades too); `--max-fps 10` is step 8's low frame
    rate without editing Project Settings; `--fixed-fps 60` gives every frame the same `delta`, so a run
    repeats exactly; `--debug-collisions` shows doors and reaches.
  - A debug key that moves the clock (below), only in debug builds.
  - **Project > Open User Data Folder**, then `saves/slot_1.json` in a text editor: set `"day": 7` and
    `"minute": 1070`, save, and Continue lands ten minutes before the fair closes.
  - While it runs, the Scene dock's **Remote** tab shows `Game` (`running`) and `Saves` (`state`, live),
    and a hen's Timer with its `time_left`; a breakpoint (F9 in the script gutter) stops in
    `set_minute()` when an hour turns.

  ```gdscript
  # game.gd: in a debug build, F3 moves the clock to five to the next hour.
  func _unhandled_key_input(event: InputEvent) -> void:
  	var key := event as InputEventKey
  	if OS.is_debug_build() and key.pressed and not key.echo and key.physical_keycode == KEY_F3:
  		set_minute(floorf(minute() / 60.0) * 60.0 + 55.0)
  ```
  (API checked)

### Timers and Cooldowns, steps 18 to 27

These apply to many steps. Each step's notes point to them (P1 to P6) instead of repeating them.

- **P1 ★ Four ways to make a roll repeat.** (a) The global generator after `seed(n)`: one line, but
  every other `randf()` in the game (the hens' wandering, the cluck) moves it, and its place can't
  be read or saved. (b) A generator with a saved `state` (step 18): exact, but every roll depends on
  every roll before it. (c) A generator per use, `rng_for(day, name)` (step 21 on): nothing saved,
  nothing shared. (d) A pure function of the inputs: `rand_from_seed(n)` returns `[value, n]` and
  changes nothing (probe: `rand_from_seed(42)` gave `[492690617, 42]` both times), so a roll for one
  cell of one day needs no generator object at all. Best for per-cell or per-tile randomness (grass
  tufts, crop variants) where making a generator each time would be wasteful. (run: the same value
  twice for the same cell)

  ```gdscript
  # game.gd: a roll that is a pure function of the seed, the day and a cell: nothing made, nothing saved.
  func roll_at(day_number: int, cell: Vector2i) -> float:
  	var key := seed_from_text("%d:%d:%d,%d" % [run_seed(), day_number, cell.x, cell.y])
  	return float(rand_from_seed(key)[0] & 0xFFFFFF) / 16777216.0
  ```
- **P2 Save the dice, or save what they gave.** The lesson saves only the seed and what the player
  did (`forage_taken`, `gift_day`, `chests_opened`) and rolls everything again on load. Saving the
  morning's results instead (`"forage": [{"item": "blackberry", "cell": [44, 7]}, ...]`, rolled once
  in `start_day()`) makes a save immune to later code changes (no `LAYOUT_VERSION` needed for it)
  and is easier to inspect in the JSON. Trade-off: a bigger save, and anything that must look ahead
  (the forecast, the pity walk, the fair's list) still needs the roll as a function.
- **P3 Typed scenes instead of `set(&"item", ...)`.** `forage.set(&"item", ...)` and
  `chest.set(&"iron", ...)` fail silently on a misspelt name (probe: `Node2D.set(&"itme", 5)` printed
  nothing and `get` gave `null`). With a `class_name` on the scene's script and `instantiate() as
  Forage`, a misspelt field is a parse error. Trade-off: one more global class name. (API checked)

  ```gdscript
  # forage.gd: a class_name, so outside.gd can set its fields typed.
  class_name Forage
  extends Node2D

  var item: ItemData
  var count := 1
  var index := 0
  ```

  ```gdscript
  # outside.gd: a misspelt field is now a parse error, not a silent no-op.
  func _put_forage(drawn: Dictionary, index: int, at: Vector2) -> void:
  	var forage := FORAGE_SCENE.instantiate() as Forage
  	forage.item = drawn["item"]
  	forage.count = drawn["count"]
  	forage.index = index
  	forage.position = at
  	_forage.add_child(forage)
  ```
- **P4 ★ Check a table, a week or many weeks from the terminal.** A SceneTree script run with
  `godot --headless --path . --script res://tools/roll_table.gd` rolls a table 100 000 times with a
  fixed seed and prints the shares; the same kind of loop over seeds 0 to 999
  reproduces the README's "50 of 1000 weeks" and "133 of 1000" counts and finds rare bad weeks no
  playtest would. A script that only loads resources can work in `_initialize()`; one that needs the
  `Game` autoload waits for the first frame (`process_frame.connect(_run, CONNECT_ONE_SHOT)`), when
  autoloads are in the tree (probe). Put it outside `scripts/` so it never ships. (run, with a table
  built in code: seed 1234 gave 47.87, 32.07, 16.12 and 3.94 % for weights 12, 8, 4 and 1)

  ```gdscript
  # roll_table.gd, outside res://scripts: godot --headless --path . --script res://tools/roll_table.gd
  extends SceneTree

  const DRAWS := 100000

  func _initialize() -> void:
  	var table := load("res://data/loot/forage_summer.tres") as LootTable
  	var rng := RandomNumberGenerator.new()
  	rng.seed = 1234  # fixed: the same output every run, so a change shows
  	var counts := {}
  	for i in DRAWS:
  		var id := (table.roll(rng)["item"] as ItemData).id
  		counts[id] = int(counts.get(id, 0)) + 1
  	for index in table.entries.size():
  		var id := table.entries[index].item.id
  		print("%-14s %5.2f %%  (weights say %5.2f %%)" % [id, 100.0 * int(counts.get(id, 0)) / DRAWS, table.chance(index)])
  	quit()
  ```

  To play a chosen week without typing it each time, read a user argument in `new_week.gd`:
  `godot --path . -- --seed=MEADOW`. (API checked)

  ```gdscript
  # new_week.gd: godot --path . -- --seed=MEADOW starts that week without the keyboard (debug builds).
  func _seed_from_command_line() -> String:
  	if not OS.is_debug_build():
  		return ""
  	for arg in OS.get_cmdline_user_args():
  		if arg.begins_with("--seed="):
  			return arg.trim_prefix("--seed=")
  	return ""
  ```
- **P5 A fingerprint test for a known week.** The lesson's tests check rules (the same seed gives
  the same farm twice in one run), not that MEADOW is still the MEADOW of the screenshots after an
  edit. Store one week's rolls as text and compare: an accidental extra draw (as when step 26 moved
  the forage cells to a stream of their own) fails the test, and when the change is on purpose you
  paste the new text and raise `LAYOUT_VERSION` if the layout moved. Trade-off: the test must be
  updated by hand after every deliberate change. (API checked)

  ```gdscript
  # test_part3.gd: the same seed still gives the same week after a code change.
  const MEADOW_WEEK := "paste the first run's output here"

  func test_meadow_week_unchanged() -> Variant:
  	Game.set_seed_text("MEADOW")
  	var week: Array = []
  	for day_number in range(1, Game.WEEK_DAYS + 1):
  		week.append([Game.weather(day_number), Game.forage_on(day_number).size(), Game.eggs_on(day_number).size()])
  	if str(week) != MEADOW_WEEK:
  		return "the MEADOW week has changed: " + str(week)
  	return ""
  ```
- **P6 Seeds that outlive a Godot version.** FNV-1a fixes the seed's number, but the class
  reference says of RandomNumberGenerator: "The underlying algorithm is an implementation detail and
  should not be depended upon", and FastNoiseLite is a library that can change too. For weeks shared
  between players on different versions, roll with a generator of your own. Trade-off: slower than
  the engine's, you own its quality, and `rand_weighted()` and the noise would need versions of
  their own as well. (run: six-sided rolls from MEADOW's seed came out 3, 5, 2, 1, 2)

  ```gdscript
  # week_random.gd: a generator of our own (xorshift32), the same numbers in every Godot version.
  class_name WeekRandom
  extends RefCounted

  var _state := 1

  func _init(seed_number: int) -> void:
  	_state = seed_number & 0xFFFFFFFF
  	if _state == 0:
  		_state = 1

  ## A whole number from 0 to 2^32 - 1.
  func next() -> int:
  	_state ^= (_state << 13) & 0xFFFFFFFF
  	_state ^= _state >> 17
  	_state ^= (_state << 5) & 0xFFFFFFFF
  	return _state

  ## A whole number from `from` to `to`; the modulo's bias is too small to matter in a game.
  func randi_range(from: int, to: int) -> int:
  	return from + next() % (to - from + 1)

  func randf() -> float:
  	return next() / 4294967296.0
  ```

### Timers and Cooldowns, steps 28 to 38

These apply to many steps. Each step's notes point to them (P1 to P6) instead of repeating them.

- **P1 ★ Which clock stops in the pause, which follows the time scale (measured).** Three phases of
  0.5 s of real time each (normal, paused, `Engine.time_scale = 4`), in game seconds counted:

  | Clock | normal | + paused | + scale 4 |
  | --- | --- | --- | --- |
  | `delta` added up (`Cooldown`), a Timer node, `create_timer(t, false)`, a node's Tween | 0.51 | 0.51 | 2.51 |
  | the same with `Timer.ignore_time_scale`, `create_timer(t, false, false, true)`, `Tween.set_ignore_time_scale(true)` | 0.51 | 0.51 | 1.01 |
  | `create_timer(t)` with its default `process_always = true` | 0.51 | 1.03 | 3.03 |
  | `Time.get_ticks_msec()` | 0.50 | 1.02 | 1.52 |

  Step 32's table could gain the Tween row: a tween bound to a node stops and speeds up as the node's
  `delta` does, unless `set_ignore_time_scale(true)`. A pausable node also got exactly one
  `NOTIFICATION_PAUSED`. (run)
- **P2 ★ One game clock, and cooldowns as timestamps.** An autoload adds up `delta` (`now`); a
  cooldown is then only a `ready_at` number, nothing ticks it, the pause and the time scale come free,
  and a save keeps `ready_at - now`. Better with many cooldowns (enemies, crops); trade-off: progress
  and readiness need `now` passed in, and everything must read the same clock. (run: ready at 10.8,
  not at 10.5)

  ```gdscript
  # clock.gd, an autoload: game seconds since the run started.
  extends Node
  var now := 0.0

  func _process(delta: float) -> void:
  	now += delta
  ```

  ```gdscript
  class_name StampCooldown
  extends RefCounted
  var duration := 1.0
  var ready_at := 0.0

  func start(now: float) -> void:
  	ready_at = now + duration

  func is_ready(now: float) -> bool:
  	return now >= ready_at
  ```
- **P3 Poll or signal for the HUD.** The rings poll `progress()` every frame and the flash listens to
  `ready`: poll what changes every frame, signal what happens once. Alternatives: each ring polls its
  own cooldown (step 29), or the cooldown emits `started` and the ring runs a tween (no per-frame
  code, but a restored or cut-short wait must restart the tween).
- **P4 Data as Resources, all the way.** Achievements are `.tres` files; tools' and abilities' times
  are `const` dictionaries in `farmer.gd` that the HUD also reads. An `AbilityData` Resource (step 30)
  would give one list for the farmer, the HUD and the prompts. Trade-off: one more class for two
  abilities.
- **P5 ★ One safe-write helper for every file in `user://`.** `Saves` and `Settings` write `.tmp`,
  keep `.bak` and rename; `Achievements` writes in place. One static helper used by all three keeps
  them alike; `ConfigFile.encode_to_text()` gives the text to hand it. (run: a second write left the
  first as `.bak`, both loaded back)

  ```gdscript
  class_name SafeFile
  ## Writes text to path.tmp, keeps the good file it replaces as path.bak,
  ## then renames the .tmp into place.
  static func write_text(path: String, text: String) -> Error:
  	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
  	if file == null:
  		return FileAccess.get_open_error()
  	file.store_string(text)
  	file.close()
  	if FileAccess.file_exists(path):
  		DirAccess.rename_absolute(path, path + ".bak")
  	return DirAccess.rename_absolute(path + ".tmp", path)
  ```
- **P6 ★ Running and checking these steps.** `godot --path <project> --time-scale 0.25` runs in slow
  motion, handy for the rings and the blue's spread (probe: the flag sets `Engine.time_scale` to 0.25
  at start), but from step 32 the farm sets the scale every frame in a debug build, so the flag only
  holds until the farm opens (see step 32's second way). While it runs: the Scene dock's **Remote**
  tab and the Inspector show the `Saves` autoload's `state` and `Settings.keen_look` live; a breakpoint
  on `cooldown.start()` or `Saves.save_run()` stops there with the stack. **Project > Open User Data
  Folder** shows `saves/`, the `.bak` files and `achievements.cfg`. `OS.has_feature("editor_runtime")`
  is true only for a game started from the editor, `OS.is_debug_build()` also in a debug export
  (probe). A release export is the only real check of debug-only code (fast-forward, step 37). (not
  run: editor and CLI)

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: The farm](step-04/OTHER_WAYS.md)
- [Step 5: The farmer](step-05/OTHER_WAYS.md)
- [Step 6: Title, pause and the farm](step-06/OTHER_WAYS.md)
- [Step 7: Save data for this game](step-07/OTHER_WAYS.md)
- [Step 8: A clock that runs on delta](step-08/OTHER_WAYS.md)
- [Step 9: Doors and a second map](step-09/OTHER_WAYS.md)
- [Step 10: Days, a calendar and bed](step-10/OTHER_WAYS.md)
- [Step 11: Dusk, night and lamps](step-11/OTHER_WAYS.md)
- [Step 12: The church keeps hours](step-12/OTHER_WAYS.md)
- [Step 13: Tilling the field](step-13/OTHER_WAYS.md)
- [Step 14: Crops as Resources](step-14/OTHER_WAYS.md)
- [Step 15: Harvest through an event bus](step-15/OTHER_WAYS.md)
- [Step 16: Hens on a Timer](step-16/OTHER_WAYS.md)
- [Step 17: The fair](step-17/OTHER_WAYS.md)
- [Step 18: A seed for the week](step-18/OTHER_WAYS.md)
- [Step 19: The farm laid out by the seed](step-19/OTHER_WAYS.md)
- [Step 20: A wood grown from the seed](step-20/OTHER_WAYS.md)
- [Step 21: A seed for every day](step-21/OTHER_WAYS.md)
- [Step 22: Weighted tables as Resources](step-22/OTHER_WAYS.md)
- [Step 23: The neighbour's house](step-23/OTHER_WAYS.md)
- [Step 24: Chests](step-24/OTHER_WAYS.md)
- [Step 25: Weather from the seed](step-25/OTHER_WAYS.md)
- [Step 26: The season and the fair's list from the seed](step-26/OTHER_WAYS.md)
- [Step 27: Seeing the odds](step-27/OTHER_WAYS.md)
- [Step 28: A cooldown of your own](step-28/OTHER_WAYS.md)
- [Step 29: Cooldown rings on the HUD](step-29/OTHER_WAYS.md)
- [Step 30: Sprint and Keen Eye](step-30/OTHER_WAYS.md)
- [Step 31: Keen Eye in blue and red](step-31/OTHER_WAYS.md)
- [Step 32: Game time or real time?](step-32/OTHER_WAYS.md)
- [Step 33: Autosave, and "do not turn off"](step-33/OTHER_WAYS.md)
- [Step 34: Save on quit](step-34/OTHER_WAYS.md)
- [Step 35: Local achievements](step-35/OTHER_WAYS.md)
- [Step 36: The achievements screen](step-36/OTHER_WAYS.md)
- [Step 37: How the art and sounds were made, and export](step-37/OTHER_WAYS.md)
- [Step 38: Run the tests](step-38/OTHER_WAYS.md)
