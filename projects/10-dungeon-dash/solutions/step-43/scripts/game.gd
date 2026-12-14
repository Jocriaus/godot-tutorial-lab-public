# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the rooms seen, cleared and looted,
## each player's hearts, the coins and keys, where they stand, how many drops the
## run has rolled, and the run's numbers: the foes felled, the time played,
## and whether the hero has been hurt on this floor. It also names the
## floors, makes the run's seeded generators and the plan of each floor,
## keeps the plan's fingerprint, so a save made on a floor this game no
## longer makes starts the floor again, and tells the bus what the
## achievements count. An autoload, reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed
## The hero moved to another room, or down to another floor. The map listens.
signal room_changed
## The run went down to the next floor. The floor's banner listens.
signal floor_changed

## The save format's version. Raise it when a key changes what it means: an
## older game then counts the newer save as broken instead of misreading it.
## A new key needs no raise, as a save without it loads with its default.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The half hearts a fallen hero gets up with: one heart.
const REVIVE_HEARTS := 2
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"
## Each floor's foes, floor 1 first.
const FOE_TABLES: Array[String] = ["res://data/foes/cellars.tres",
		"res://data/foes/flooded.tres", "res://data/foes/ember.tres"]
## The floors' names, and the set of blocks each is built from.
const FLOOR_NAMES: Array[String] = ["The Cellars", "The Flooded Halls", "The Ember Vault"]
const PALETTES: Array[String] = ["cellars", "flooded", "ember"]
## The deepest floor: its stairs room is the Warden's arena.
const LAST_FLOOR := 3
## The coins a run must end with for the Hoard achievement.
const HOARD := 100


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, no rooms seen, cleared or looted, the locked door locked,
	# full hearts, empty pockets, the hero where the room puts them ("spot"
	# empty), facing the camera, no drops rolled yet, no foes felled, no time
	# played, not hurt, and no plan's fingerprint yet ("plan" 0). Player 2's
	# hearts are "hearts_2", full until they join.
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"seen": [], "cleared": [], "looted": [], "unlocked": false,
			"hearts": MAX_HEARTS, "hearts_2": MAX_HEARTS, "coins": 0, "keys": 0, "spot": [],
			"heading": [0.0, 1.0], "drops": 0, "felled": 0, "time": 0.0, "hurt": false,
			"plan": 0}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## A floor's name, for its banner.
func floor_name(on_floor: int) -> String:
	return FLOOR_NAMES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## The set of blocks a floor's rooms are built from: "cellars", "flooded" or
## "ember", as in the blocks' file names.
func palette(on_floor: int) -> String:
	return PALETTES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## Takes the run down to the next floor, from its start, and not yet hurt
## there. Hearts, coins and keys come along. The bus hears that the run
## reached the floor, and if the floor left behind was got through unhurt.
func go_down() -> void:
	_leave_floor()
	Saves.state["floor"] = floor_number() + 1
	Saves.state["hurt"] = false
	_start_floor()
	Events.stat_added.emit(StringName("reached_floor_%d" % floor_number()), 1)
	floor_changed.emit()
	room_changed.emit()


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## Moves the hero to another room of the floor.
func set_room(at: Vector2i) -> void:
	Saves.state["room"] = [at.x, at.y]
	room_changed.emit()


## True if the hero has been in that room of the floor: the map shows it.
func is_seen(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("seen", []) as Array)


## Marks a room of the floor seen.
func set_seen(at: Vector2i) -> void:
	var seen: Array = Saves.state.get("seen", [])
	if not _cell_text(at) in seen:
		seen.append(_cell_text(at))
	Saves.state["seen"] = seen


## True if the hero has cleared that room of the floor: its foes stay gone.
func is_cleared(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("cleared", []) as Array)


## Marks a room of the floor cleared.
func set_cleared(at: Vector2i) -> void:
	var cleared: Array = Saves.state.get("cleared", [])
	if not _cell_text(at) in cleared:
		cleared.append(_cell_text(at))
	Saves.state["cleared"] = cleared


## True if that room's prize is taken: the key picked up, or the chest
## opened.
func is_looted(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("looted", []) as Array)


## Marks a room's prize taken.
func set_looted(at: Vector2i) -> void:
	var looted: Array = Saves.state.get("looted", [])
	if not _cell_text(at) in looted:
		looted.append(_cell_text(at))
	Saves.state["looted"] = looted


## True once the floor's locked door has been opened with a key.
func is_unlocked() -> bool:
	return bool(Saves.state.get("unlocked", false))


func set_unlocked() -> void:
	Saves.state["unlocked"] = true


## A player's health in half hearts, 0 to MAX_HEARTS: Player 1's, or
## Player 2's.
func hearts(player := 1) -> int:
	return int(Saves.state.get(_hearts_key(player), MAX_HEARTS))


## Heals a player's hero, or hurts them with a negative amount, in half
## hearts. It never goes below none or above full. A hurt to either is
## remembered for the floor.
func add_hearts(amount: int, player := 1) -> void:
	Saves.state[_hearts_key(player)] = clampi(hearts(player) + amount, 0, MAX_HEARTS)
	if amount < 0:
		Saves.state["hurt"] = true
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## How many foes the run has felled.
func felled() -> int:
	return int(Saves.state.get("felled", 0))


func add_felled() -> void:
	Saves.state["felled"] = felled() + 1


## How long the run has been played, in seconds: the dungeon adds each
## frame it runs, so the menus and the pause don't count.
func run_time() -> float:
	return float(Saves.state.get("time", 0.0))


func add_time(seconds: float) -> void:
	Saves.state["time"] = run_time() + seconds


## The run is over, won or lost: the bus hears what the achievements count.
## A win also gets the last floor through, and beats the Warden.
func end_run(won: bool) -> void:
	if won:
		_leave_floor()
		Events.stat_added.emit(&"wardens_felled", 1)
	if coins() >= HOARD:
		Events.stat_added.emit(&"hoards", 1)


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## True if the floor is the one the save was made on. The save keeps the
## fingerprint of the floor's plan; if this game makes a different plan from
## the same seed (an update added a room template, or changed how floors are
## laid out), the rooms the save names may not be there, so the floor starts
## again, and the hero keeps their hearts, coins and keys. A save from before
## fingerprints ("plan" 0) is taken as it is.
func check_plan() -> bool:
	var saved := int(Saves.state.get("plan", 0))
	var now := plan_fingerprint(floor_number())
	if saved == now or saved == 0:
		Saves.state["plan"] = now
		return true
	_start_floor()
	room_changed.emit()
	return false


## A floor's plan as one number, its fingerprint: the same rooms, doors,
## templates and locked door give the same number, and a change to any of
## them another. It is the plan written out as text and hashed as a seed's
## text is, so it is the same in every version of Godot.
func plan_fingerprint(on_floor: int) -> int:
	var plan := floor_plan(on_floor)
	var text := str(plan)
	for at in plan.templates:
		text += "\n%s %s" % [_cell_text(at), plan.templates[at]]
	text += "\nlock %s %d" % [_cell_text(plan.lock_room), plan.lock_side]
	return seed_from_text(text)


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## The foes a floor's fight rooms are filled from.
func foe_table(on_floor: int) -> FoeTable:
	return load(FOE_TABLES[clampi(on_floor, 1, FOE_TABLES.size()) - 1]) as FoeTable


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


# Where a player's hearts are kept: "hearts" for Player 1, as before Player 2
# could join, and "hearts_2".
func _hearts_key(player: int) -> String:
	return "hearts" if player == 1 else "hearts_%d" % player


# A room's cell as text, "3,2": a save keeps text exactly, where JSON would
# turn the numbers of a Vector2i into 3.0 and 2.0.
func _cell_text(at: Vector2i) -> String:
	return "%d,%d" % [at.x, at.y]


# The floor from its start: its first room, none of its rooms seen, cleared
# or looted, its locked door locked, the hero where a run starts, and the
# fingerprint of its plan for the save.
func _start_floor() -> void:
	Saves.state["room"] = START_ROOM.duplicate()
	for list: String in ["seen", "cleared", "looted", "spot"]:
		Saves.state[list] = []
	Saves.state["unlocked"] = false
	Saves.state["plan"] = plan_fingerprint(floor_number())


# The hero is leaving the floor, down the stairs or by beating the Warden:
# got through without a hurt, it counts for Untouched.
func _leave_floor() -> void:
	if not bool(Saves.state.get("hurt", false)):
		Events.stat_added.emit(&"untouched_floors", 1)
