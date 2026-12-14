# SPDX-License-Identifier: MIT
# Tests for Part 4 (steps 22 to 28): a run of seeded rooms.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"


# Step 22: rooms as scenes ------------------------------------------------------

const ROOM_SCENE := "res://scenes/room.tscn"
const ROOM_SCRIPT := "res://scripts/room.gd"
const ROOMS_DIR := "res://scenes/rooms"
const DOOR_SCENE := "res://scenes/door.tscn"
const BARS_SCENE := "res://scenes/bars.tscn"
## Each side's door: where it stands on the wall's inner face, the way into
## the room, and its gap's cells.
const DOORS := {
	"North": [0, Vector3(6.5, 0, 1), Vector3.BACK, [Vector3i(6, 0, 0), Vector3i(6, 1, 0)]],
	"East": [1, Vector3(12, 0, 4.5), Vector3.LEFT, [Vector3i(12, 0, 4), Vector3i(12, 1, 4)]],
	"South": [2, Vector3(6.5, 0, 8), Vector3.FORWARD, [Vector3i(6, 0, 8)]],
	"West": [3, Vector3(1, 0, 4.5), Vector3.RIGHT, [Vector3i(0, 0, 4), Vector3i(0, 1, 4)]],
}
## Each doorway's niche: the floor beyond the gap, and the walls that close
## it in so a hero can't step off the edge.
const NICHES := {
	"North": [Vector3i(6, -1, -1), [Vector3i(5, 0, -1), Vector3i(7, 0, -1), Vector3i(6, 0, -2)]],
	"East": [Vector3i(13, -1, 4), [Vector3i(13, 0, 3), Vector3i(13, 0, 5), Vector3i(14, 0, 4)]],
	"South": [Vector3i(6, -1, 9), [Vector3i(5, 0, 9), Vector3i(7, 0, 9), Vector3i(6, 0, 10)]],
	"West": [Vector3i(-1, -1, 4), [Vector3i(-1, 0, 3), Vector3i(-1, 0, 5), Vector3i(-2, 0, 4)]],
}
## The middle of a room, where step 25 puts what the room is for.
const MIDDLE := Vector3(6.5, 0, 4.5)


# A door is a scene of its own: bars, the light through the doorway, and
# where a hero coming in stands.
func test_s22_door_scene() -> Variant:
	var scene := load(DOOR_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % DOOR_SCENE
	var door := scene.instantiate() as Node3D
	var err := ""
	var bars := door.get_node_or_null("Bars")
	var entry := door.get_node_or_null("Entry") as Node3D
	if door == null or door.get_script() == null:
		err = "door.tscn's root should be a Node3D with scripts/door.gd"
	elif bars == null or bars.scene_file_path != BARS_SCENE \
			or not (bars as Node3D).position.is_equal_approx(Vector3(0, 0, -0.1)):
		err = "the door needs the bars, bars.tscn named Bars, at (0, 0, -0.1)"
	elif not door.get_node_or_null("Light") is AreaLight3D:
		err = "the door needs the doorway's AreaLight3D, named Light"
	elif entry == null or not entry.position.is_equal_approx(Vector3(0, 0, 1.5)):
		err = "the door needs a Marker3D named Entry at (0, 0, 1.5), inside the room"
	if door != null:
		door.free()
	return err


# The room every template inherits: a doorway in the middle of each side,
# with its door on the wall's inner face facing in, and a niche behind it
# closed in by walls.
func test_s22_base_room_has_four_doorways() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate() as Node3D
	var blocks := room.get_node("Blocks") as GridMap
	var err := ""
	if room.get_script() == null or (room.get_script() as Script).resource_path != ROOM_SCRIPT:
		err = "room.tscn's root needs scripts/room.gd"
	elif not room.get_node_or_null("Spawns") is Node3D or not room.get_node_or_null("Navigation") is NavigationRegion3D:
		err = "room.tscn needs a Node3D named Spawns and a NavigationRegion3D named Navigation"
	# Inside the walls it is bare floor: the templates add pillars and water.
	for x in range(1, 12):
		for z in range(1, 8):
			if err == "" and blocks.get_cell_item(Vector3i(x, 0, z)) != GridMap.INVALID_CELL_ITEM:
				err = "room.tscn's inside should be bare for the templates to fill; cell (%d, 0, %d) has a block" % [x, z]
	for side: String in DOORS:
		if err != "":
			break
		var want: Array = DOORS[side]
		var door := room.get_node_or_null(side) as Node3D
		if door == null or door.scene_file_path != DOOR_SCENE:
			err = "the room needs a door.tscn named %s" % side
		elif door.get(&"side") != want[0]:
			err = "%s's Side should be %s" % [side, side]
		elif not door.position.is_equal_approx(want[1]) or not door.basis.z.is_equal_approx(want[2]):
			err = "%s should stand at %s with its +Z into the room" % [side, want[1]]
		elif door.call(&"gap_cells") != want[3]:
			err = "%s's gap should be the cells %s (check its Height)" % [side, want[3]]
		else:
			for cell: Vector3i in want[3]:
				if blocks.get_cell_item(cell) != GridMap.INVALID_CELL_ITEM:
					err = "the %s doorway's cell %s should be empty" % [side, cell]
			var niche: Array = NICHES[side]
			if err == "" and blocks.get_cell_item(niche[0]) == GridMap.INVALID_CELL_ITEM:
				err = "the %s niche needs floor at %s" % [side, niche[0]]
			for cell: Vector3i in niche[1]:
				if err == "" and blocks.get_cell_item(cell) == GridMap.INVALID_CELL_ITEM:
					err = "the %s niche needs a wall at %s" % [side, cell]
	room.free()
	return err


# Every scene in scenes/rooms is a template inherited from room.tscn, with
# spawns on the open floor, away from the doors and the middle.
func test_s22_templates_inherit_the_room() -> Variant:
	var paths := _templates()
	if paths.size() < 3:
		return "scenes/rooms should hold at least three templates, not %d" % paths.size()
	for path in paths:
		var scene := load(path) as PackedScene
		var base := scene.get_state().get_base_scene_state()
		if base == null or base.get_path() != ROOM_SCENE:
			return "%s should be a scene inherited from room.tscn" % path
		var room := scene.instantiate() as Node3D
		var blocks := room.get_node("Blocks") as GridMap
		var spawns: Array = room.call(&"spawn_points")
		var err := ""
		if spawns.size() < 3:
			err = "%s needs at least three spawns, Marker3Ds in Spawns" % path
		for spot: Vector3 in spawns:
			if err != "":
				break
			var cell := Vector3i(floori(spot.x), 0, floori(spot.z))
			var ground := blocks.get_cell_item(cell + Vector3i.DOWN)
			if blocks.get_cell_item(cell) != GridMap.INVALID_CELL_ITEM or ground == GridMap.INVALID_CELL_ITEM \
					or blocks.mesh_library.get_item_name(ground) == "water":
				err = "%s's spawn at %s should stand on open floor" % [path, spot]
			elif _flat(spot).distance_to(_flat(MIDDLE)) < 2.0:
				err = "%s's spawn at %s is too near the middle, kept for step 25" % [path, spot]
			else:
				for side: String in DOORS:
					var entry: Vector3 = (room.get_node(side) as Node).call(&"entry")
					if _flat(spot).distance_to(_flat(entry)) < 2.0:
						err = "%s's spawn at %s is within 2 m of the %s door" % [path, spot, side]
		room.free()
		if err != "":
			return err
	return ""


# A room walls up the doors the floor didn't open: their gaps are wall and
# the doors are gone.
func test_s22_closed_doors_are_walled_up() -> Variant:
	var room := (load(_templates()[0]) as PackedScene).instantiate() as Node3D
	room.set(&"open_doors", 0b0011)
	add_child(room)
	var blocks := room.get_node("Blocks") as GridMap
	var wall := blocks.mesh_library.find_item_by_name("wall")
	var err := ""
	var doors: Array = room.call(&"doors")
	if doors.size() != 2 or room.get_node_or_null("North") == null or room.get_node_or_null("East") == null:
		err = "with Open Doors North and East, only those two doors should be left, not %d" % doors.size()
	for side: String in DOORS:
		var open := side == "North" or side == "East"
		for cell: Vector3i in DOORS[side][3]:
			if err == "" and (blocks.get_cell_item(cell) == wall) == open:
				err = "the %s doorway should be %s" % [side, "open" if open else "walled up"]
	room.free()
	return err


# Each template bakes its own navigation mesh when it is ready: from the
# middle there is a path to every door's entry and to every spawn.
func test_s22_rooms_bake_a_mesh_that_reaches_every_door() -> Variant:
	for path in _templates():
		var room := (load(path) as PackedScene).instantiate() as Node3D
		add_child(room)
		var region := room.get_node("Navigation") as NavigationRegion3D
		var map := region.get_navigation_map()
		var err := ""
		var baked := false
		for i in 10:
			await get_tree().physics_frame
			if region.navigation_mesh != null and region.navigation_mesh.get_polygon_count() > 0:
				baked = true
				break
		if not baked:
			err = "%s's navigation mesh has no polygons once the room is ready" % path
		else:
			# The map takes the new mesh in over a few frames of its own: wait
			# until it answers (asking before its first sync is an error).
			var from := Vector3.ZERO
			for i in 60:
				await get_tree().physics_frame
				if NavigationServer3D.map_get_iteration_id(map) > 0:
					from = NavigationServer3D.map_get_closest_point(map, MIDDLE)
					if from != Vector3.ZERO:
						break
			var targets: Array = room.call(&"spawn_points")
			for door: Node in room.call(&"doors"):
				targets.append(door.call(&"entry"))
			for target: Vector3 in targets:
				var way := NavigationServer3D.map_get_path(map, from, target, true)
				if way.is_empty() or _flat(way[way.size() - 1]).distance_to(_flat(target)) > 0.5:
					err = "in %s there is no path from the middle to %s" % [path, target]
					break
		room.free()
		await get_tree().physics_frame
		if err != "":
			return err
	return ""


# The dungeon plays in the hall, with only its north door open.
func test_s22_dungeon_plays_in_a_template() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var room := dungeon.get_node_or_null("Room")
	var err := ""
	if room == null or room.scene_file_path != ROOMS_DIR + "/hall.tscn":
		err = "the Dungeon's Room should be an instance of rooms/hall.tscn"
	elif room.get(&"open_doors") != 1:
		err = "the hall's Open Doors should be North only"
	dungeon.free()
	return err


# Step 23: a floor from the seed ---------------------------------------------

const NEW_RUN_SCENE := "res://scenes/new_run.tscn"
## FloorPlan.Kind's values, in order.
const START := 0
const FIGHT := 1
const KEY := 2
const CHEST := 3
const STAIRS := 4
## The cell one step through each side, in Door.Side's order: north first.
const STEPS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]


# The same seed and floor give the same floor, and rolling drops in between
# never moves it; other seeds give other floors.
func test_s23_same_seed_same_floor() -> Variant:
	var first: Object = _plan("MOSS", 1)
	for i in 5:
		_game().call(&"next_drop_rng")
	var again: Object = _plan("MOSS", 1)
	for field: StringName in [&"kinds", &"doors", &"templates"]:
		if first.get(field) != again.get(field):
			return "seed MOSS gave floor 1 two different %s" % field
	var layouts := {}
	for seed_text in ["1", "2", "3", "4", "5", "6"]:
		layouts[str(_plan(seed_text, 1).get(&"doors"))] = true
	if layouts.size() < 3:
		return "six seeds gave only %d different floors" % layouts.size()
	var lower: Object = _plan("MOSS", 2)
	return "" if lower.get(&"doors") != first.get(&"doors") or lower.get(&"kinds") != first.get(&"kinds") \
			else "seed MOSS gave floors 1 and 2 the same rooms"


# Every floor of many seeds: seven to nine rooms on the 5 x 5 grid, the start
# in the middle, one key, one chest and one stairs room and three to five
# fights, doors that match on both sides, every room reachable from the start,
# and the stairs room behind a single door.
func test_s23_every_floor_is_whole() -> Variant:
	var templates := _templates()
	for n in 200:
		for on_floor in [1, 2, 3]:
			var plan: Object = _plan(str(n), on_floor)
			var err := _check_plan(plan, templates)
			if err != "":
				return "seed %d, floor %d: %s\n%s" % [n, on_floor, err, plan]
	return ""


# The plan prints as a map: a letter per room, a dash or a bar per door.
func test_s23_plan_prints_as_a_map() -> Variant:
	var plan: Object = _plan("MOSS", 1)
	var lines := str(plan).split("\n")
	if lines.size() != 9:
		return "the map should be 9 lines, 5 rows of rooms and 4 of doors, not %d" % lines.size()
	var text := str(plan)
	var rooms: int = (plan.get(&"kinds") as Dictionary).size()
	var letters := text.count("S") + text.count("F") + text.count("K") + text.count("C") + text.count("D")
	var doors := text.count("-") + text.count("|")
	if text.count("S") != 1 or text.count("K") != 1 or text.count("C") != 1 or text.count("D") != 1:
		return "the map should have one S, K, C and D:\n%s" % text
	if letters != rooms:
		return "the map shows %d rooms, the plan has %d:\n%s" % [letters, rooms, text]
	return "" if doors == rooms - 1 else "a floor of %d rooms has %d doors between them, the map shows %d:\n%s" % [
			rooms, rooms - 1, doors, text]


# New Game asks for the seed; Done opens the dungeon, whose pause menu shows
# it.
func test_s23_new_run_asks_for_the_seed() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	var run := (load(NEW_RUN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(run)
	get_tree().current_scene = run
	await get_tree().process_frame
	var keyboard := run.get_node("Keyboard") as Control
	var digit := _key(keyboard, "1")
	var asked := keyboard.visible and digit != null and digit.is_visible_in_tree()
	for letter in "MOSS 7":
		keyboard.call(&"_type", letter)
	await _press(&"text_done")
	await get_tree().create_timer(0.3).timeout
	var dungeon := get_tree().current_scene
	var opened := dungeon.scene_file_path if dungeon != null else "nothing"
	var footer := ""
	if opened == DUNGEON_SCENE:
		var pause := dungeon.get_node("PauseMenu")
		pause.call(&"open")
		footer = (pause.get_node("Dim/Panel/Menu/Footer") as Label).text
		pause.call(&"close")
	var kept: String = _game().call(&"seed_text")
	_close(dungeon)
	if is_instance_valid(run):
		_close(run)
	if not asked:
		return "a new run should open the keyboard with its row of digits"
	if opened != DUNGEON_SCENE:
		return "Done on the seed should open the dungeon, not %s" % opened
	if kept != "MOSS 7":
		return "the seed typed was MOSS 7, Game keeps \"%s\"" % kept
	return "" if footer == "Seed: MOSS 7" else "the pause menu should show \"Seed: MOSS 7\", not \"%s\"" % footer


# Done with nothing typed picks a seed of digits at random; Continue has its
# seed already and goes straight on to the dungeon.
func test_s23_random_seed_and_continue() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	_game().call(&"set_seed_text", "  ")
	var picked: String = _game().call(&"seed_text")
	if not picked.is_valid_int():
		return "an empty seed should become a number picked at random, not \"%s\"" % picked
	if _game().call(&"run_seed") != picked.to_int():
		return "the seed %s should be the number %s" % [picked, picked]
	_game().call(&"set_seed_text", "1234")
	var run := (load(NEW_RUN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(run)
	get_tree().current_scene = run
	await get_tree().process_frame
	await get_tree().process_frame
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(run):
		_close(run)
	return "" if opened == DUNGEON_SCENE else "a run with a seed should go straight to the dungeon, not %s" % opened


# A run with a seed builds the start room from the plan: its template, only
# the doors that lead somewhere, and no foes. A run without one (every test
# before this) keeps the scene's hall.
func test_s23_seeded_dungeon_builds_the_start_room() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	var plan: Object = _plan("MOSS", 1)
	var start: Vector2i = plan.get(&"start")
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	for i in 3:
		await get_tree().physics_frame
	var room := dungeon.get_node_or_null("Room")
	var err := ""
	if room == null or room.scene_file_path != (plan.get(&"templates") as Dictionary)[start]:
		err = "the Room should be the plan's template, %s, not %s" % [
				(plan.get(&"templates") as Dictionary)[start], room.scene_file_path if room else "nothing"]
	elif room.get(&"open_doors") != (plan.get(&"doors") as Dictionary)[start]:
		err = "the Room's Open Doors should be the plan's, %d, not %d" % [
				(plan.get(&"doors") as Dictionary)[start], room.get(&"open_doors")]
	else:
		var doors: int = (plan.get(&"doors") as Dictionary)[start]
		for side: String in DOORS:
			var open := doors & (1 << int(DOORS[side][0])) != 0
			if (room.get_node_or_null(side) != null) != open:
				err = "the %s door should be %s" % [side, "there" if open else "walled up"]
	if err == "":
		for node in dungeon.find_children("*", "", true, false):
			if node.is_in_group(&"foes") and not node.is_queued_for_deletion():
				err = "the start room should have no foes, %s is there" % node.name
				break
	_close(dungeon)
	return err


# A walled-up door leaves nothing outside the room: its niche, the floor
# beyond the gap and the walls round it, goes with it. Open doors keep theirs.
func test_s23_walled_doors_leave_no_niche() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate() as Node3D
	room.set(&"open_doors", 0b0101)
	add_child(room)
	await get_tree().process_frame
	var blocks := room.get_node("Blocks") as GridMap
	var err := ""
	for side: String in NICHES:
		var open := side == "North" or side == "South"
		var cells: Array = [NICHES[side][0]] + NICHES[side][1]
		for cell: Vector3i in cells:
			var item := blocks.get_cell_item(cell)
			if open and item == GridMap.INVALID_CELL_ITEM:
				err = "the open %s door lost its niche cell %s" % [side, cell]
			elif not open and item != GridMap.INVALID_CELL_ITEM:
				err = "the walled-up %s door left its niche cell %s" % [side, cell]
	_close(room)
	return err


# Step 24: moving between rooms ---------------------------------------------

const FOE_TABLES := ["res://data/foes/cellars.tres", "res://data/foes/flooded.tres",
		"res://data/foes/ember.tres"]
## Seed MOSS, floor 1: the start, the key room west of it, a fight east.
const MOSS_KEY := Vector2i(1, 2)
const MOSS_FIGHT := Vector2i(3, 2)


# Each door has an Exit: an area in its niche, beyond the bars, that only
# heroes set off.
func test_s24_doors_have_an_exit() -> Variant:
	var door := (load(DOOR_SCENE) as PackedScene).instantiate() as Node3D
	var exit := door.get_node_or_null("Exit") as Area3D
	var shape := door.get_node_or_null("Exit/Shape") as CollisionShape3D
	var err := ""
	if exit == null or shape == null or not shape.shape is BoxShape3D:
		err = "the Door needs an Area3D Exit with a box CollisionShape3D named Shape"
	elif exit.collision_layer != 0 or exit.collision_mask != 2 or not exit.monitoring:
		err = "the Exit should be on no layer and watch the heroes layer (2) only"
	else:
		var far := (exit.transform * shape.transform).origin.z
		if far > -1.2 or far < -1.8:
			err = "the Exit should sit in the niche, about 1.5 m out (z -1.5), not z %.2f" % far
	door.free()
	return err


# Every floor has its table: foes with a weight each, and lower floors hold
# no fewer foes.
func test_s24_each_floor_has_a_foe_table() -> Variant:
	var least := 0
	for path: String in FOE_TABLES:
		var table := load(path) as Resource
		if table == null:
			return "%s is missing" % path
		var foes: Array = table.get(&"foes")
		var weights: PackedFloat32Array = table.get(&"weights")
		if foes.size() < 3 or weights.size() != foes.size():
			return "%s should weigh the blob, the archer and the bat" % path
		for foe: PackedScene in foes:
			var node := foe.instantiate()
			var is_foe := node.is_in_group(&"foes")
			node.free()
			if not is_foe:
				return "%s holds %s, which is not a foe" % [path, foe.resource_path]
		if int(table.get(&"least")) < least or int(table.get(&"most")) > 4:
			return "%s should hold no fewer foes than the floor above, and at most 4 (a room has 4 spawns)" % path
		least = int(table.get(&"least"))
	return ""


# Walking out through the west door brings the room beyond it in: the
# plan's room, with the hero just inside its east door and the camera on
# them.
func test_s24_walking_through_a_door_moves_rooms() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", Vector2i(2, 2))
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(2.5, 0, 4.5), Vector3.LEFT)
	Input.action_press(&"move_left")
	var moved := false
	for i in 180:
		await get_tree().physics_frame
		if _game().call(&"room") == MOSS_KEY:
			moved = true
			break
	Input.action_release(&"move_left")
	# From step 25 the key room has foes: out of the way, so no hit moves the
	# hero or the camera.
	for foe in _room_foes(dungeon):
		foe.free()
	for i in 2:
		await get_tree().physics_frame
	var plan: Object = _game().call(&"floor_plan", 1)
	var room := dungeon.get_node_or_null("Room")
	var err := ""
	if not moved:
		err = "walking west out of the start room should move to the room at %s" % MOSS_KEY
	elif room == null or room.scene_file_path != (plan.get(&"templates") as Dictionary)[MOSS_KEY]:
		err = "the Room should now be the plan's template for %s" % MOSS_KEY
	elif room.get(&"open_doors") != (plan.get(&"doors") as Dictionary)[MOSS_KEY]:
		err = "the new room should open the plan's doors"
	elif _flat(hero.global_position).distance_to(Vector2(10.5, 4.5)) > 0.6:
		err = "the hero should stand just inside the east door, at (10.5, 4.5), not %s" % hero.global_position
	else:
		# A cut: the camera is already where it settles a second later.
		var camera := dungeon.get_node("Camera") as Node3D
		var cut := camera.global_position.x
		for i in 60:
			await get_tree().physics_frame
		if absf(camera.global_position.x - cut) > 0.1:
			err = "the camera should cut to the new room, not glide: it moved %.2f m after" % (
					camera.global_position.x - cut)
	_close(dungeon)
	return err


# A fight room is filled from the floor's table at the template's spawn
# points, the same foes every time for the same seed.
func test_s24_fight_rooms_fill_from_the_table() -> Variant:
	var first := await _foes_in("MOSS", MOSS_FIGHT)
	var again := await _foes_in("MOSS", MOSS_FIGHT)
	var start := await _foes_in("MOSS", Vector2i(2, 2))
	var table := load(FOE_TABLES[0]) as Resource
	if first.size() < int(table.get(&"least")) or first.size() > int(table.get(&"most")):
		return "a floor 1 fight room should hold %d to %d foes, not %d" % [
				table.get(&"least"), table.get(&"most"), first.size()]
	if first != again:
		return "seed MOSS filled the same room two ways: %s and %s" % [first, again]
	return "" if start.is_empty() else "the start room should have no foes, not %s" % [start]


# A room is cleared when its last foe falls, and a cleared room stays empty
# when the hero comes back.
func test_s24_cleared_rooms_stay_clear() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", MOSS_FIGHT)
	var foes := _room_foes(dungeon)
	var err := ""
	for foe: Node in foes:
		if _game().call(&"is_cleared", MOSS_FIGHT):
			err = "the room was cleared with a foe still standing"
		foe.emit_signal(&"fell")
		foe.queue_free()
	await get_tree().process_frame
	if err == "" and not _game().call(&"is_cleared", MOSS_FIGHT):
		err = "the room should be cleared once its last foe falls"
	_close(dungeon)
	if err != "":
		return err
	dungeon = await _seeded_dungeon("MOSS", MOSS_FIGHT, false)
	var back := _room_foes(dungeon).size()
	_close(dungeon)
	return "" if back == 0 else "a cleared room should stay empty, %d foes came back" % back


# Step 25: keys, a locked door and treasure -----------------------------------

const KEY_SCENE := "res://scenes/key.tscn"
const CHEST_SCENE := "res://scenes/chest.tscn"
## Seed MOSS, floor 1: the chest room, whose south door leads to the stairs.
const MOSS_CHEST := Vector2i(4, 1)


# A door can be locked: a Lock in its gap, hidden and open until the floor
# locks it, with a Reach where a hero uses it.
func test_s25_doors_have_a_lock() -> Variant:
	var door := (load(DOOR_SCENE) as PackedScene).instantiate() as Node3D
	var lock := door.get_node_or_null("Lock") as StaticBody3D
	var shape := door.get_node_or_null("Lock/Shape") as CollisionShape3D
	var reach := door.get_node_or_null("Lock/Reach") as Area3D
	var err := ""
	if lock == null or shape == null or reach == null:
		err = "the Door needs a StaticBody3D Lock with a Shape and an Area3D Reach"
	elif lock.visible or not shape.disabled:
		err = "a door starts unlocked: Lock hidden and its Shape disabled"
	elif reach.collision_layer != 0 or reach.collision_mask != 2:
		err = "the Lock's Reach should be on no layer and watch the heroes layer (2) only"
	door.free()
	return err


# The plan locks the one door into the stairs room, from the room beside it.
func test_s25_plan_locks_the_stairs_door() -> Variant:
	for n in 200:
		var plan: Object = _plan(str(n), 1)
		var room: Vector2i = plan.get(&"lock_room")
		var side: int = plan.get(&"lock_side")
		if (plan.get(&"kinds") as Dictionary).get(room + STEPS[side], -1) != STAIRS:
			return "seed %d: the locked door should lead into the stairs room" % n
		if (plan.get(&"doors") as Dictionary).get(room, 0) & (1 << side) == 0:
			return "seed %d: the locked door should be one of the room's open doors" % n
	var moss: Object = _plan("MOSS", 1)
	return "" if moss.get(&"lock_room") == MOSS_CHEST and moss.get(&"lock_side") == 2 \
			else "seed MOSS should lock the chest room's south door"


# The key room holds the key in its middle; walking onto it gives a key, and
# a key taken stays taken.
func test_s25_key_room_holds_the_key() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", MOSS_KEY)
	for foe in _room_foes(dungeon):
		foe.free()
	var err := ""
	if _prize(dungeon, KEY_SCENE) == null:
		err = "the key room should hold key.tscn in its middle, (6.5, 0, 4.5)"
	else:
		(dungeon.get_node("Hero") as Node3D).call(&"place", MIDDLE, Vector3.BACK)
		for i in 10:
			await get_tree().physics_frame
		if _game().call(&"keys") != 1:
			err = "walking onto the key should give a key, the hero has %d" % _game().call(&"keys")
	_close(dungeon)
	if err != "":
		return err
	dungeon = await _seeded_dungeon("MOSS", MOSS_KEY, false)
	var again := _prize(dungeon, KEY_SCENE)
	_close(dungeon)
	return "" if again == null else "a key taken should not come back"


# The chest room's south door is locked. Interact with no key: it stays
# locked. With a key: the key is used, the door opens, and stays open.
func test_s25_locked_door_takes_a_key() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", MOSS_CHEST)
	var lock := dungeon.get_node_or_null("Room/South/Lock") as Node3D
	var err := ""
	if lock == null or not lock.visible or (lock.get_node("Shape") as CollisionShape3D).disabled:
		_close(dungeon)
		return "the chest room's South door should be locked: Lock shown and its Shape on"
	(dungeon.get_node("Hero") as Node3D).call(&"place", Vector3(6.5, 0, 7.2), Vector3.BACK)
	await _tap(&"interact")
	if not lock.visible:
		err = "with no key, the door should stay locked"
	else:
		_game().call(&"add_keys", 1)
		await _tap(&"interact")
		if lock.visible or not (lock.get_node("Shape") as CollisionShape3D).disabled:
			err = "with a key, interact should unlock the door: Lock hidden, its Shape off"
		elif _game().call(&"keys") != 0:
			err = "unlocking should use the key"
	_close(dungeon)
	if err != "":
		return err
	dungeon = await _seeded_dungeon("MOSS", MOSS_CHEST, false)
	lock = dungeon.get_node_or_null("Room/South/Lock") as Node3D
	var still := lock != null and lock.visible
	_close(dungeon)
	return "" if not still else "a door unlocked should stay unlocked"


# The chest opens once, for 8 to 15 coins, and stays open.
func test_s25_chest_opens_once() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", MOSS_CHEST)
	var chest := _prize(dungeon, CHEST_SCENE)
	if chest == null:
		_close(dungeon)
		return "the chest room should hold chest.tscn in its middle, (6.5, 0, 4.5)"
	(dungeon.get_node("Hero") as Node3D).call(&"place", MIDDLE + Vector3(0, 0, 1.2), Vector3.FORWARD)
	await _tap(&"interact")
	var gained: int = _game().call(&"coins")
	await _tap(&"interact")
	var twice: int = _game().call(&"coins")
	var err := ""
	if not chest.get(&"is_open") or gained < 8 or gained > 15:
		err = "interact by the chest should open it for 8 to 15 coins, not %d" % gained
	elif twice != gained:
		err = "a chest opens once: %d coins more the second time" % (twice - gained)
	_close(dungeon)
	if err != "":
		return err
	dungeon = await _seeded_dungeon("MOSS", MOSS_CHEST, false)
	chest = _prize(dungeon, CHEST_SCENE)
	var open: bool = chest != null and chest.get(&"is_open")
	_close(dungeon)
	return "" if open else "a chest opened should still be open when the hero comes back"


# What the room holds in its middle, made from `scene`, or null.
func _prize(dungeon: Node, scene: String) -> Node3D:
	for child in dungeon.get_node("Room").get_children():
		if child.scene_file_path == scene and _flat((child as Node3D).position).distance_to(_flat(MIDDLE)) < 0.3:
			return child
	return null


# Presses an action for one physics frame, as a quick tap does, then waits
# one more: the game sees a press on the frame after it.
func _tap(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	Input.action_release(action)
	await get_tree().physics_frame


# Step 26: three floors -------------------------------------------------------

## Seed MOSS, floor 1: the stairs room, behind the chest room's locked door.
const MOSS_STAIRS := Vector2i(4, 2)
const FLOOR_NAMES: Array[String] = ["The Cellars", "The Flooded Halls", "The Ember Vault"]
const PALETTES: Array[String] = ["cellars", "flooded", "ember"]
## Where a floor's run starts: the hero's spot in the dungeon scene.
const START_SPOT := Vector3(6.5, 0, 5.5)


# Each floor has a name and a set of blocks of its own.
func test_s26_floors_have_names_and_palettes() -> Variant:
	for n in 3:
		if _game().call(&"floor_name", n + 1) != FLOOR_NAMES[n]:
			return "floor %d should be called %s" % [n + 1, FLOOR_NAMES[n]]
		if _game().call(&"palette", n + 1) != PALETTES[n]:
			return "floor %d's blocks should be the %s set" % [n + 1, PALETTES[n]]
	return ""


# A room wears its floor's blocks: in the Flooded Halls every block has its
# flooded material, and block_library.tres itself stays as it was.
func test_s26_rooms_take_the_floors_blocks() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate() as Node3D
	room.set(&"palette", "flooded")
	add_child(room)
	await get_tree().physics_frame
	var library := (room.get_node("Blocks") as GridMap).mesh_library
	var err := ""
	for id in library.get_item_list():
		var block := library.get_item_name(id)
		var material := (library.get_item_mesh(id) as PrimitiveMesh).material
		if material == null or not material.resource_path.ends_with("block_%s_flooded.tres" % block):
			err = "a flooded room's %s block should wear block_%s_flooded.tres" % [block, block]
			break
	room.queue_free()
	await get_tree().physics_frame
	if err != "":
		return err
	var shared := load("res://scenes/block_library.tres") as MeshLibrary
	var wall := (shared.get_item_mesh(shared.find_item_by_name("wall")) as PrimitiveMesh).material
	return "" if wall.resource_path.ends_with("block_wall_cellars.tres") \
			else "painting a room should leave block_library.tres in the Cellars' blocks"


# The stairs room has the stairs down in its middle: the stairs block in the
# floor and a Stairs area over it that watches for heroes.
func test_s26_stairs_room_has_stairs() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", MOSS_STAIRS)
	var stairs := dungeon.get_node_or_null("Room/Stairs") as Area3D
	var blocks := dungeon.get_node("Room/Blocks") as GridMap
	var err := ""
	if stairs == null or _flat(stairs.position).distance_to(_flat(MIDDLE)) > 0.3:
		err = "the stairs room should hold an Area3D Stairs in its middle"
	elif stairs.collision_layer != 0 or stairs.collision_mask != 2:
		err = "Stairs should be on no layer and watch the heroes layer (2) only"
	elif blocks.get_cell_item(Vector3i(6, -1, 4)) != blocks.mesh_library.find_item_by_name("stairs"):
		err = "the floor block under the middle should be the stairs block"
	_close(dungeon)
	return err


# Walking onto the stairs takes the run down: the next floor's start room, in
# its own blocks, with the hero where a run starts and nothing of the floor
# above kept.
func test_s26_stairs_take_you_down() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", MOSS_STAIRS)
	_game().call(&"set_cleared", MOSS_FIGHT)
	_game().call(&"set_unlocked")
	(dungeon.get_node("Hero") as Node3D).call(&"place", MIDDLE, Vector3.BACK)
	for i in 10:
		await get_tree().physics_frame
	var hero := dungeon.get_node("Hero") as Node3D
	var err := ""
	if _game().call(&"floor_number") != 2:
		err = "walking onto the stairs should take the run to floor 2"
	elif _game().call(&"room") != Vector2i(2, 2):
		err = "a new floor starts in its middle room, (2, 2)"
	elif _game().call(&"is_cleared", MOSS_FIGHT) or _game().call(&"is_unlocked"):
		err = "a new floor's rooms start uncleared, and its door locked"
	elif dungeon.get_node("Room").get(&"palette") != "flooded":
		err = "floor 2's rooms should be built in the flooded blocks"
	elif _flat(hero.position).distance_to(_flat(START_SPOT)) > 0.5:
		err = "the hero should start floor 2 where a run starts, (6.5, 0, 5.5), not %s" % hero.position
	_close(dungeon)
	return err


# Floor 3 is the last: its stairs room (the Warden's arena from step 27) has
# no stairs down.
func test_s26_no_stairs_below_floor_3() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	_game().call(&"set_seed_text", "MOSS")
	_game().call(&"go_down")
	_game().call(&"go_down")
	var plan: Object = _game().call(&"floor_plan", 3)
	var at := Vector2i(-1, -1)
	var kinds: Dictionary = plan.get(&"kinds")
	for cell: Vector2i in kinds:
		if kinds[cell] == STAIRS:
			at = cell
	var dungeon := await _seeded_dungeon("MOSS", at, false)
	var stairs := dungeon.get_node_or_null("Room/Stairs")
	_close(dungeon)
	return "" if stairs == null else "floor 3's stairs room should have no stairs down"


# As a floor starts, a banner names it, then fades away.
func test_s26_banner_names_the_floor() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", Vector2i(2, 2))
	var banner := dungeon.get_node_or_null("Hud/Banner") as Control
	var text := dungeon.get_node_or_null("Hud/Banner/Text") as Label
	var err := ""
	if banner == null or text == null:
		err = "the HUD needs a Banner with a Label called Text"
	elif not banner.visible or text.text != "Floor 1: The Cellars":
		err = "the banner should show \"Floor 1: The Cellars\", not \"%s\"" % text.text
	else:
		for i in 240:
			await get_tree().process_frame
		if banner.visible:
			err = "the banner should be gone after four seconds"
	_close(dungeon)
	return err


# The map shows the rooms seen, the one the hero is in lit, and the rooms
# their open doors lead to, dim; nothing of the rest. It is kept in the save.
func test_s26_map_shows_rooms_seen() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", Vector2i(2, 2))
	var map := dungeon.get_node_or_null("Hud/Map") as Control
	if map == null or not map.has_method(&"cell"):
		_close(dungeon)
		return "the HUD needs a Map with cell(at), the picture each room shows"
	var err := ""
	if map.call(&"cell", Vector2i(2, 2)) != "current":
		err = "the room the hero is in should be lit: \"current\""
	elif map.call(&"cell", MOSS_KEY) != "unseen" or map.call(&"cell", MOSS_FIGHT) != "unseen":
		err = "the rooms through the start's doors should show dim: \"unseen\""
	elif map.call(&"cell", MOSS_CHEST) != "" or map.call(&"cell", Vector2i(0, 0)) != "":
		err = "rooms not next to a seen one, and empty cells, should not show"
	if err != "":
		_close(dungeon)
		return err
	_close(dungeon)
	dungeon = await _seeded_dungeon("MOSS", MOSS_KEY, false)
	map = dungeon.get_node("Hud/Map") as Control
	if map.call(&"cell", MOSS_KEY) != "current" or map.call(&"cell", Vector2i(2, 2)) != "seen":
		err = "after the key room, it should be lit and the start room \"seen\""
	_close(dungeon)
	if err != "":
		return err
	_game().call(&"set_room", Vector2i(2, 2))
	dungeon = await _seeded_dungeon("MOSS", Vector2i(2, 2), false)
	map = dungeon.get_node("Hud/Map") as Control
	var key: String = map.call(&"cell", MOSS_KEY)
	_close(dungeon)
	return "" if key == "key" else "a seen key room with its key should show \"key\", not \"%s\"" % key


# Step 27: the Warden ----------------------------------------------------------

const WARDEN_SCENE := "res://scenes/warden.tscn"
const BOSS_MUSIC := "res://assets/audio/music_boss.wav"
const WARDEN_STATES: Array[StringName] = [&"Idle", &"Walk", &"Slam", &"Stagger", &"Sweep",
		&"Summon", &"Fall"]
## Seed MOSS's arena on floor 3 has one door, on the west: the Warden waits
## east of the middle, and a hero meets it from the west.
const FROM_WEST := Vector3(-1, 0, 0)


# The Warden is a Foe, on the foes' layer, with a Hurtbox, a Sweep that
# reaches the heroes, and a Machine with a state for each thing it does.
func test_s27_warden_scene() -> Variant:
	var warden := (load(WARDEN_SCENE) as PackedScene).instantiate()
	var err := ""
	if not warden.has_method(&"nearest_hero") or not warden.is_in_group(&"foes") or (warden as CollisionObject3D).collision_layer != 16:
		err = "warden.tscn should be a Foe in the foes group, on the foes layer (5)"
	elif warden.get(&"health") != 24:
		err = "the Warden should take 24 hits, not %s" % warden.get(&"health")
	elif (warden.get_node_or_null("Sweep") as Area3D) == null or (warden.get_node("Sweep") as Area3D).collision_mask != 4:
		err = "the Warden needs a Hitbox Sweep that reaches the heroes' hurtboxes (layer 3)"
	else:
		for state in WARDEN_STATES:
			if warden.get_node_or_null("Machine/%s" % state) == null:
				err = "the Warden's Machine needs a state %s" % state
				break
	warden.free()
	return err


# Three phases by health: the slam alone, then the sweep too, then the
# summon too.
func test_s27_phases_follow_health() -> Variant:
	var warden := (load(WARDEN_SCENE) as PackedScene).instantiate()
	var expect := {24: 1, 17: 1, 16: 2, 9: 2, 8: 3, 1: 3}
	var err := ""
	for health: int in expect:
		warden.set(&"health", health)
		if warden.call(&"phase") != expect[health]:
			err = "with %d health the Warden should be in phase %d" % [health, expect[health]]
			break
	var moves := {1: [&"Slam"], 2: [&"Slam", &"Sweep"], 3: [&"Slam", &"Sweep", &"Summon"]}
	for health: int in [24, 12, 4]:
		if err != "":
			break
		warden.set(&"health", health)
		var seen: Array[StringName] = []
		for i in 6:
			var move: StringName = warden.call(&"next_attack")
			if not move in seen:
				seen.append(move)
		seen.sort()
		var want: Array = moves[warden.call(&"phase")].duplicate()
		want.sort()
		if seen != want:
			err = "phase %d's attacks should be %s, not %s" % [warden.call(&"phase"), want, seen]
	warden.free()
	return err


# Floor 3's stairs room is the arena: the plain room.tscn, with the Warden
# and no other foe.
func test_s27_floor_3_arena_holds_the_warden() -> Variant:
	var dungeon := await _arena()
	var room := dungeon.get_node("Room")
	var foes := _room_foes(dungeon)
	var err := ""
	if room.scene_file_path != ROOM_SCENE:
		err = "the arena should be the plain room.tscn, with nothing in the Warden's way"
	elif foes.size() != 1 or foes[0].scene_file_path != WARDEN_SCENE:
		err = "the arena should hold the Warden alone, not %d foes" % foes.size()
	elif _flat(foes[0].position).distance_to(_flat(MIDDLE - FROM_WEST)) > 0.3:
		err = "the Warden should wait a metre past the middle, away from the door"
	_close(dungeon)
	return err


# A hero coming near wakes the Warden, once it has stirred for a second:
# the boss bar shows it whole, and the boss music plays.
func test_s27_warden_wakes() -> Variant:
	var dungeon := await _arena()
	var warden := _room_foes(dungeon)[0] as Node3D
	(dungeon.get_node("Hero") as Node3D).call(&"place", warden.position + FROM_WEST * 4, Vector3.RIGHT)
	for i in 90:
		await get_tree().physics_frame
	var bar := dungeon.get_node_or_null("Hud/BossBar") as Control
	var meter := dungeon.get_node_or_null("Hud/BossBar/Meter") as Range
	var music := dungeon.get_node("Music") as AudioStreamPlayer
	var err := ""
	if not warden.get(&"awake"):
		err = "a hero 4 m away should wake the Warden"
	elif bar == null or meter == null or not bar.visible:
		err = "the HUD needs a BossBar with a Range Meter, shown when the Warden wakes"
	elif meter.max_value != 24 or meter.value != 24:
		err = "the boss bar should start full: 24 of 24, not %d of %d" % [meter.value, meter.max_value]
	elif music.stream.resource_path != BOSS_MUSIC or not music.playing:
		err = "the boss music should play once the Warden wakes"
	_close(dungeon)
	return err


# The slam sends shockwaves along the floor that hurt a hero 3 m away,
# then the Warden staggers.
func test_s27_slam_sends_shockwaves() -> Variant:
	var dungeon := await _arena()
	var warden := await _awake_warden(dungeon)
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", warden.position + FROM_WEST * 3, Vector3.RIGHT)
	var machine := warden.get_node("Machine")
	machine.call(&"transition_to", &"Slam")
	var hearts: int = _game().call(&"hearts")
	var staggered := false
	for i in 120:
		await get_tree().physics_frame
		hero.call(&"place", warden.position + FROM_WEST * 3, Vector3.RIGHT)
		if (machine.get(&"state") as Node).name == &"Stagger":
			staggered = true
			break
	var err := ""
	if _game().call(&"hearts") >= hearts:
		err = "a shockwave should hurt a hero 3 m from the Warden"
	elif not staggered:
		err = "the Warden should stagger after its slam"
	_close(dungeon)
	return err


# The sweep hits a hero close by.
func test_s27_sweep_hits_in_front() -> Variant:
	var dungeon := await _arena()
	var warden := await _awake_warden(dungeon)
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", warden.position + FROM_WEST * 1.6 + Vector3(0, 0, 0.5), Vector3.RIGHT)
	warden.get_node("Machine").call(&"transition_to", &"Sweep")
	var hearts: int = _game().call(&"hearts")
	for i in 60:
		await get_tree().physics_frame
	var lost: int = hearts - _game().call(&"hearts")
	_close(dungeon)
	return "" if lost > 0 else "the sweep should hit a hero 1.6 m from the Warden"


# A staggered Warden takes double damage, and the boss bar follows.
func test_s27_stagger_opens_it_to_hits() -> Variant:
	var dungeon := await _arena()
	var warden := await _awake_warden(dungeon)
	var hurtbox := warden.get_node("Hurtbox")
	hurtbox.call(&"take_hit", 1, warden.position + Vector3(0, 0, 1))
	var once: int = warden.get(&"health")
	# Out of reach of the slam's shockwaves, the hero waits for the stagger.
	(dungeon.get_node("Hero") as Node3D).call(&"place", Vector3(1.5, 0, 7.5), Vector3.FORWARD)
	var machine := warden.get_node("Machine")
	machine.call(&"transition_to", &"Slam")
	for i in 120:
		await get_tree().physics_frame
		if (machine.get(&"state") as Node).name == &"Stagger":
			break
	hurtbox.call(&"take_hit", 1, warden.position + Vector3(0, 0, 1))
	var twice: int = warden.get(&"health")
	var meter := dungeon.get_node("Hud/BossBar/Meter") as Range
	var err := ""
	if once != 23:
		err = "a hit should take 1 health, leaving 23, not %d" % once
	elif twice != 21:
		err = "a hit while staggered should take 2, leaving 21, not %d" % twice
	elif meter.value != 21:
		err = "the boss bar should show 21, not %d" % meter.value
	_close(dungeon)
	return err


# In phase 3 the summon calls two blobs.
func test_s27_summon_calls_blobs() -> Variant:
	var dungeon := await _arena()
	var warden := await _awake_warden(dungeon)
	warden.set(&"health", 8)
	warden.get_node("Machine").call(&"transition_to", &"Summon")
	for i in 90:
		await get_tree().physics_frame
	var blobs := 0
	for foe in _room_foes(dungeon):
		if foe.scene_file_path.ends_with("blob.tscn"):
			blobs += 1
	_close(dungeon)
	return "" if blobs == 2 else "the summon should call two blobs, not %d" % blobs


# Its last hit fells the Warden: it falls and is gone, the room counts as
# cleared, the bar goes, and the floor's music comes back.
func test_s27_warden_falls() -> Variant:
	var dungeon := await _arena()
	var warden := await _awake_warden(dungeon)
	warden.set(&"health", 1)
	warden.get_node("Hurtbox").call(&"take_hit", 1, warden.position + Vector3(0, 0, 1))
	var falling := (warden.get_node("Machine").get(&"state") as Node).name == &"Fall"
	for i in 150:
		await get_tree().physics_frame
	var at: Vector2i = _game().call(&"room")
	var err := ""
	if not falling:
		err = "the last hit should send the Warden to its Fall state"
	elif is_instance_valid(warden):
		err = "the Warden should be gone once it has fallen"
	elif not _game().call(&"is_cleared", at):
		err = "with the Warden down, the arena should count as cleared"
	elif (dungeon.get_node("Hud/BossBar") as Control).visible:
		err = "the boss bar should go when the Warden falls"
	elif (dungeon.get_node("Music") as AudioStreamPlayer).stream.resource_path == BOSS_MUSIC:
		err = "the floor's music should come back when the Warden falls"
	_close(dungeon)
	return err


# Step 28: win and lose ----------------------------------------------------------

## The game's achievements, in the order the achievements screen lists them.
const ACHIEVEMENT_IDS: Array[StringName] = [&"stairs", &"embers", &"warden", &"untouched",
		&"pots", &"hoard", &"together", &"revive"]


# The game's eight achievements are listed, each with a badge, with the
# locked badge for the hidden ones, and the Achievements autoload comes
# after the bus it listens to.
func test_s28_eight_achievements() -> Variant:
	var achievements := get_tree().root.get_node("Achievements")
	var ids: Array[StringName] = []
	for achievement: Resource in achievements.get(&"LIST"):
		if achievement.get(&"icon") == null:
			return "achievement %s needs a badge" % achievement.get(&"id")
		ids.append(achievement.get(&"id"))
	if ids != ACHIEVEMENT_IDS:
		return "Achievements.LIST should be %s, not %s" % [ACHIEVEMENT_IDS, ids]
	if achievements.get(&"LOCKED_ICON") == null:
		return "Achievements.LOCKED_ICON should be the locked badge"
	if achievements.get_index() < get_tree().root.get_node("Events").get_index():
		return "the Achievements autoload should come after Events (Project Settings > Globals)"
	return ""


# A count told on the bus reaches the achievements: 50 pots unlock Pot
# Smasher, 49 don't.
func test_s28_the_bus_counts() -> Variant:
	var events := get_tree().root.get_node("Events")
	events.emit_signal(&"stat_added", &"pots_broken", 49)
	var early := _unlocked(&"pots")
	events.emit_signal(&"stat_added", &"pots_broken", 1)
	if early:
		return "49 pots should not unlock Pot Smasher yet"
	if not _unlocked(&"pots"):
		return "Events.stat_added should reach Achievements.add: 50 pots unlock Pot Smasher"
	return ""


# A broken pot counts one towards Pot Smasher.
func test_s28_pots_count() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await get_tree().physics_frame
	var pot := dungeon.get_node("Room/PotWest") as Node3D
	pot.get_node("Hurtbox").call(&"take_hit", 1, pot.global_position + Vector3.RIGHT)
	for i in 15:
		await get_tree().physics_frame
	var count: int = get_tree().root.get_node("Achievements").call(&"progress", _achievement(&"pots"))
	_close(dungeon)
	return "" if count == 1 else "a broken pot should count 1 towards Pot Smasher, not %d" % count


# Down the stairs unlocks Down the Stairs, then Into the Embers. A floor
# left without a hurt unlocks Untouched; a hurt counts on its floor only.
func test_s28_floors_unlock() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	_game().call(&"set_seed_text", "MOSS")
	_game().call(&"add_hearts", -1)
	_game().call(&"go_down")
	if not _unlocked(&"stairs"):
		return "reaching floor 2 should unlock Down the Stairs"
	if _unlocked(&"untouched"):
		return "a floor where the hero was hurt should not unlock Untouched"
	_game().call(&"go_down")
	if not _unlocked(&"embers"):
		return "reaching floor 3 should unlock Into the Embers"
	if not _unlocked(&"untouched"):
		return "floor 2, left without a hurt, should unlock Untouched"
	return ""


# A run that ends with 100 coins or more unlocks Hoard; 99 don't.
func test_s28_hoard() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	_game().call(&"add_coins", 99)
	_game().call(&"end_run", false)
	if _unlocked(&"hoard"):
		return "a run that ends with 99 coins should not unlock Hoard"
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	_game().call(&"add_coins", 100)
	_game().call(&"end_run", false)
	return "" if _unlocked(&"hoard") else "a run that ends with 100 coins should unlock Hoard"


# The Warden's fall wins the run: the end screen says Victory over the
# run's numbers, the game pauses, the fall is counted, and Wardenfall and
# Untouched unlock.
func test_s28_the_warden_falling_wins() -> Variant:
	var dungeon := await _arena()
	var warden := await _awake_warden(dungeon)
	warden.set(&"health", 1)
	warden.get_node("Hurtbox").call(&"take_hit", 1, warden.position + Vector3(0, 0, 1))
	var end_screen := dungeon.get_node("EndScreen") as CanvasLayer
	for i in 150:
		await get_tree().physics_frame
		if end_screen.visible:
			break
	var heading := end_screen.get_node("Dim/Panel/Menu/Heading") as Label
	var err := ""
	if not end_screen.visible or heading.text != "Victory":
		err = "the Warden's fall should open the end screen saying Victory, not '%s'" % heading.text
	elif not get_tree().paused:
		err = "the end screen should pause the game"
	elif end_screen.find_child("RunNumbers", true, false) == null:
		err = "the end screen should show the run's numbers, RunNumbers"
	elif int(_game().call(&"felled")) != 1:
		err = "the Warden's fall should count as 1 foe felled, not %s" % _game().call(&"felled")
	elif not _unlocked(&"warden"):
		err = "beating the Warden should unlock Wardenfall"
	elif not _unlocked(&"untouched"):
		err = "beating the Warden unhurt should unlock Untouched"
	_close(dungeon)
	return err


# A lost run shows its numbers too: the floor, the foes felled, the coins and
# the time, which runs only while the game does.
func test_s28_run_numbers() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", Vector2i(2, 2))
	_game().call(&"add_coins", 12)
	for i in 60:
		await get_tree().physics_frame
	var played: float = _game().call(&"run_time")
	var hero := dungeon.get_node("Hero") as Node3D
	_game().call(&"add_hearts", 1 - int(_game().call(&"hearts")))
	hero.get_node("Hurtbox").call(&"take_hit", 1, hero.global_position + Vector3.RIGHT)
	var end_screen := dungeon.get_node("EndScreen") as CanvasLayer
	for i in 240:
		await get_tree().physics_frame
		if end_screen.visible:
			break
	var ended: float = _game().call(&"run_time")
	for i in 30:
		await get_tree().physics_frame
	var numbers := end_screen.find_child("RunNumbers", true, false)
	var err := ""
	if played < 0.9 or played > 1.2:
		err = "a second of play should count about 1 s, not %.2f" % played
	elif not is_equal_approx(float(_game().call(&"run_time")), ended):
		err = "the time should stop while the end screen pauses the game"
	elif numbers == null:
		err = "the end screen should show the run's numbers, RunNumbers"
	else:
		var expect := {"Floor": "1: The Cellars", "Foes": "0", "Coins": "12",
				"Time": "%d:%02d" % [floori(ended / 60.0), int(ended) % 60]}
		for label: String in expect:
			var shown := numbers.get_node_or_null(label) as Label
			if shown == null or shown.text != expect[label]:
				err = "RunNumbers/%s should say %s, not %s" % [label, expect[label],
						"nothing" if shown == null else "'%s'" % shown.text]
				break
	_close(dungeon)
	return err

## The move action that walks a hero out of the door on each side, north,
## east, south and west, as Door.Side counts them.
const WALK_OUT: Array[StringName] = [&"move_up", &"move_right", &"move_down", &"move_left"]


# A bot plays seed MOSS from the first room to the Warden, as a player would:
# on each floor it walks the plan's doors to the key room and takes the key,
# then on to the stairs, unlocking the locked door on the way; every room it
# enters, it clears first, each foe falling to one hit. On floor 3 the
# stairs room is the Warden's arena, and the Warden's fall wins the run.
func test_s28_a_bot_plays_a_seeded_run() -> Variant:
	var dungeon := await _seeded_dungeon("MOSS", Vector2i(2, 2))
	# A helper that crashes returns null, which fails the test too.
	var err: Variant = ""
	for on_floor in range(1, 4):
		var plan: Object = _game().call(&"floor_plan", on_floor)
		var kinds: Dictionary = plan.get(&"kinds")
		var key_room := _kind_at(kinds, KEY)
		var stairs_room := _kind_at(kinds, STAIRS)
		# To the key without the locked door, then on to the stairs.
		var route := _route(plan, Vector2i(2, 2), key_room, false)
		route.append_array(_route(plan, key_room, stairs_room, true).slice(1))
		if route.is_empty() or route[0] != Vector2i(2, 2) or route[-1] != stairs_room:
			err = "floor %d: no way from the start to the key and on to the stairs" % on_floor
			break
		for i in route.size():
			# Floor 3's stairs room is the arena: the Warden is fought below.
			if on_floor == 3 and route[i] == stairs_room:
				break
			err = await _bot_clear(dungeon, on_floor)
			if err == "" and route[i] == key_room:
				(dungeon.get_node("Hero") as Node3D).call(&"place", MIDDLE, Vector3.BACK)
				for frame in 10:
					await get_tree().physics_frame
				if int(_game().call(&"keys")) != 1:
					err = "floor %d: the bot walked onto the key, but holds %d keys" % [
							on_floor, _game().call(&"keys")]
			if err == "" and i + 1 < route.size():
				err = await _bot_walk_out(dungeon, plan, route[i], route[i + 1])
			if err != "":
				break
		if err != "":
			break
		if on_floor < 3:
			(dungeon.get_node("Hero") as Node3D).call(&"place", MIDDLE, Vector3.BACK)
			for frame in 30:
				await get_tree().physics_frame
				if int(_game().call(&"floor_number")) == on_floor + 1:
					break
			if int(_game().call(&"floor_number")) != on_floor + 1:
				err = "floor %d: the bot stood on the stairs, but the run stayed on floor %d" % [
						on_floor, _game().call(&"floor_number")]
				break
	if err == "":
		err = await _bot_fells_the_warden(dungeon)
	_close(dungeon)
	return err


# The room the plan gives this kind of room, the first if there are more.
func _kind_at(kinds: Dictionary, kind: int) -> Vector2i:
	for cell: Vector2i in kinds:
		if kinds[cell] == kind:
			return cell
	return Vector2i(-1, -1)


# The rooms from `from` to `to` through the plan's open doors, both ends
# included, found breadth first; the locked door only `through_lock`. Empty
# if there is no way.
func _route(plan: Object, from: Vector2i, to: Vector2i, through_lock: bool) -> Array[Vector2i]:
	var doors: Dictionary = plan.get(&"doors")
	var lock_room: Vector2i = plan.get(&"lock_room")
	var lock_side: int = plan.get(&"lock_side")
	var came_from: Dictionary[Vector2i, Vector2i] = {from: from}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		if at == to:
			break
		for side in 4:
			if int(doors.get(at, 0)) & (1 << side) == 0:
				continue
			var next := at + STEPS[side]
			var locked := (at == lock_room and side == lock_side) or (
					next == lock_room and (side + 2) % 4 == lock_side)
			if (locked and not through_lock) or came_from.has(next):
				continue
			came_from[next] = at
			queue.append(next)
	if not came_from.has(to):
		return []
	var route: Array[Vector2i] = [to]
	while route[0] != from:
		route.push_front(came_from[route[0]])
	return route


# Fells every foe in the room, as one hit each would, and waits for the room
# to count as cleared and its bars to rise. A room with no foes is left as
# it is. Like the bot's other helpers, it returns "" or what went wrong.
func _bot_clear(dungeon: Node3D, on_floor: int) -> Variant:
	var foes := _room_foes(dungeon)
	if foes.is_empty():
		return ""
	for foe in foes:
		foe.set(&"health", 1)
		foe.get_node("Hurtbox").call(&"take_hit", 1, (foe as Node3D).position + Vector3(0, 0, 1))
	var at: Vector2i = _game().call(&"room")
	for frame in 240:
		await get_tree().physics_frame
		if _game().call(&"is_cleared", at):
			break
	if not _game().call(&"is_cleared", at):
		return "floor %d: the room at %s should be cleared once its foes fall" % [on_floor, at]
	# The bars, if they dropped, rise again.
	for frame in 90:
		await get_tree().physics_frame
	return ""


# Walks the hero out of the room at `at` by the door towards `next`, from
# just inside it, unlocking it first if it is the locked one, and waits for
# the next room.
func _bot_walk_out(dungeon: Node3D, plan: Object, at: Vector2i, next: Vector2i) -> Variant:
	var side := STEPS.find(next - at)
	var door := dungeon.get_node("Room").call(&"door_on", side) as Node3D
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", door.call(&"entry"), -door.basis.z)
	await get_tree().physics_frame
	if at == plan.get(&"lock_room") and side == plan.get(&"lock_side") and not _game().call(&"is_unlocked"):
		await _tap(&"interact")
		if not _game().call(&"is_unlocked"):
			return "the bot pressed interact at the locked door with %d keys, and it stayed locked" % (
					_game().call(&"keys"))
	Input.action_press(WALK_OUT[side])
	for frame in 180:
		await get_tree().physics_frame
		if _game().call(&"room") == next:
			break
	Input.action_release(WALK_OUT[side])
	if _game().call(&"room") != next:
		return "the bot walked %s out of %s but stayed in %s" % [WALK_OUT[side], at, _game().call(&"room")]
	# Standing at the new room's door, the hero stays in that room.
	for frame in 5:
		await get_tree().physics_frame
	if _game().call(&"room") != next:
		return "the bot walked from %s into %s, and the game moved on to %s by itself" % [
				at, next, _game().call(&"room")]
	return ""


# In the arena: wakes the Warden, fells it with one hit, and checks that the
# run is won.
func _bot_fells_the_warden(dungeon: Node3D) -> Variant:
	var foes := _room_foes(dungeon)
	if foes.size() != 1 or foes[0].scene_file_path != WARDEN_SCENE:
		return "floor 3's stairs room should hold the Warden alone, not %s" % [
				foes.map(func(foe: Node) -> String: return foe.scene_file_path.get_file())]
	var warden := await _awake_warden(dungeon)
	warden.set(&"health", 1)
	warden.get_node("Hurtbox").call(&"take_hit", 1, warden.position + Vector3(0, 0, 1))
	var end_screen := dungeon.get_node("EndScreen") as CanvasLayer
	for frame in 150:
		await get_tree().physics_frame
		if end_screen.visible:
			break
	var heading := end_screen.get_node("Dim/Panel/Menu/Heading") as Label
	if not end_screen.visible or heading.text != "Victory":
		return "the bot felled the Warden, but the end screen says '%s', not Victory" % heading.text
	return ""


# The arena's Warden, woken by a hero 4 m west of it: in its Walk state,
# from which it may start any attack.
func _awake_warden(dungeon: Node3D) -> Node3D:
	var warden := _room_foes(dungeon)[0] as Node3D
	(dungeon.get_node("Hero") as Node3D).call(&"place", warden.position + FROM_WEST * 4, Vector3.RIGHT)
	var machine := warden.get_node("Machine")
	for i in 120:
		if (machine.get(&"state") as Node).name == &"Walk":
			break
		await get_tree().physics_frame
	return warden


# Seed MOSS's arena on floor 3, open, the hero in a corner out of the
# Warden's sight.
func _arena() -> Node3D:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	_game().call(&"set_seed_text", "MOSS")
	_game().call(&"go_down")
	_game().call(&"go_down")
	var plan: Object = _game().call(&"floor_plan", 3)
	var kinds: Dictionary = plan.get(&"kinds")
	var at := Vector2i(-1, -1)
	for cell: Vector2i in kinds:
		if kinds[cell] == STAIRS:
			at = cell
	var dungeon := await _seeded_dungeon("MOSS", at, false)
	(dungeon.get_node("Hero") as Node3D).call(&"place", Vector3(1.5, 0, 7.5), Vector3.FORWARD)
	return dungeon


# A run with this seed, in this room, with the dungeon open.
func _seeded_dungeon(seed_text: String, at: Vector2i, fresh := true) -> Node3D:
	if fresh:
		get_tree().root.get_node("Saves").call(&"new_run", 1)
		_game().call(&"set_seed_text", seed_text)
	_game().call(&"set_room", at)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	for i in 2:
		await get_tree().physics_frame
	return dungeon


# The foes the room holds, not queued to go.
func _room_foes(dungeon: Node) -> Array[Node]:
	var foes: Array[Node] = []
	for node in dungeon.get_node("Room").find_children("*", "", true, false):
		if node.is_in_group(&"foes") and not node.is_queued_for_deletion():
			foes.append(node)
	return foes


# What fills a room of a seed: each foe's scene and where it stands.
func _foes_in(seed_text: String, at: Vector2i) -> Array[String]:
	var dungeon := await _seeded_dungeon(seed_text, at)
	var found: Array[String] = []
	for foe in _room_foes(dungeon):
		var spot := _flat((foe as Node3D).position).snapped(Vector2(0.5, 0.5))
		found.append("%s at %s" % [foe.scene_file_path.get_file(), spot])
	_close(dungeon)
	return found


func _plan(seed_text: String, on_floor: int) -> Object:
	_game().call(&"set_seed_text", seed_text)
	return _game().call(&"floor_plan", on_floor)


func _check_plan(plan: Object, templates: PackedStringArray) -> String:
	var kinds: Dictionary = plan.get(&"kinds")
	var doors: Dictionary = plan.get(&"doors")
	var picks: Dictionary = plan.get(&"templates")
	var start: Vector2i = plan.get(&"start")
	if start != Vector2i(2, 2) or kinds.get(start, -1) != START:
		return "the start should be the middle room, (2, 2)"
	if kinds.size() < 7 or kinds.size() > 9:
		return "a floor has seven to nine rooms, not %d" % kinds.size()
	var counts := [0, 0, 0, 0, 0]
	for at: Vector2i in kinds:
		if at.x < 0 or at.y < 0 or at.x > 4 or at.y > 4:
			return "room %s is off the 5 x 5 grid" % at
		counts[kinds[at]] += 1
		if not picks.has(at) or not picks[at] in templates:
			return "room %s should have a template from scenes/rooms" % at
		if not doors.has(at):
			return "room %s has no doors entry" % at
		for side in 4:
			if doors[at] & (1 << side) == 0:
				continue
			var next: Vector2i = at + STEPS[side]
			if not kinds.has(next):
				return "room %s has a door to %s, where there is no room" % [at, next]
			if doors[next] & (1 << ((side + 2) % 4)) == 0:
				return "room %s has a door to %s, but not the other way" % [at, next]
	if counts[START] != 1 or counts[KEY] != 1 or counts[CHEST] != 1 or counts[STAIRS] != 1:
		return "one start, key, chest and stairs room each, not %s" % [counts]
	if counts[FIGHT] < 3 or counts[FIGHT] > 5:
		return "three to five fight rooms, not %d" % counts[FIGHT]
	var reached := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for side in 4:
			var next: Vector2i = at + STEPS[side]
			if doors[at] & (1 << side) != 0 and not reached.has(next):
				reached[next] = true
				queue.append(next)
	if reached.size() != kinds.size():
		return "only %d of %d rooms can be reached from the start" % [reached.size(), kinds.size()]
	for at: Vector2i in kinds:
		if kinds[at] == STAIRS:
			var count := 0
			for side in 4:
				count += 1 if doors[at] & (1 << side) != 0 else 0
			if count != 1:
				return "the stairs room should have one door, for the lock, not %d" % count
	return ""


# Presses an action for a frame, as a tap does.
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


func _key(keyboard: Node, label: String) -> Button:
	for button in keyboard.find_children("*", "Button", true, false):
		if (button as Button).text == label:
			return button
	return null


# The achievement in Achievements.LIST with this id, or null.
func _achievement(id: StringName) -> Resource:
	for achievement: Resource in get_tree().root.get_node("Achievements").get(&"LIST"):
		if achievement.get(&"id") == id:
			return achievement
	return null


# True if the achievement with this id is listed and unlocked.
func _unlocked(id: StringName) -> bool:
	var achievement := _achievement(id)
	return achievement != null and get_tree().root.get_node("Achievements").call(&"is_unlocked", achievement)

func _game() -> Node:
	return get_tree().root.get_node("Game")


func _close(node: Node) -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# The templates: every scene in scenes/rooms.
func _templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR + "/" + file)
	return paths


func _flat(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)
