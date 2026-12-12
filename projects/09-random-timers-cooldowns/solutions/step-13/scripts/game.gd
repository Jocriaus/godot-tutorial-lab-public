# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down", "soil": {}}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00.
func start_day() -> void:
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled.
func till(cell: Vector2i) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = {}
	Saves.state["soil"] = soil


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
