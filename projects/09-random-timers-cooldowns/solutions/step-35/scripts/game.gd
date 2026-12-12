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
## Emitted when what the farmer carries changes.
signal items_changed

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
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The seasons, in the order the seed's roll counts them. A week without a
## seed is summer's: the season the TileSet was drawn in.
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const DEFAULT_SEASON := "summer"
## Each season's forage in the wood, and how many lie out each morning.
const FORAGE: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/forage_spring.tres"),
	"summer": preload("res://data/loot/forage_summer.tres"),
	"autumn": preload("res://data/loot/forage_autumn.tres"),
	"winter": preload("res://data/loot/forage_winter.tres"),
}
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the neighbour may give: their own table.
const GIFTS: LootTable = preload("res://data/loot/gifts.tres")
## What the chests hold; how many spots the wood keeps for them, and how
## many chests stand out each morning, of which about one in four is iron.
const WOODEN_CHEST: LootTable = preload("res://data/loot/wooden_chest.tres")
const IRON_CHEST: LootTable = preload("res://data/loot/iron_chest.tres")
const CHEST_SPOTS := 8
const CHESTS_LEAST := 1
const CHESTS_MOST := 3
const IRON_CHANCE := 0.25
## Bad-luck protection: after this many mornings in a row without an iron
## chest, the next morning's first chest is iron.
const PITY_DAYS := 4
## Each season's weather. Its lines are ItemData too, kept in
## data/weather/, where the bag never looks.
const WEATHER: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/weather_spring.tres"),
	"summer": preload("res://data/loot/weather_summer.tres"),
	"autumn": preload("res://data/loot/weather_autumn.tres"),
	"winter": preload("res://data/loot/weather_winter.tres"),
}
## A week without a seed (a test, or a scene run on its own) stays sunny.
const SUNNY: ItemData = preload("res://data/weather/sun.tres")
## The fair's list is drawn from two tables, each without repeats: two
## crops, and three of the season's things (its forage and the egg). Only
## what every week can supply is in them: no golden acorn, no chest finds.
const FAIR_CROPS: LootTable = preload("res://data/loot/fair_crops.tres")
const FAIR_CROPS_COUNT := 2
const FAIR_SEASON: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/fair_spring.tres"),
	"summer": preload("res://data/loot/fair_summer.tres"),
	"autumn": preload("res://data/loot/fair_autumn.tres"),
	"winter": preload("res://data/loot/fair_winter.tres"),
}
const FAIR_SEASON_COUNT := 3
## The list of a week without a seed: what the judge wants, how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today; "gift_day" the day of the neighbour's last gift;
	# "chests_opened" the spots of the chests opened today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": [], "gift_day": 0, "chests_opened": []}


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


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	if weather() == "rain":
		_rain_on_soil()
	Saves.state["forage_taken"] = []
	Saves.state["chests_opened"] = []
	day_started.emit(day())


# This morning's eggs. Yesterday's that weren't picked up are gone.
func _lay_eggs() -> void:
	Saves.state["eggs"] = eggs_on(day())


## The eggs laid on a day: each hen lays half the time, somewhere in the
## yard. The places are fractions of the yard, 0 to 1, so the yard's size
## is the hen house's business. The rolls come from the day's own "eggs"
## stream: nothing else moves them, so the fair can count on them.
func eggs_on(on_day: int) -> Dictionary:
	var rng := rng_for(on_day, "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	return laid


## The forage put out in the wood on a day: 8 to 12 rolls of the season's
## table, from the day's own "forage" stream, as {"item": ItemData,
## "count": 1}, in the order the wood lays them out. Only the seed and the
## day decide it, so the fair can count on it too.
func forage_on(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "forage")
	var table := FORAGE[season()]
	var found: Array[Dictionary] = []
	for index in rng.randi_range(FORAGE_LEAST, FORAGE_MOST):
		found.append(table.roll(rng))
	return found


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## The neighbour's gift today, {"item": ItemData, "count": 2}: drawn from
## the day's own stream, so it is the same whatever hour you call.
func todays_gift() -> Dictionary:
	return GIFTS.roll(rng_for(day(), "gift"))


## True once today's gift has been given.
func gift_taken() -> bool:
	return int(Saves.state.get("gift_day", 0)) == day()


## Gives today's gift through the bus and returns it, or {} if it was given
## already. The save keeps the day of the last gift, so tomorrow there is
## another without anything to reset.
func take_gift() -> Dictionary:
	if gift_taken():
		return {}
	var gift := todays_gift()
	Saves.state["gift_day"] = day()
	Events.item_gained.emit((gift["item"] as ItemData).id, gift["count"])
	Events.stat_added.emit(&"gifts_received", 1)
	return gift


## A morning's chests: one to three of the week's chest spots, never one
## twice, as [{"number": 5, "iron": false}, ...]. Each day rolls its own
## from its "chests" stream; then bad-luck protection makes the first one
## iron after PITY_DAYS mornings without. Those mornings are counted by
## rolling the week again from day 1, from the seed alone, so the week
## still comes out the same every time.
func chests_on(on_day: int) -> Array[Dictionary]:
	return _walk_chests(on_day)["chests"]


## How many mornings in a row before this one had no iron chest.
func days_without_iron(on_day: int) -> int:
	return _walk_chests(on_day)["dry"]


# Rolls each morning's chests from day 1 to this one, counting the mornings
# in a row without iron and making the first chest iron after PITY_DAYS of
# them. Returns this morning's chests and the count before it.
func _walk_chests(on_day: int) -> Dictionary:
	var chests: Array[Dictionary] = []
	var dry := 0
	for each_day in range(1, on_day + 1):
		if each_day > 1:
			dry = 0 if _has_iron(chests) else dry + 1
		chests = _roll_chests(each_day)
		if dry >= PITY_DAYS and not _has_iron(chests):
			chests[0]["iron"] = true
	return {"chests": chests, "dry": dry}


# One morning's chests as the dice fall, from the day's "chests" stream: the
# spots' numbers shuffled and the first one to three taken, each iron about
# one time in four.
func _roll_chests(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "chests")
	var order: Array = range(CHEST_SPOTS)
	shuffle(order, rng)
	var chests: Array[Dictionary] = []
	for number: int in order.slice(0, rng.randi_range(CHESTS_LEAST, CHESTS_MOST)):
		chests.append({"number": number, "iron": rng.randf() < IRON_CHANCE})
	return chests


func _has_iron(chests: Array[Dictionary]) -> bool:
	return chests.any(func(chest: Dictionary) -> bool: return chest["iron"])


## True if today's chest on the week's chest spot with this number has
## been opened.
func chest_opened(number: int) -> bool:
	for opened: Variant in Saves.state.get("chests_opened", []):
		if int(opened) == number:
			return true
	return false


## What today's chest on the spot with this number holds, {"item":
## ItemData, "count": 3}, from its own stream: opening another chest first
## changes nothing.
func chest_contents(number: int, iron: bool) -> Dictionary:
	var table := IRON_CHEST if iron else WOODEN_CHEST
	return table.roll(rng_for(day(), "chest:%d" % number))


## Opens today's chest on the spot with this number: gives what it holds
## through the bus and returns it, or {} if it was opened already.
func open_chest(number: int, iron: bool) -> Dictionary:
	if chest_opened(number):
		return {}
	var found := chest_contents(number, iron)
	var opened: Array = (Saves.state.get("chests_opened", []) as Array).duplicate()
	opened.append(number)
	Saves.state["chests_opened"] = opened
	Events.item_gained.emit((found["item"] as ItemData).id, found["count"])
	Events.stat_added.emit(&"chests_opened", 1)
	if iron:
		Events.stat_added.emit(&"iron_chests_opened", 1)
	return found


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


## The weather on a day, by id: "sun", "cloud", "rain" or "snow"; today's
## when no day is given. Each day's comes from its own stream, so
## tomorrow's is already known: the forecast board reads it.
func weather(on_day := -1) -> String:
	return weather_kind(on_day).id


## The weather on a day as its ItemData, for the name and the icon.
func weather_kind(on_day := -1) -> ItemData:
	if seed_text() == "":
		return SUNNY
	var which := day() if on_day < 0 else on_day
	return WEATHER[season()].roll(rng_for(which, "weather"))["item"]


# Rain waters every tilled cell for the day, as the can would.
func _rain_on_soil() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		(soil[key] as Dictionary)["wet"] = true
	Saves.state["soil"] = soil


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The week's season, from the week's own "season" stream.
func season() -> String:
	if seed_text() == "":
		return DEFAULT_SEASON
	return SEASONS[rng_for(0, "season").randi_range(0, SEASONS.size() - 1)]


## The fair's list: item to how many. The week's "fair" stream draws two
## crops, then three of the season's things, each table without repeats.
## A week without a seed keeps the hand list.
func fair_list() -> Dictionary:
	if seed_text() == "":
		return FAIR_LIST
	var rng := rng_for(0, "fair")
	var wanted := {}
	# The season's things are drawn from what this week puts out, so the list
	# never asks for more than the week gives.
	for drawn: Dictionary in FAIR_CROPS.draw(rng, FAIR_CROPS_COUNT) + FAIR_SEASON[season()].draw(rng, FAIR_SEASON_COUNT, week_supply()):
		wanted[(drawn["item"] as ItemData).id] = drawn["count"]
	return wanted


## What the week puts out for the fair, item to how many: the eggs the hens
## lay and the forage on the paths, from day 1 to the fair's day. Crops
## aren't in it: they grow from the seeds the farmer starts with.
func week_supply() -> Dictionary:
	var supply := {"egg": 0}
	for each_day in range(1, WEEK_DAYS + 1):
		supply["egg"] = int(supply["egg"]) + eggs_on(each_day).size()
		for found: Dictionary in forage_on(each_day):
			var id := (found["item"] as ItemData).id
			supply[id] = int(supply.get(id, 0)) + int(found["count"])
	return supply


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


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


## Keeps each ability's cooldown in the save as the seconds it has left, by
## ability.
func set_cooldowns(left: Dictionary) -> void:
	Saves.state["cooldowns"] = left


## The seconds each ability's cooldown had left at the last save, by
## ability: none before the first.
func cooldowns_left() -> Dictionary:
	return Saves.state.get("cooldowns", {})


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


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
