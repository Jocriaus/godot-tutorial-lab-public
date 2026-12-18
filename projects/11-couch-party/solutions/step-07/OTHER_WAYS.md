# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Party` keeps the party in the shell's `Saves.state`, a Dictionary written as JSON,
with a reader for each value that turns JSON's numbers back into `int`s; `Records` keeps the
records in a ConfigFile of their own.

Other ways:
- ★ **Keep Godot's types in the JSON.** `JSON.from_native()` writes each value with its type, and
  `JSON.to_native()` gives back an `int` as an `int` and a `Vector2` as a `Vector2`; plain
  `JSON.stringify()` gives `3.0` for 3 and the string `"(16.0, 32.0)"` for a Vector2. Trade-off:
  the file is harder to read and edit by hand, and the shell's Saves would change in every
  game. (run)

  ```gdscript
  var text := JSON.stringify(JSON.from_native(Saves.state))
  var state: Dictionary = JSON.to_native(JSON.parse_string(text))
  ```
- ★ **A Seat class instead of a Dictionary.** A small class with typed fields catches a misspelt
  key as a parse error, where `seat["cions"]` fails only when it runs. It turns into a Dictionary
  for the save and back. Trade-off: two functions to keep in step with the fields. (API checked)

  ```gdscript
  class Seat:
  	var character := ""
  	var colour := 0
  	var cpu := true
  	var coins := 0

  	func to_dict() -> Dictionary:
  		return {"character": character, "colour": colour, "cpu": cpu, "coins": coins}

  	static func from_dict(data: Dictionary) -> Seat:
  		var seat := Seat.new()
  		seat.character = str(data.get("character", ""))
  		seat.colour = int(data.get("colour", 0))
  		seat.cpu = bool(data.get("cpu", true))
  		seat.coins = int(data.get("coins", 0))
  		return seat
  ```
- **A version that moves old saves on.** The lesson only raises `SAVE_VERSION` when a key changes
  meaning, and the shell's `Saves` turns away a save from a later version. When a version 2
  changes a key, a function can bring a version 1 save up to date as it loads, so old saves still
  play. (API checked)

  ```gdscript
  # Version 2 counted coins in tens: a version 1 save's coins are moved on.
  func migrate(data: Dictionary) -> Dictionary:
  	if int(data.get("version", 1)) < 2:
  		for seat: Dictionary in data["state"]["seats"]:
  			seat["coins"] = int(seat["coins"]) * 10
  		data["version"] = 2
  	return data
  ```
- **Binary saves with `store_var()`.** `FileAccess.store_var()` and `get_var()` write and read any
  Variant with its types, smaller and faster than JSON. Trade-off: nobody can read or mend the
  file by hand, and it stays tied to Godot's format. (run)
- **The records in the save slots.** Each slot could keep its own best scores. Trade-off: New
  Game in another slot would show no records, and saving over a slot would lose them: the
  lesson keeps them apart for that reason.
- **Records per player.** Records could belong to a name typed at the join screen, so each
  person on the couch has their own best scores. Trade-off: a name to type or pick every party,
  with a controller. (not run)
- **Records as a Resource.** A `.tres` written by `ResourceSaver.save()` keeps typed fields with
  no conversion. Trade-off: a `.tres` can carry a script that runs when it loads, so a records
  file passed from player to player is unsafe to load: keep `.tres` for what ships with the
  game, and plain data for what players write. (not run)
