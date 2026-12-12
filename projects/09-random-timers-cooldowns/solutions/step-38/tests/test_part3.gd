# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 18 to 27): random, but fair.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const FARM_SCENE := "res://scenes/farm.tscn"
const NEW_WEEK_SCENE := "res://scenes/new_week.tscn"
const KEYBOARD_SCENE := "res://shell/keyboard.tscn"
const OUTSIDE_SCENE := "res://scenes/maps/outside.tscn"
const OUTSIDE_SCRIPT := "res://scripts/outside.gd"
const TITLE_SCENE := "res://shell/title.tscn"


# Step 18: RandomNumberGenerator and a seed -----------------------------------

# Digits alone are that number; words are hashed in capitals with FNV-1a.
func test_s18_seed_from_text() -> Variant:
	var game := _game()
	var digits: int = game.call(&"seed_from_text", "1234")
	var meadow: int = game.call(&"seed_from_text", "MEADOW")
	var lower: int = game.call(&"seed_from_text", "Meadow")
	var other: int = game.call(&"seed_from_text", "MEADOWS")
	if digits != 1234:
		return "the seed \"1234\" should be the number 1234, not %d" % digits
	if meadow != lower:
		return "\"MEADOW\" and \"Meadow\" should be one seed (%d, %d)" % [meadow, lower]
	if meadow == other:
		return "\"MEADOW\" and \"MEADOWS\" should be different seeds"
	# The same word must give the same week on every computer and version.
	return "" if meadow == 2625494336 else "FNV-1a of \"MEADOW\" is 2625494336, not %d" % meadow


func test_s18_seed_kept_as_typed() -> Variant:
	var game := _game()
	_new_week()
	game.call(&"set_seed_text", "  Meadow ")
	var shown: String = game.call(&"seed_text")
	var number: int = game.call(&"run_seed")
	if shown != "Meadow" or number != 2625494336:
		return "\"  Meadow \" should keep \"Meadow\" with the seed 2625494336, not \"%s\" and %d" % [shown, number]
	game.call(&"set_seed_text", "")
	shown = game.call(&"seed_text")
	number = game.call(&"run_seed")
	if not shown.is_valid_int() or shown.to_int() != number:
		return "an empty seed should pick a number and show its digits, not \"%s\" for %d" % [shown, number]
	return ""


# One seed gives the same eggs every week, whatever else draws from the
# global generator between the mornings; another seed gives other eggs.
func test_s18_same_seed_same_eggs() -> Variant:
	var first := _eggs_of_a_week("MEADOW", 0)
	var again := _eggs_of_a_week("Meadow", 25)
	var other := _eggs_of_a_week("BARLEY", 0)
	if first != again:
		return "the seed MEADOW laid different eggs in two weeks:\n%s\n%s" % [first, again]
	return "" if first != other else "the seeds MEADOW and BARLEY laid the same eggs"


# Saved on day 4 and loaded, the week lays the eggs it would have laid.
func test_s18_eggs_carry_on_after_a_save() -> Variant:
	var straight := _eggs_of_a_week("1234", 0)
	var game := _game()
	_new_week()
	game.call(&"set_seed_text", "1234")
	var eggs: Array = []
	for day in 3:
		game.call(&"start_day")
		eggs.append(game.call(&"eggs"))
	if _saves().call(&"save_run") != OK:
		return "Pause > Save failed"
	_saves().call(&"new_run", 1)
	if not _saves().call(&"load_run", 1):
		return "the save on day 4 didn't load"
	for day in 3:
		game.call(&"start_day")
		eggs.append(game.call(&"eggs"))
	return "" if eggs == straight else "a week saved and loaded on day 4 laid other eggs:\n%s\n%s" % [straight, eggs]


func test_s18_keyboard_digits_and_length() -> Variant:
	var keyboard := (load(KEYBOARD_SCENE) as PackedScene).instantiate() as Control
	add_child(keyboard)
	await get_tree().process_frame
	keyboard.call(&"open", "Type a seed", "", true, 12)
	var digit_key := _key(keyboard, "7")
	var digits_shown := digit_key != null and digit_key.is_visible_in_tree()
	for i in 14:
		keyboard.call(&"_type", "7" if i % 2 == 0 else "A")
	var seed_text: String = keyboard.get(&"text")
	keyboard.call(&"open", "Name this save", "", false)
	var digits_hidden := digit_key != null and not digit_key.is_visible_in_tree()
	var press := InputEventKey.new()
	press.keycode = KEY_1
	press.unicode = "1".unicode_at(0)
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	for i in 12:
		keyboard.call(&"_type", "B")
	var name_text: String = keyboard.get(&"text")
	_close(keyboard)
	if not digits_shown:
		return "open() with digits should show a row of digit keys, 7 among them"
	if seed_text.length() != 12:
		return "a seed should stop at 12 characters, not %d (\"%s\")" % [seed_text.length(), seed_text]
	if not digits_hidden:
		return "a name's keyboard should hide the digit row"
	return "" if name_text == "BBBBBBBBBB" else "a name should take letters only, up to 10, not \"%s\"" % name_text


# New Game asks for the seed; Done opens the farm, whose pause menu shows it.
func test_s18_new_week_asks_for_the_seed() -> Variant:
	_new_week()
	var week := (load(NEW_WEEK_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(week)
	get_tree().current_scene = week
	await get_tree().process_frame
	var keyboard := week.get_node("Keyboard") as Control
	var asked := keyboard.visible and _key(keyboard, "1") != null and _key(keyboard, "1").is_visible_in_tree()
	for letter in "MEADOW 42":
		keyboard.call(&"_type", letter)
	await _press(&"text_done")
	await get_tree().create_timer(0.3).timeout
	var farm := get_tree().current_scene
	var opened := farm.scene_file_path if farm != null else "nothing"
	var footer := ""
	if opened == FARM_SCENE:
		var pause := farm.get_node("PauseMenu")
		pause.call(&"open")
		footer = (pause.get_node("Dim/Panel/Menu/Footer") as Label).text
		pause.call(&"close")
	var shown: String = _game().call(&"seed_text")
	_close(farm)
	if is_instance_valid(week):
		_close(week)
	if not asked:
		return "a new week should open the keyboard with its row of digits"
	if opened != FARM_SCENE:
		return "Done on the seed should open the farm, not %s" % opened
	if shown != "MEADOW 42":
		return "the seed typed was MEADOW 42, Game keeps \"%s\"" % shown
	return "" if footer == "Seed: MEADOW 42" else "the pause menu should show \"Seed: MEADOW 42\", not \"%s\"" % footer


# Continue has its seed already: straight on to the farm.
func test_s18_continue_skips_the_question() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "1234")
	var week := (load(NEW_WEEK_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(week)
	get_tree().current_scene = week
	await get_tree().process_frame
	await get_tree().process_frame
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(week):
		_close(week)
	return "" if opened == FARM_SCENE else "a week with a seed should go straight to the farm, not %s" % opened


# Step 19: the farm laid out by the seed -------------------------------------

# The hand-written shuffle repeats with its seed and leaves the global
# generator alone.
func test_s19_shuffle_repeats_with_its_seed() -> Variant:
	var orders: Array = []
	seed(19)
	var before := randf()
	seed(19)
	for seed_number: int in [7, 7, 8]:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_number
		var items: Array = range(10)
		_game().call(&"shuffle", items, rng)
		orders.append(items)
	var after := randf()
	if orders[0] != orders[1]:
		return "two shuffles with the seed 7 gave %s and %s" % [orders[0], orders[1]]
	if orders[0] == orders[2] or orders[0] == range(10):
		return "the shuffles with seeds 7 and 8 should differ, and differ from the order they started in"
	var sorted: Array = orders[0].duplicate()
	sorted.sort()
	if sorted != range(10):
		return "a shuffle lost or doubled an item: %s" % orders[0]
	return "" if is_equal_approx(before, after) else "the shuffle drew from the global generator"


# Over 1000 seeds: the farmhouse always beside the lane, never two places on
# one lot.
func test_s19_deal_rules() -> Variant:
	var outside := load(OUTSIDE_SCRIPT) as GDScript
	var counts := [0, 0, 0, 0]
	for seed_number in 1000:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_number
		var farm: Array = outside.call(&"deal", 6, 8, 4, rng)
		var village: Array = outside.call(&"deal", 3, 4, 0, rng)
		for dealt: Array in [farm, village]:
			var seen := {}
			for lot: int in dealt:
				seen[lot] = true
			if seen.size() != dealt.size() or dealt.max() >= (8 if dealt == farm else 4) or dealt.min() < 0:
				return "seed %d dealt the lots %s" % [seed_number, dealt]
		if farm[0] >= 4:
			return "seed %d put the farmhouse on lot %d, not beside the lane" % [seed_number, farm[0] + 1]
		counts[farm[0]] += 1
	return "" if counts.min() > 150 else "the farmhouse should get each lane lot about as often: %s" % [counts]


# One seed, one layout, whenever the outside is built; another seed moves
# the places. The farmhouse stands on a lane lot.
func test_s19_same_seed_same_farm() -> Variant:
	var first := await _layout("MEADOW")
	var again := await _layout("Meadow")
	if first != again:
		return "the seed MEADOW laid the farm out twice differently:
%s
%s" % [first, again]
	var others := 0
	for seed_text: String in ["BARLEY", "1", "2", "OATS"]:
		if await _layout(seed_text) != first:
			others += 1
	if others < 3:
		return "other seeds should lay the farm out differently"
	var farmhouse: Vector2 = first["Farmhouse"]
	return "" if farmhouse.y == 128 else "the farmhouse should be on a lot beside the lane (y 128), not at %s" % farmhouse


# Every door has a dirt path down to the lane or the street.
func test_s19_paths_from_the_doors() -> Variant:
	for seed_text: String in ["MEADOW", "BARLEY", "7", "1234"]:
		_new_week()
		_game().call(&"set_seed_text", seed_text)
		var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate() as Node2D
		add_child(outside)
		var ground := outside.get_node("Ground") as TileMapLayer
		var err := ""
		var doors := outside.find_children("*", "Door", true, false)
		if doors.is_empty():
			err = "the outside has no doors"
		for door: Node2D in doors:
			var cell := ground.local_to_map(ground.to_local(door.global_position))
			var steps := 0
			while err == "" and steps < 3:
				var data := ground.get_cell_tile_data(cell + Vector2i(0, steps))
				if data == null or data.terrain_set != 0 or data.terrain != 0:
					err = "seed %s: no path below %s's door at %s" % [seed_text, door.get_parent().name, cell + Vector2i(0, steps)]
				steps += 1
		outside.free()
		if err != "":
			return err
	return ""


# The save keeps the layout's version; a week saved with another one is
# refused with a message, back on the title.
func test_s19_old_layout_refused() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "1234")
	var state: Dictionary = _saves().get(&"state")
	if int(state.get("layout_version", -1)) != 1:
		return "a new week should keep \"layout_version\": 1 in its save"
	state["layout_version"] = 0
	var week := (load(NEW_WEEK_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(week)
	get_tree().current_scene = week
	for i in 3:
		await get_tree().process_frame
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(week):
		_close(week)
	return "" if opened == TITLE_SCENE else "a save with another layout_version should go back to the title, not open %s" % opened


# Step 20: a wood grown from the seed ------------------------------------------

## The wood's area, its gate and the lane's cells in it, as on the map.
const WOOD := Rect2i(42, 0, 22, 48)
const WOOD_GATE := Vector2i(42, 16)
const WOOD_LANE: Array[Vector2i] = [Vector2i(42, 16), Vector2i(43, 16), Vector2i(44, 16), Vector2i(45, 16)]


func test_s20_wood_repeats_with_the_seed() -> Variant:
	var first := _wood(1234)
	var again := _wood(1234)
	var other := _wood(1235)
	if first["trees"] != again["trees"]:
		return "the seed 1234 grew two different woods"
	return "" if first["trees"] != other["trees"] else "the seeds 1234 and 1235 grew the same wood"


# Over 1000 seeds, every open cell of the wood can be walked to from the
# gate, and the trees cover a fair part of it.
func test_s20_every_clearing_reachable() -> Variant:
	for seed_number in 1000:
		var wood := _wood(seed_number * 7919)
		var trees := {}
		for cell: Vector2i in wood["trees"]:
			trees[cell] = true
		if trees.size() * 5 < WOOD.get_area() or trees.size() * 5 > WOOD.get_area() * 4:
			return "seed %d grew %d trees in %d cells" % [seed_number * 7919, trees.size(), WOOD.get_area()]
		for cell: Vector2i in WOOD_LANE:
			if trees.has(cell):
				return "seed %d grew a tree on the lane at %s" % [seed_number * 7919, cell]
		# A flood fill of our own, from the gate.
		var reached := {WOOD_GATE: true}
		var waiting: Array[Vector2i] = [WOOD_GATE]
		while not waiting.is_empty():
			var cell: Vector2i = waiting.pop_back()
			for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var next := cell + side
				if WOOD.has_point(next) and not trees.has(next) and not reached.has(next):
					reached[next] = true
					waiting.append(next)
		if reached.size() + trees.size() != WOOD.get_area():
			return "seed %d left %d open cells that can't be reached" % [
					seed_number * 7919, WOOD.get_area() - reached.size() - trees.size()]
		if (wood["clearings"] as Array).size() != reached.size():
			return "seed %d: grow_wood's clearings should be the %d cells that can be reached" % [seed_number * 7919, reached.size()]
	return ""


# Noise grows clumps: most trees have trees on three or four sides. Trees
# rolled one by one, half the time, would have that only a third of the time.
func test_s20_trees_grow_in_clumps() -> Variant:
	var trees := {}
	for cell: Vector2i in _wood(42)["trees"]:
		trees[cell] = true
	var crowded := 0
	for cell: Vector2i in trees:
		var sides := 0
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if trees.has(cell + side) or not WOOD.has_point(cell + side):
				sides += 1
		if sides >= 3:
			crowded += 1
	return "" if crowded > trees.size() * 0.6 else "only %d of %d trees have trees on three sides: the wood is speckled" % [crowded, trees.size()]


# The outside plants the seed's wood on Decor, and keeps its clearings; a
# week without a seed keeps the wood painted by hand.
func test_s20_wood_on_the_map() -> Variant:
	_new_week()
	var hand := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	add_child(hand)
	var hand_trees := _wood_cells(hand)
	hand.free()
	_game().call(&"set_seed_text", "MEADOW")
	var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	add_child(outside)
	var planted := _wood_cells(outside)
	var clearings: Array = outside.get(&"clearings")
	outside.free()
	var grown: Array = _wood(int(_game().call(&"run_seed")))["trees"]
	planted.sort()
	grown.sort()
	if hand_trees.is_empty():
		return "a week without a seed should keep the wood painted by hand"
	if planted != grown:
		return "the wood on Decor (%d trees) should be grow_wood's for the seed (%d)" % [planted.size(), grown.size()]
	return "" if clearings.size() > 50 else "the outside should keep the wood's clearings, not %d cells" % clearings.size()


# Step 21: a seed for every day ------------------------------------------------

# The same seed puts out the same forage on day 3, whatever was picked up
# the day before; day 4 has other forage, and so does another seed.
func test_s21_same_forage_whatever_happened() -> Variant:
	var quiet := _forage_on("MEADOW", 3, false)
	var busy := _forage_on("MEADOW", 3, true)
	var next_day := _forage_on("MEADOW", 4, false)
	var other := _forage_on("BARLEY", 3, false)
	if quiet.size() < 8 or quiet.size() > 12:
		return "a morning should put out 8 to 12 forage items, not %d" % quiet.size()
	if quiet != busy:
		return "day 3's forage changed because things were picked up on day 2:
%s
%s" % [quiet, busy]
	var spots := {}
	for found: Array in quiet:
		spots[found[1]] = true
	if spots.size() != quiet.size():
		return "two forage items lie on one cell: %s" % [quiet]
	return "" if quiet != next_day and quiet != other else "day 4, and the seed BARLEY, should put out other forage"


# Picking up an item gives it and keeps it gone for the day, through a save;
# the next morning brings a full set again.
func test_s21_picked_forage_stays_picked() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	add_child(outside)
	var forage := outside.get_node("Forage")
	var count := forage.get_child_count()
	var first := forage.get_child(0)
	# An id until step 22, an ItemData from then on.
	var picked: Variant = first.get(&"item")
	var item: String = picked if picked is String else (picked as Resource).get(&"id")
	first.call(&"_on_reach_used")
	var gained: int = _game().call(&"count", item)
	outside.free()
	if _saves().call(&"save_run") != OK or not _saves().call(&"load_run", 1):
		return "the save didn't write and load"
	outside = (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	add_child(outside)
	var left := outside.get_node("Forage").get_child_count()
	outside.free()
	_game().call(&"start_day")
	outside = (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	add_child(outside)
	var tomorrow := outside.get_node("Forage").get_child_count()
	outside.free()
	if gained != 1:
		return "picking up the %s should put one in the bag, not %d" % [item, gained]
	if left != count - 1:
		return "after a save, %d of the %d forage items should be left, not %d" % [count - 1, count, left]
	return "" if tomorrow >= 8 else "the next morning should put out a full set, not %d" % tomorrow


# The eggs come from the day's own stream: picking forage changes nothing.
func test_s21_eggs_from_the_day() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	_game().call(&"start_day")
	var first: Dictionary = _game().call(&"eggs")
	var rng: RandomNumberGenerator = _game().call(&"rng_for", 2, "eggs")
	var expected := {}
	for hen in 3:
		if rng.randf() < 0.5:
			expected[str(hen)] = [rng.randf(), rng.randf()]
	return "" if first == expected else "day 2's eggs should come from rng_for(2, \"eggs\"): %s, not %s" % [expected, first]


const FORAGE_TABLES := "res://data/loot/forage_%s.tres"


# Over 10 000 rolls of the summer table, each item comes up about as often
# as its share of the weights: 12, 8, 4 and 1 of 25.
func test_s22_weights_over_many_draws() -> Variant:
	var table: Resource = load(FORAGE_TABLES % "summer")
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	var seen := {}
	for draw in 10000:
		var drawn: Dictionary = table.call(&"roll", rng)
		var id: String = (drawn["item"] as Resource).get(&"id")
		seen[id] = int(seen.get(id, 0)) + 1
	var expected := {"blackberry": 48.0, "chamomile": 32.0, "honeycomb": 16.0, "golden_acorn": 4.0}
	for id: String in expected:
		var share := int(seen.get(id, 0)) / 100.0
		if absf(share - float(expected[id])) > 1.5:
			return "%s came up in %.1f %% of 10 000 rolls, not about %.0f %%" % [id, share, expected[id]]
	return ""


# A line with weight 0 never comes up, and a table that can give nothing
# says so with an empty roll instead of an error.
func test_s22_zero_weight_never_drawn() -> Variant:
	var table := _table({"blackberry": 1.0, "golden_acorn": 0.0})
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for draw in 10000:
		var drawn: Dictionary = table.call(&"roll", rng)
		if (drawn["item"] as Resource).get(&"id") == "golden_acorn":
			return "a line with weight 0 came up"
	var empty := _table({"blackberry": 0.0})
	var none: Dictionary = empty.call(&"roll", rng)
	return "" if none.is_empty() else "a table whose weights are all 0 should roll {}, not %s" % none


# The Inspector's Chance group: one read-only line per entry that is never
# saved, which follows a weight as soon as it changes.
func test_s22_chances_in_the_inspector() -> Variant:
	var table := _table({"blackberry": 3.0, "golden_acorn": 1.0})
	var line := {}
	for property in table.get_property_list():
		if property["name"] == "chance_golden_acorn":
			line = property
	if line.is_empty():
		return "the table should list a chance_golden_acorn property for the Inspector"
	if not int(line["usage"]) & PROPERTY_USAGE_READ_ONLY or int(line["usage"]) & PROPERTY_USAGE_STORAGE:
		return "the chance lines should be read-only and not saved"
	if table.get(&"chance_golden_acorn") != "25.0 %":
		return "golden acorn at 1 of 4 should show 25.0 %%, not %s" % table.get(&"chance_golden_acorn")
	var changes := [0]
	table.changed.connect(func() -> void: changes[0] += 1)
	var entries: Array = table.get(&"entries")
	(entries[0] as Resource).set(&"weight", 9.0)
	if changes[0] == 0:
		return "changing a line's weight should tell the table (changed)"
	return "" if table.get(&"chance_golden_acorn") == "10.0 %" else "after the change it should show 10.0 %%, not %s" % table.get(&"chance_golden_acorn")


# One forage table per season: three of the season's items and the golden
# acorn at weight 1, each with an id, a name and an icon on items.png.
func test_s22_a_table_per_season() -> Variant:
	var commons := {}
	for season in ["spring", "summer", "autumn", "winter"]:
		var table: Resource = load(FORAGE_TABLES % season)
		var entries: Array = table.get(&"entries")
		if entries.size() != 4:
			return "the %s table should have 4 lines, not %d" % [season, entries.size()]
		for entry: Resource in entries:
			var item: Resource = entry.get(&"item")
			var id: String = item.get(&"id")
			var icon := item.get(&"icon") as AtlasTexture
			if item.get(&"display_name") == "" or icon == null or icon.region.size != Vector2(16, 16):
				return "%s in the %s table needs a name and a 16 x 16 icon" % [id, season]
			if item.resource_path != "res://data/items/%s.tres" % id:
				return "%s should be saved as data/items/%s.tres" % [id, id]
			if id == "golden_acorn":
				if float(entry.get(&"weight")) != 1.0:
					return "the golden acorn should have weight 1"
			elif commons.has(id):
				return "%s is in two seasons' tables" % id
			else:
				commons[id] = season
	return "" if commons.size() == 12 else "the seasons should have 12 items between them, not %d" % commons.size()


# The forage on the map comes from the season's table (summer's until step
# 26), and the bag shows any item with an ItemData, the golden acorn too.
func test_s22_forage_and_bag_from_the_items() -> Variant:
	_game().call(&"set_seed_text", "MEADOW")
	var season := "summer"
	if _game().has_method(&"season"):
		season = _game().call(&"season")
	var allowed := []
	for entry: Resource in (load(FORAGE_TABLES % season) as Resource).get(&"entries"):
		allowed.append((entry.get(&"item") as Resource).get(&"id"))
	var acorns := 0
	for day in range(1, 8):
		for pair: Array in _forage_on("MEADOW", day, false):
			var id: String = (pair[0] as Resource).get(&"id")
			if id not in allowed:
				return "%s isn't in the %s table" % [id, season]
			if id == "golden_acorn":
				acorns += 1
	if acorns == 0:
		return "a week of MEADOW should put out a golden acorn somewhere"
	_new_week()
	var farm := (load(FARM_SCENE) as PackedScene).instantiate()
	add_child(farm)
	get_node("/root/Events").emit_signal(&"item_gained", "golden_acorn", 1)
	var icon := farm.get_node_or_null("HUD/Bag/Row/golden_acorn") as TextureRect
	var seeds_in_bag := farm.get_node_or_null("HUD/Bag/Row/seeds_turnip") != null
	var shown := icon != null and icon.texture != null
	farm.free()
	if seeds_in_bag:
		return "the seeds have no ItemData, so the bag shouldn't show them"
	return "" if shown else "the bag should show the golden acorn's icon"


const NEIGHBOUR_HOUSE := "res://scenes/places/neighbour_house.tscn"
const NEIGHBOUR_INSIDE := "res://scenes/maps/neighbour_inside.tscn"
const GIFTS := "res://data/loot/gifts.tres"


# The neighbour's door keeps their hours, 09:00 to 17:00, and leads into
# their room, whose door leads back out to it.
func test_s23_door_keeps_hours() -> Variant:
	var house := (load(NEIGHBOUR_HOUSE) as PackedScene).instantiate()
	var door := house.get_node("Door")
	var open_at := []
	for minute: int in [8 * 60 + 59, 9 * 60, 16 * 60 + 59, 17 * 60]:
		open_at.append(door.call(&"is_open", float(minute)))
	var to_map: String = door.get(&"to_map")
	house.free()
	if open_at != [false, true, true, false]:
		return "the neighbour's door should open at 09:00 and shut at 17:00, not %s" % [open_at]
	var room := (load(NEIGHBOUR_INSIDE) as PackedScene).instantiate()
	var back := room.get_node("Door")
	var leads_back: bool = back.get(&"to_map") == "outside" and back.get(&"to_door") == &"neighbour"
	var home := room.get_node_or_null("Neighbour") != null
	room.free()
	if to_map != "neighbour_inside" or not leads_back:
		return "the neighbour's door should lead to neighbour_inside, and its Door back to the door \"neighbour\""
	return "" if home else "neighbour_inside should have the Neighbour in it"


# The gift comes from the day's own stream: the same at 09:30 and 16:30.
func test_s23_same_gift_any_hour() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	_game().call(&"set_minute", 9.5 * 60)
	var early: Dictionary = _game().call(&"todays_gift")
	_game().call(&"set_minute", 16.5 * 60)
	var late: Dictionary = _game().call(&"todays_gift")
	var rng: RandomNumberGenerator = _game().call(&"rng_for", 1, "gift")
	var expected: Dictionary = (load(GIFTS) as Resource).call(&"roll", rng)
	if early != late:
		return "the gift at 16:30 should be the one at 09:30"
	return "" if early == expected else "day 1's gift should be rolled with rng_for(1, \"gift\")"


# One gift a day: a second visit gives nothing, a save remembers it, and
# the next morning there is another.
func test_s23_one_gift_a_day() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var first: Dictionary = _game().call(&"take_gift")
	var id: String = (first["item"] as Resource).get(&"id")
	var got: int = _game().call(&"count", id)
	var second: Dictionary = _game().call(&"take_gift")
	if got != int(first["count"]) or not second.is_empty():
		return "the first visit should give %d %s and the second nothing" % [first["count"], id]
	if _saves().call(&"save_run") != OK or not _saves().call(&"load_run", 1):
		return "the save didn't write and load"
	if not _game().call(&"gift_taken"):
		return "after a save, today's gift should still be given"
	_game().call(&"start_day")
	var tomorrow: Dictionary = _game().call(&"take_gift")
	return "" if not tomorrow.is_empty() else "the next day should bring another gift"


# Interact by the neighbour puts the gift in the bag, once.
func test_s23_neighbour_gives() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var gift: Dictionary = _game().call(&"todays_gift")
	var id: String = (gift["item"] as Resource).get(&"id")
	var before: int = _game().call(&"count", id)
	var room := (load(NEIGHBOUR_INSIDE) as PackedScene).instantiate()
	add_child(room)
	var neighbour := room.get_node("Neighbour")
	neighbour.call(&"_on_reach_used")
	var after: int = _game().call(&"count", id)
	neighbour.call(&"_on_reach_used")
	var again: int = _game().call(&"count", id)
	room.free()
	if after != before + int(gift["count"]):
		return "talking to the neighbour should give %d %s, not %d" % [gift["count"], id, after - before]
	return "" if again == after else "a second talk the same day should give nothing"


# The gift table gives only its own items, each as many as its line allows.
func test_s23_gift_table() -> Variant:
	var table: Resource = load(GIFTS)
	var lines := {}
	for entry: Resource in table.get(&"entries"):
		lines[(entry.get(&"item") as Resource).get(&"id")] = [entry.get(&"least"), entry.get(&"most")]
	if lines.keys() != ["egg", "turnip", "bean", "pumpkin", "golden_acorn"]:
		return "the gift table should hold egg, turnip, bean, pumpkin and golden_acorn, not %s" % [lines.keys()]
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for draw in 1000:
		var drawn: Dictionary = table.call(&"roll", rng)
		var id: String = (drawn["item"] as Resource).get(&"id")
		var count: int = drawn["count"]
		if count < int(lines[id][0]) or count > int(lines[id][1]):
			return "%d %s is outside its line's %d to %d" % [count, id, lines[id][0], lines[id][1]]
	return ""


const WOODEN_CHEST := "res://data/loot/wooden_chest.tres"
const IRON_CHEST := "res://data/loot/iron_chest.tres"


# Each morning brings one to three chests on the week's eight spots, never
# two on one spot and never on forage, the same for the same seed.
func test_s24_chests_each_morning() -> Variant:
	var first := _chests_on("MEADOW", 1)
	for day in range(1, 8):
		var chests := _chests_on("MEADOW", day)
		if chests["chests"].size() < 1 or chests["chests"].size() > 3:
			return "day %d should have 1 to 3 chests, not %d" % [day, chests["chests"].size()]
		var cells := {}
		for chest: Array in chests["chests"]:
			var cell: Vector2i = chest[2]
			if cells.has(cell) or cell not in chests["spots"] or cell in chests["forage"]:
				return "day %d: a chest at %s is on a used cell or off the week's spots" % [day, cell]
			cells[cell] = true
		if chests["spots"].size() != 8 or chests["spots"] != first["spots"]:
			return "the week should keep the same eight chest spots"
	return "" if _chests_on("MEADOW", 3) == _chests_on("MEADOW", 3) else "the same seed and day should give the same chests"


# What a chest holds comes from its own stream: opening the chests in
# another order gives each the same contents.
func test_s24_any_order() -> Variant:
	var spots := [0, 3, 5]
	var forward := _open_chests("MEADOW", spots)
	var reversed := spots.duplicate()
	reversed.reverse()
	var backward := _open_chests("MEADOW", reversed)
	for spot: int in spots:
		if forward[spot] != backward[spot]:
			return "chest %d gave %s one way and %s the other" % [spot, forward[spot], backward[spot]]
	return ""


# A chest opens once: a second try gives nothing, the save remembers it,
# and the next morning's chests are closed again.
func test_s24_opened_stays_open() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var found: Dictionary = _game().call(&"open_chest", 2, true)
	var again: Dictionary = _game().call(&"open_chest", 2, true)
	if found.is_empty() or not again.is_empty():
		return "a chest should give once, then nothing"
	if _saves().call(&"save_run") != OK or not _saves().call(&"load_run", 1):
		return "the save didn't write and load"
	if not _game().call(&"chest_opened", 2):
		return "after a save, the opened chest should still be open"
	_game().call(&"start_day")
	return "" if not _game().call(&"chest_opened", 2) else "the next morning's chest on spot 2 should be closed"


# The chests' tables: seeds, common forage and an old coin in wood; amber,
# the golden acorn and pumpkin seeds in iron.
func test_s24_chest_tables() -> Variant:
	var wanted := {WOODEN_CHEST: ["seeds_turnip", "seeds_bean", "blackberry", "chamomile", "old_coin"],
			IRON_CHEST: ["amber", "seeds_pumpkin", "golden_acorn"]}
	for path: String in wanted:
		var ids := []
		for entry: Resource in (load(path) as Resource).get(&"entries"):
			var item: Resource = entry.get(&"item")
			if item.get(&"icon") == null:
				return "%s in %s needs an icon" % [item.get(&"id"), path]
			ids.append(item.get(&"id"))
		if ids != wanted[path]:
			return "%s should hold %s, not %s" % [path, wanted[path], ids]
	return ""


# Seeds from a chest go to the tool bar's count, not the bag; amber goes
# in the bag.
func test_s24_seeds_stay_off_the_bag() -> Variant:
	_new_week()
	var farm := (load(FARM_SCENE) as PackedScene).instantiate()
	add_child(farm)
	get_node("/root/Events").emit_signal(&"item_gained", "seeds_bean", 2)
	get_node("/root/Events").emit_signal(&"item_gained", "amber", 1)
	var seeds_in_bag := farm.get_node_or_null("HUD/Bag/Row/seeds_bean") != null
	var amber_in_bag := farm.get_node_or_null("HUD/Bag/Row/amber") != null
	var count := farm.get_node_or_null("HUD/Tools/seeds_bean/Count") as Label
	var shown := count.text if count != null else ""
	farm.free()
	if seeds_in_bag or not amber_in_bag:
		return "the bag should show the amber but not the bean seeds"
	return "" if shown == "6" else "the tool bar should count 6 bean seeds, not %s" % shown


const WEATHER_TABLES := "res://data/loot/weather_%s.tres"
const FORECAST_BOARD := "res://scenes/places/forecast_board.tscn"


# A weather table per season: sun, cloud and rain, with snow for rain in
# winter.
func test_s25_weather_tables() -> Variant:
	for season in ["spring", "summer", "autumn", "winter"]:
		var ids := []
		for entry: Resource in (load(WEATHER_TABLES % season) as Resource).get(&"entries"):
			var kind: Resource = entry.get(&"item")
			if kind.get(&"icon") == null or kind.get(&"display_name") == "":
				return "%s in the %s table needs a name and an icon" % [kind.get(&"id"), season]
			ids.append(kind.get(&"id"))
		var wet := "snow" if season == "winter" else "rain"
		if ids != ["sun", "cloud", wet]:
			return "the %s table should be sun, cloud and %s, not %s" % [season, wet, ids]
	return ""


# Tomorrow's weather is known today, the same whatever happens, and the
# forecast board shows it.
func test_s25_forecast_is_tomorrow() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var forecast: String = _game().call(&"weather", 2)
	var board := (load(FORECAST_BOARD) as PackedScene).instantiate()
	add_child(board)
	var shown := (board.get_node("Picture/Forecast") as Sprite2D).region_rect
	board.free()
	var kind: Resource = _game().call(&"weather_kind", 2)
	if shown != (kind.get(&"icon") as AtlasTexture).region:
		return "the board should show tomorrow's weather, %s" % forecast
	for i in 50:
		randi()
	_game().call(&"start_day")
	var today: String = _game().call(&"weather")
	return "" if today == forecast else "day 2 should be %s, as forecast, not %s" % [forecast, today]


# A rainy morning waters every tilled cell, so the crops grow that night.
func test_s25_rain_waters_crops() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var rainy := _first_day_of("MEADOW", "rain")
	if rainy < 0:
		return "MEADOW should have a rainy day in its first 60"
	while int(_game().call(&"day")) < rainy - 1:
		_game().call(&"start_day")
	var cell := Vector2i(4, 2)
	_game().call(&"till", cell)
	_game().call(&"plant", cell, "turnip")
	_game().call(&"start_day")
	if not _game().call(&"is_wet", cell):
		return "the rain on day %d should water the turnip" % rainy
	_game().call(&"start_day")
	return "" if int(_game().call(&"crop_stage", cell)) == 1 else "the rained-on turnip should grow a stage that night"


# Rain falls over the screen outside, not inside a building, and not on a
# dry day; the HUD shows the day's weather.
func test_s25_rain_outside_only() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var rainy := _first_day_of("MEADOW", "rain")
	while int(_game().call(&"day")) < rainy:
		_game().call(&"start_day")
	var farm := (load(FARM_SCENE) as PackedScene).instantiate()
	add_child(farm)
	var weather := farm.get_node("Weather") as Node2D
	var outside := weather.visible
	var icon := (farm.get_node("HUD/Week/Row/Weather") as TextureRect).texture as AtlasTexture
	var kind: Resource = _game().call(&"weather_kind", rainy)
	var right_icon := icon != null and icon.region == (kind.get(&"icon") as AtlasTexture).region
	(farm.get(&"map") as Node).free()
	farm.call(&"_show_map", "farmhouse_inside")
	var inside := weather.visible
	farm.free()
	if not outside or inside:
		return "the rain should fall outside (%s) and not inside (%s)" % [outside, inside]
	if not right_icon:
		return "the HUD should show the day's weather"
	var sunny := _first_day_of("MEADOW", "sun")
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	while int(_game().call(&"day")) < sunny:
		_game().call(&"start_day")
	farm = (load(FARM_SCENE) as PackedScene).instantiate()
	add_child(farm)
	var dry := not (farm.get_node("Weather") as Node2D).visible
	farm.free()
	return "" if dry else "no rain should fall on a sunny day"


const FAIR_TABLES := "res://data/loot/fair_%s.tres"
const SEASONS := ["spring", "summer", "autumn", "winter"]


# The seed picks the season: the same every time for one seed, summer in a
# week without one, and each season for about a quarter of 1000 seeds.
func test_s26_season_from_the_seed() -> Variant:
	_new_week()
	var unseeded: String = _game().call(&"season")
	var seen := {}
	for number in 1000:
		_game().call(&"set_seed_text", str(number))
		var season: String = _game().call(&"season")
		if _game().call(&"season") != season:
			return "one seed should always give the same season"
		seen[season] = int(seen.get(season, 0)) + 1
	if unseeded != "summer":
		return "a week without a seed should be summer, not %s" % unseeded
	for season: String in SEASONS:
		if int(seen.get(season, 0)) < 200 or int(seen.get(season, 0)) > 300:
			return "%s came up for %d of 1000 seeds, not about 250" % [season, seen.get(season, 0)]
	return ""


# The TileSet wears the week's season: its three sheets are that season's,
# the field's soil shares the TileSet, and a week without a seed puts
# summer's back.
func test_s26_tiles_wear_the_season() -> Variant:
	var winter := _seed_of("winter")
	var worn := []
	var shared := true
	for seed_text: String in [winter, ""]:
		_new_week()
		if seed_text != "":
			_game().call(&"set_seed_text", seed_text)
		var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
		add_child(outside)
		var tiles := (outside.get_node("Ground") as TileMapLayer).tile_set
		var sheets := []
		for source_id in 3:
			sheets.append((tiles.get_source(source_id) as TileSetAtlasSource).texture.resource_path.get_file())
		worn.append(sheets)
		var earth := outside.find_child("Earth", true, false) as TileMapLayer
		shared = shared and earth != null and earth.tile_set == tiles
		outside.free()
	var want := [["tiles_ground_winter.png", "tiles_walls_winter.png", "tiles_trees_winter.png"],
			["tiles_ground_summer.png", "tiles_walls_summer.png", "tiles_trees_summer.png"]]
	if not shared:
		return "the field's soil should be on the outside's TileSet"
	return "" if worn == want else "the sheets should be %s, not %s" % [want, worn]


# The forage and the weather come from the season's tables: a winter week
# has winter's forage and snow, never rain, and so on for each season.
func test_s26_tables_follow_the_season() -> Variant:
	for season: String in SEASONS:
		_new_week()
		_game().call(&"set_seed_text", _seed_of(season))
		var forage_ids := _ids(FORAGE_TABLES % season)
		var weather_ids := _ids(WEATHER_TABLES % season)
		for day in range(1, 31):
			for found: Dictionary in _game().call(&"forage_on", day):
				var id: String = (found["item"] as Resource).get(&"id")
				if id not in forage_ids:
					return "%s turned up in a %s week" % [id, season]
			var weather: String = _game().call(&"weather", day)
			if weather not in weather_ids:
				return "%s fell in a %s week" % [weather, season]
	return ""


# draw() never gives a line twice and never one of weight 0, stops when no
# line is left, and each pick follows the weights of the lines still left:
# after blackberry (6 of 10), honeycomb is 1 of the 4 left.
func test_s26_draw_without_repeats() -> Variant:
	var table := _table({"blackberry": 6.0, "chamomile": 3.0, "honeycomb": 1.0, "golden_acorn": 0.0})
	var rng := RandomNumberGenerator.new()
	rng.seed = 26
	var firsts := {}
	var after_blackberry := 0
	var honeycomb_second := 0
	for i in 10000:
		var ids := []
		for line: Dictionary in table.call(&"draw", rng, 5):
			ids.append((line["item"] as Resource).get(&"id"))
		if ids.size() != 3 or "golden_acorn" in ids or ids.count(ids[0]) > 1 or ids.count(ids[1]) > 1:
			return "drawing 5 should give the three lines with a weight, once each, not %s" % [ids]
		firsts[ids[0]] = int(firsts.get(ids[0], 0)) + 1
		if ids[0] == "blackberry":
			after_blackberry += 1
			if ids[1] == "honeycomb":
				honeycomb_second += 1
	var expected := {"blackberry": 60.0, "chamomile": 30.0, "honeycomb": 10.0}
	for id: String in expected:
		var share := int(firsts.get(id, 0)) / 100.0
		if absf(share - float(expected[id])) > 1.5:
			return "%s came first in %.1f %% of draws, not about %.0f %%" % [id, share, expected[id]]
	var second := 100.0 * honeycomb_second / after_blackberry
	return "" if absf(second - 25.0) < 2.0 else "after blackberry, honeycomb came next %.1f %% of the time, not about 25 %%" % second


# Over 1000 seeds the fair's list holds five items, none twice: two crops
# and three of the season's things, at least one of them forage, each in
# its table's counts.
func test_s26_fair_lists() -> Variant:
	var crops := _counts(FAIR_TABLES % "crops")
	for number in 1000:
		_game().call(&"set_seed_text", str(number))
		var season: String = _game().call(&"season")
		var own := _counts(FAIR_TABLES % season)
		var list: Dictionary = _game().call(&"fair_list")
		var crop_count := 0
		var forage := 0
		for id: String in list:
			var counts: Array = crops.get(id, own.get(id, []))
			if counts.is_empty():
				return "%s isn't on the crops' or the %s fair table" % [id, season]
			if int(list[id]) < int(counts[0]) or int(list[id]) > int(counts[1]):
				return "the list wants %d %s, outside its table's %d to %d" % [list[id], id, counts[0], counts[1]]
			if crops.has(id):
				crop_count += 1
			elif id != "egg":
				forage += 1
		if list.size() != 5 or crop_count != 2 or forage < 1:
			return "seed %d's list %s should be 5 items: 2 crops and at least 1 forage" % [number, list]
	return ""


# Every list the game draws, over 1000 seeds, can be finished by day 7:
# seeds enough for its crops and nights enough to grow them, and enough
# eggs and forage put out over the week's seven mornings.
func test_s26_every_list_can_be_finished() -> Variant:
	var start: Dictionary = (_game().get_script() as GDScript).get_script_constant_map()["START_ITEMS"]
	# Seeds 0 to 999, and 207015, whose list would ask for a porcini the
	# week never puts out if draw() didn't take the week's supply.
	for number: int in range(1000) + [207015]:
		_game().call(&"set_seed_text", str(number))
		var supply := {"egg": 0}
		for day in range(1, 8):
			supply["egg"] = int(supply["egg"]) + (_game().call(&"eggs_on", day) as Dictionary).size()
			for found: Dictionary in _game().call(&"forage_on", day):
				var id: String = (found["item"] as Resource).get(&"id")
				supply[id] = int(supply.get(id, 0)) + int(found["count"])
		var list: Dictionary = _game().call(&"fair_list")
		for id: String in list:
			var have := int(supply.get(id, 0))
			var crop_path := "res://data/crops/%s.tres" % id
			if ResourceLoader.exists(crop_path):
				var crop: Resource = load(crop_path)
				# Sown on day 1, a crop has six nights to grow by day 7.
				var nights := (crop.get(&"stages") as Array).size() - 1
				have = int(start.get(crop.get(&"seeds"), 0)) if nights <= 6 else 0
			if have < int(list[id]):
				return "seed %d's list wants %d %s, but the week gives %d" % [number, list[id], id, have]
	return ""


const ODDS_CHART := "res://scripts/odds_chart.gd"


# show_odds is an action with F3 and the controller's Back button, and
# Options lists it, so it can be bound again like the others.
func test_s27_show_odds_action() -> Variant:
	if not InputMap.has_action(&"show_odds"):
		return "add the show_odds action to the Input Map"
	var key := false
	var button := false
	for event in InputMap.action_get_events(&"show_odds"):
		key = key or (event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_F3)
		button = button or (event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == JOY_BUTTON_BACK)
	if not key or not button:
		return "show_odds should have F3 (physical) and Joypad Button 4 (Back)"
	var settings := get_tree().root.get_node("Settings")
	var listed: Dictionary = (settings.get_script() as GDScript).get_script_constant_map()["REMAPPABLE"]
	return "" if listed.has(&"show_odds") else "list show_odds in Settings.REMAPPABLE so Options shows it"


# show_odds opens the panel with the seed, the season and the season's
# forage chart, and closes it again.
func test_s27_odds_panel() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var farm := (load(FARM_SCENE) as PackedScene).instantiate()
	add_child(farm)
	var odds := farm.get_node("Odds") as CanvasLayer
	var hidden_at_first := not odds.visible
	await _press(&"show_odds")
	var opened := odds.visible
	var facts := (odds.get_node("Panel/Rows/Facts") as Label).text
	var chart := odds.get_node("Panel/Rows/Chart")
	var right_table: bool = chart.get(&"table") == (load(FORAGE_TABLES % _game().call(&"season")) as Resource)
	var bars := (chart.get(&"shares") as Array).size()
	await _press(&"show_odds")
	var closed := not odds.visible
	farm.free()
	if not hidden_at_first or not opened or not closed:
		return "the panel should start hidden, open on show_odds and close on it again"
	if not facts.contains("MEADOW") or not facts.contains(str(_game().call(&"season"))):
		return "the panel should name the seed and the season, not say %s" % facts
	return "" if right_table and bars == 4 else "the chart should draw the season's forage table, a bar a line"


# The chart's 10 000 draws come out within 1.5 points of each line's chance.
func test_s27_chart_matches_the_weights() -> Variant:
	var chart: Control = (load(ODDS_CHART) as GDScript).new()
	var table := _table({"blackberry": 12.0, "chamomile": 8.0, "honeycomb": 4.0, "golden_acorn": 1.0})
	chart.set(&"table", table)
	var shares: Array = chart.get(&"shares")
	chart.free()
	for index in shares.size():
		var chance: float = table.call(&"chance", index)
		if absf(float(shares[index]) - chance) > 1.5:
			return "line %d came up %.1f %% of the time, not about %.1f %%" % [index, shares[index], chance]
	return "" if shares.size() == 4 else "the chart should count every line"


# Bad-luck protection: over 1000 seeds and four weeks each, never more than
# four mornings in a row without an iron chest: the fifth morning has one
# (the first chest, when the dice gave none), the same every time it is
# asked.
func test_s27_iron_after_four_dry_days() -> Variant:
	var saved := 0
	for number in 1000:
		_game().call(&"set_seed_text", str(number))
		var dry := 0
		for day in range(1, 29):
			var chests: Array = _game().call(&"chests_on", day)
			if (_game().call(&"chests_on", day) as Array) != chests:
				return "a morning's chests should be the same every time they are asked for"
			if int(_game().call(&"days_without_iron", day)) != dry:
				return "seed %d day %d: %d mornings without iron, not %s" % [number, day, dry, _game().call(&"days_without_iron", day)]
			var iron := chests.any(func(chest: Dictionary) -> bool: return chest["iron"])
			if dry == 4:
				if not iron:
					return "seed %d day %d: after four mornings without, an iron chest should come" % [number, day]
				saved += 1
			dry = 0 if iron else dry + 1
	return "" if saved > 0 else "some week should need the protection"


# The outside puts out the chests Game.chests_on() rolls, iron or not.
func test_s27_outside_places_the_game_chests() -> Variant:
	for day in range(1, 8):
		var placed: Array = _chests_on("MEADOW", day)["chests"]
		var wanted := []
		for chest: Dictionary in _game().call(&"chests_on", day):
			wanted.append([chest["number"], chest["iron"]])
		var got := []
		for chest: Array in placed:
			got.append([chest[0], chest[1]])
		if got != wanted:
			return "day %d: the wood has chests %s, not %s" % [day, got, wanted]
	return ""


# Helpers ----------------------------------------------------------------------

# The first seed, of "1" to "199", whose week is in this season.
func _seed_of(season: String) -> String:
	for number in range(1, 200):
		_game().call(&"set_seed_text", str(number))
		if _game().call(&"season") == season:
			return str(number)
	return ""


# The item ids of a table's lines.
func _ids(path: String) -> Array:
	var ids := []
	for entry: Resource in (load(path) as Resource).get(&"entries"):
		ids.append((entry.get(&"item") as Resource).get(&"id"))
	return ids


# Each line of a table by its item's id: [least, most].
func _counts(path: String) -> Dictionary:
	var counts := {}
	for entry: Resource in (load(path) as Resource).get(&"entries"):
		counts[(entry.get(&"item") as Resource).get(&"id")] = [entry.get(&"least"), entry.get(&"most")]
	return counts


# The eggs of days 2 to 7 of a week with this seed. Between the mornings the
# global generator is drawn from `draws` times, as other code would.
func _eggs_of_a_week(seed_text: String, draws: int) -> Array:
	var game := _game()
	_new_week()
	game.call(&"set_seed_text", seed_text)
	var eggs: Array = []
	for day in 6:
		for i in draws:
			randf()
		game.call(&"start_day")
		eggs.append(game.call(&"eggs"))
	return eggs


# Where each place stands once the outside is built with this seed.
func _layout(seed_text: String) -> Dictionary:
	_new_week()
	_game().call(&"set_seed_text", seed_text)
	var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	add_child(outside)
	await get_tree().process_frame
	var layout := {}
	for place: Node2D in outside.get_node("Places").get_children():
		layout[String(place.name)] = place.position
	outside.free()
	return layout


# grow_wood() for a seed, on the map's wood with its lane.
func _wood(seed_number: int) -> Dictionary:
	var keep_open := {}
	for cell in WOOD_LANE:
		keep_open[cell] = true
	return (load(OUTSIDE_SCRIPT) as GDScript).call(&"grow_wood", seed_number, WOOD, WOOD_GATE, keep_open)


# The cells of the wood that hold something on the Decor layer.
func _wood_cells(outside: Node) -> Array:
	var cells: Array = []
	for cell: Vector2i in (outside.get_node("Decor") as TileMapLayer).get_used_cells():
		if WOOD.has_point(cell):
			cells.append(cell)
	return cells


# The forage lying out on a day of a week with this seed, as [item, cell]
# pairs in order. With busy, the day before has its forage picked up.
func _forage_on(seed_text: String, day: int, busy: bool) -> Array:
	_new_week()
	_game().call(&"set_seed_text", seed_text)
	while int(_game().call(&"day")) < day:
		if busy and int(_game().call(&"day")) == day - 1:
			var before := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
			add_child(before)
			for forage in before.get_node("Forage").get_children():
				forage.call(&"_on_reach_used")
			before.free()
		_game().call(&"start_day")
	var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	add_child(outside)
	var ground := outside.get_node("Ground") as TileMapLayer
	var found: Array = []
	for forage: Node2D in outside.get_node("Forage").get_children():
		found.append([forage.get(&"item"), ground.local_to_map(forage.position)])
	outside.free()
	return found


# The chests on a day of a week with this seed: {"spots": the week's chest
# cells, "chests": [spot, iron, cell] for each, "forage": the forage cells}.
func _chests_on(seed_text: String, day: int) -> Dictionary:
	_new_week()
	_game().call(&"set_seed_text", seed_text)
	while int(_game().call(&"day")) < day:
		_game().call(&"start_day")
	var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	add_child(outside)
	var ground := outside.get_node("Ground") as TileMapLayer
	var chests := []
	for chest: Node2D in outside.get_node("Chests").get_children():
		chests.append([chest.get(&"spot"), chest.get(&"iron"), ground.local_to_map(chest.position)])
	var forage := []
	for item: Node2D in outside.get_node("Forage").get_children():
		forage.append(ground.local_to_map(item.position))
	var spots: Array = outside.get(&"chest_spots")
	outside.free()
	return {"spots": spots, "chests": chests, "forage": forage}


# Opens day 1's chests on these spots in this order: spot to what it gave.
func _open_chests(seed_text: String, spots: Array) -> Dictionary:
	_new_week()
	_game().call(&"set_seed_text", seed_text)
	var found := {}
	for spot: int in spots:
		var got: Dictionary = _game().call(&"open_chest", spot, false)
		found[spot] = [(got["item"] as Resource).get(&"id"), got["count"]]
	return found


# The first day of the week's seed, from day 2, with this weather, or -1.
func _first_day_of(seed_text: String, kind: String) -> int:
	_game().call(&"set_seed_text", seed_text)
	for day in range(2, 61):
		if _game().call(&"weather", day) == kind:
			return day
	return -1


# A LootTable made in code: item id to weight.
func _table(weights: Dictionary) -> Resource:
	var table: Resource = (load("res://scripts/loot_table.gd") as GDScript).new()
	var entries: Array = table.get(&"entries")
	var lines := entries.duplicate()
	for id: String in weights:
		var entry: Resource = (load("res://scripts/loot_entry.gd") as GDScript).new()
		entry.set(&"item", load("res://data/items/%s.tres" % id))
		entry.set(&"weight", weights[id])
		lines.append(entry)
	table.set(&"entries", lines)
	return table


# The keyboard's key with this label, or null.
func _key(keyboard: Node, label: String) -> Button:
	for button in keyboard.find_children("*", "Button", true, false):
		if (button as Button).text == label:
			return button
	return null


func _game() -> Node:
	return get_tree().root.get_node("Game")


func _saves() -> Node:
	return get_tree().root.get_node("Saves")


func _new_week() -> void:
	_saves().call(&"new_run", 1)
	_game().set(&"running", false)


# Presses and releases an action as a key would, through the input system.
func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().process_frame
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)
	await get_tree().process_frame


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()
