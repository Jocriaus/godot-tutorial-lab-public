# Step 33: What a run's save holds: other ways

Other ways to build what step 33 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the save holds the seed and the run's progress (the floor, the room, the
rooms seen, cleared and looted, the hero's spot, hearts, coins and keys), never the map.
Continue makes the floor's plan again from the seed and builds the room the save names.
The save also keeps the plan's fingerprint, a number made from the plan's text: if this
game makes a different plan from the same seed, the floor starts again from its first
room, and the hero keeps their pockets. In the lesson's test, a run saved on floor 2 and
loaded after a restart came back with the same room, doors, foes, spot and pockets; with
the fingerprint changed by hand, it came back in the floor's first room.

Other ways:

**What the save keeps of the floor**
- ★ **The plan itself.** Write each room's kind, doors and template into the save, and
  build from that on Continue instead of from the seed. Trade-off: a run survives any
  change to how floors are made, but the save grows (floor 2 of MOSS: 333 characters of
  JSON) and the plan needs code both ways. The lesson's fingerprint is one number and
  needs no reading back. (run: MOSS floor 2 written and read back gave the same map,
  templates and locked door)

  ```gdscript
  # floor_plan.gd, another way: the plan itself goes into the save, and
  # Continue builds from it instead of from the seed.
  extends RefCounted


  func to_save(plan: FloorPlan) -> Dictionary:
  	var rooms := {}
  	for at in plan.kinds:
  		rooms["%d,%d" % [at.x, at.y]] = [plan.kinds[at], plan.doors[at], plan.templates[at]]
  	return {"rooms": rooms, "lock": [plan.lock_room.x, plan.lock_room.y, plan.lock_side]}


  func from_save(data: Dictionary) -> FloorPlan:
  	var plan := FloorPlan.new()
  	for cell: String in data["rooms"]:
  		var at := Vector2i(int(cell.get_slice(",", 0)), int(cell.get_slice(",", 1)))
  		var room: Array = data["rooms"][cell]
  		plan.kinds[at] = int(room[0]) as FloorPlan.Kind
  		plan.doors[at] = int(room[1])
  		plan.templates[at] = str(room[2])
  	var lock: Array = data["lock"]
  	plan.lock_room = Vector2i(int(lock[0]), int(lock[1]))
  	plan.lock_side = int(lock[2]) as Door.Side
  	return plan
  ```
- **A generator number you raise by hand.** Save `GENERATOR` and compare it on load.
  Trade-off: no hashing, but only as good as your memory: forget to raise it after adding
  a room template and old saves load into the wrong rooms. The fingerprint notices by
  itself. (API checked)

  ```gdscript
  # game.gd, another way: a number you raise by hand whenever floors change.
  extends Node

  const GENERATOR := 3


  func check_plan() -> bool:
  	if int(Saves.state.get("generator", GENERATOR)) == GENERATOR:
  		Saves.state["generator"] = GENERATOR
  		return true
  	Saves.state["generator"] = GENERATOR
  	return false
  ```
- **Nothing at all.** Most of the time the generator doesn't change, and a save just
  works. Trade-off: the day it does, Continue builds a room the save never saw, and the
  hero can stand inside a wall. In the lesson's probe, one more room template kept the
  same map but changed the templates the rooms got. (run)

**The fingerprint**
- **Godot's own hash.** `String.hash()` gives a 32-bit number in one call. Trade-off:
  shorter, but nothing promises it stays the same in a later Godot, and a different hash
  after an engine update would restart every saved floor. The lesson hashes with its own
  FNV-1a, as the seed already does. (API checked)

  ```gdscript
  # game.gd, another way: Godot's own hash of the plan's text.
  extends Node


  func plan_fingerprint(on_floor: int) -> int:
  	return str(Game.floor_plan(on_floor)).hash()
  ```
- **The plan's text itself.** Save `str(plan)` and compare text. Trade-off: you can read
  it in the file, but it is long, and the map text alone misses the templates and the
  locked door; add them as the lesson's `plan_fingerprint()` does. (not run)

**How the save is written**
- **Godot's binary format.** `FileAccess.store_var()` and `get_var()` keep a `Vector2i` a
  `Vector2i` and any whole number exact. Trade-off: no more `"3,2"` text for cells, but a
  player can't read or fix the file, and it is no longer the shell's JSON. (run: a room
  came back as a Vector2i and 9007199254740993 exactly; through JSON the cell became the
  text `"(3, 2)"` and the number 9007199254740992)

  ```gdscript
  # saves.gd, another way: Godot's binary format keeps a Vector2i a Vector2i.
  extends Node


  func write(path: String, state: Dictionary) -> void:
  	var file := FileAccess.open(path, FileAccess.WRITE)
  	file.store_var(state)


  func read(path: String) -> Dictionary:
  	var file := FileAccess.open(path, FileAccess.READ)
  	var data: Variant = file.get_var()
  	return data if data is Dictionary else {}
  ```
- **A Resource saved with `ResourceSaver`.** A `RunSave` class with typed properties,
  saved as `.tres`. Trade-off: typed and easy, but loading a `.tres` can run the scripts
  it names, so a save shared between players is a risk; JSON is only data. (not run)
- **Seeds as text only.** Save `"seed_text"` and make the number on load. Trade-off: one
  key less, and no worry about JSON's doubles (whole numbers above 2^53 lose their last
  digits; the lesson's seeds stay below 2^32). The lesson keeps both so the file shows
  the number a run uses. (not run)

**What a save brings back**
- ★ **The foes as they were.** Save each foe's health and spot, by its spawn point's
  number, and put them back. Trade-off: Continue resumes the fight exactly, but every foe
  needs save code. The lesson's foes come back fresh on their spawn points, from the
  room's own generator, so the same foes always stand in the same room. (not run)
- **Dropped coins.** Save the pickups still on the floor. Trade-off: nothing is lost on a
  reload, but drops need ids. The lesson saves only at safe moments, after the pickups
  are usually taken. (not run)
- **When the floor has changed.** Instead of starting the floor again: keep the hero in the
  nearest room that still exists, or refuse the save with a message. Trade-off: kinder
  or stricter, but both need more code; starting the floor again with full pockets is
  simple and fair. (not run)
