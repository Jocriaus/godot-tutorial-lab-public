# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 9 to 11): the delivery run. Like test_part1.gd, they
# reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const WORLD_SCENE := "res://scenes/world.tscn"
const TILES_PATH := "res://scenes/town_tiles.tres"
const TREE_SCENE := "res://scenes/tree.tscn"
# The town's sheets in any season: the lesson uses summer, and the exercises
# swap in another season with the same layout.
const GROUND_SHEET := "res://assets/art/town_ground_"
const WALLS_SHEET := "res://assets/art/town_walls_"
const PROPS_SHEET := "res://assets/art/town_props_"
const MAP_CELLS := Rect2i(0, 0, 40, 24)

# The tiles the lesson names, by their cell in town_walls_summer.png.
const ROOF_TILES := {
	"roof_top_l": Vector2i(0, 0), "roof_top_m": Vector2i(1, 0), "roof_top_r": Vector2i(2, 0),
	"roof_mid_l": Vector2i(0, 1), "roof_mid_m": Vector2i(1, 1), "roof_mid_r": Vector2i(2, 1),
	"roof_eave_l": Vector2i(0, 2), "roof_eave_m": Vector2i(1, 2), "roof_eave_r": Vector2i(2, 2),
}
const SOLID_TILES := {
	"wall_left": Vector2i(0, 3), "wall_mid": Vector2i(1, 3), "wall_right": Vector2i(2, 3),
	"wall_window": Vector2i(3, 3), "door_top": Vector2i(4, 3),
	"wall_base_left": Vector2i(0, 4), "wall_base_mid": Vector2i(1, 4),
	"wall_base_right": Vector2i(2, 4), "door": Vector2i(4, 4),
	"fence_h": Vector2i(3, 2), "fence_v": Vector2i(4, 2), "fence_post": Vector2i(3, 4),
}
# Each house tile's Y Sort Origin: its distance in pixels from the house's
# base row, so the whole house sorts where it stands on the ground.
const Y_SORT_ORIGINS := {
	Vector2i(0, 0): 64, Vector2i(1, 0): 64, Vector2i(2, 0): 64,
	Vector2i(0, 1): 48, Vector2i(1, 1): 48, Vector2i(2, 1): 48,
	Vector2i(0, 2): 32, Vector2i(1, 2): 32, Vector2i(2, 2): 32,
	Vector2i(0, 3): 16, Vector2i(1, 3): 16, Vector2i(2, 3): 16, Vector2i(3, 3): 16, Vector2i(4, 3): 16,
}
const BASE_TILES: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4), Vector2i(4, 4)]
const DOOR := Vector2i(4, 4)
const PARCEL_SCENE := "res://scenes/parcel.tscn"
const MAILBOX_SCENE := "res://scenes/mailbox.tscn"
const COLOURS: Array[String] = ["red", "blue", "green", "gold"]
const TEST_SAVES := "user://test_saves"
const HUD_SCRIPT := "res://scripts/hud.gd"
const END_SCENE := "res://scenes/end_screen.tscn"
const TITLE_SCENE := "res://scenes/title.tscn"

# Game's state while a test's world is open; _close_world puts it back.
var _state_before: Variant = null


# Step 9: the town --------------------------------------------------------

func test_s09_tileset() -> Variant:
	var tile_set := load(TILES_PATH) as TileSet if ResourceLoader.exists(TILES_PATH) else null
	if tile_set == null:
		return "%s is missing: save the Ground layer's TileSet there" % TILES_PATH
	if tile_set.tile_size != Vector2i(16, 16):
		return "the TileSet's Tile Size is %s, expected (16, 16)" % tile_set.tile_size
	if tile_set.get_physics_layers_count() < 1:
		return "the TileSet has no physics layer: add one under Physics Layers"
	var ground := _source(tile_set, GROUND_SHEET)
	var walls := _source(tile_set, WALLS_SHEET)
	if ground == null or walls == null:
		return "the TileSet needs an atlas for town_ground_summer.png and one for town_walls_summer.png"
	for tile_name: String in SOLID_TILES:
		if _collision_count(walls, SOLID_TILES[tile_name]) == 0:
			return "%s has no collision: paint Physics Layer 0 on it" % tile_name
	for tile_name: String in ROOF_TILES:
		if _collision_count(walls, ROOF_TILES[tile_name]) > 0:
			return "%s has collision; roofs must stay walkable so the courier can go behind a house" % tile_name
	for i in ground.get_tiles_count():
		if _collision_count(ground, ground.get_tile_id(i)) > 0:
			return "a ground tile at %s has collision; only walls and fences are solid" % ground.get_tile_id(i)
	for coords: Vector2i in Y_SORT_ORIGINS:
		var origin := walls.get_tile_data(coords, 0).y_sort_origin if walls.has_tile(coords) else -1
		if origin != Y_SORT_ORIGINS[coords]:
			return "the walls tile at %s has Y Sort Origin %d, expected %d" % [coords, origin, Y_SORT_ORIGINS[coords]]
	return ""


func test_s09_world_layers() -> Variant:
	var world := (load(WORLD_SCENE) as PackedScene).instantiate()
	var ground := world.get_node_or_null("Ground") as TileMapLayer
	var town := world.get_node_or_null("Town") as Node2D
	var walls := world.get_node_or_null("Town/Walls") as TileMapLayer
	var err := ""
	if ground == null or town == null or walls == null:
		err = "World needs a TileMapLayer named Ground, then a Node2D named Town holding a TileMapLayer named Walls"
	elif _tile_set_path(ground) != TILES_PATH or _tile_set_path(walls) != TILES_PATH:
		err = "Ground and Walls must both use %s" % TILES_PATH
	elif not town.y_sort_enabled or not walls.y_sort_enabled:
		err = "switch on Y Sort Enabled on Town and on Walls"
	elif world.get_node_or_null("Town/Courier") == null:
		err = "move the Courier into Town, so it sorts with the walls and trees"
	elif world.get_node_or_null("WallLeft") != null or world.get_node_or_null("WallRight") != null:
		err = "delete the test walls, WallLeft and WallRight"
	elif ground.get_used_rect() != MAP_CELLS:
		err = "the ground covers cells %s, expected %s: 40 by 24 cells from (0, 0)" % [
				ground.get_used_rect(), MAP_CELLS]
	else:
		var trees := 0
		for child in town.get_children():
			if child.scene_file_path == TREE_SCENE:
				trees += 1
		if trees < 4:
			err = "Town has %d trees, expected the map's 12 (instances of tree.tscn)" % trees
	world.free()
	return err


# A house sorts at its base row: each roof and wall tile's row plus its Y
# Sort Origin lands on the base row below it, so the courier behind a house
# is drawn under its roof and the courier in front of it over its walls.
func test_s09_houses_sort_at_their_base() -> Variant:
	var world := (load(WORLD_SCENE) as PackedScene).instantiate()
	var walls := world.get_node_or_null("Town/Walls") as TileMapLayer
	var err := ""
	if walls == null or walls.tile_set == null:
		err = "World has no Town/Walls layer with a TileSet"
	else:
		var source_id := _source_id(walls.tile_set, WALLS_SHEET)
		var doors := 0
		for cell in walls.get_used_cells():
			if walls.get_cell_source_id(cell) != source_id:
				continue
			var coords := walls.get_cell_atlas_coords(cell)
			if coords == DOOR:
				doors += 1
			if not Y_SORT_ORIGINS.has(coords):
				continue
			var base := cell
			while base.y < cell.y + 6 and not (walls.get_cell_source_id(base) == source_id
					and BASE_TILES.has(walls.get_cell_atlas_coords(base))):
				base.y += 1
			var origin := walls.get_cell_tile_data(cell).y_sort_origin
			if base.y == cell.y + 6 or cell.y * 16 + origin != base.y * 16:
				err = "the house tile at cell %s doesn't sort at its base row: is each house 5 rows tall?" % cell
				break
		if err == "" and doors < 4:
			err = "the Walls layer has %d doors, expected the 4 houses' doors" % doors
	world.free()
	return err


func test_s09_houses_stop_courier() -> Variant:
	var world := await _open_world()
	if world.get_node_or_null("Town/Walls") == null or world.get_node_or_null("Town/Courier") == null:
		_close_world(world)
		return "World needs Town/Walls and Town/Courier first (see test_s09_world_layers)"
	var walls := world.get_node("Town/Walls") as TileMapLayer
	var courier := world.get_node("Town/Courier") as Node2D
	var door := Vector2i(-1, -1)
	var source_id := _source_id(walls.tile_set, WALLS_SHEET)
	for cell in walls.get_used_cells():
		if walls.get_cell_source_id(cell) == source_id and walls.get_cell_atlas_coords(cell) == DOOR:
			door = cell
			break
	var err := ""
	if door == Vector2i(-1, -1):
		err = "the Walls layer has no door"
	else:
		# Stand just in front of the door and walk into the house.
		var front := (door.y + 1) * 16
		courier.position = Vector2(door.x * 16 + 8, front + 10)
		await _hold(&"move_up", 40)
		if courier.position.y < front:
			err = "the courier walked into the house (y %.1f, the wall ends at %d)" % [courier.position.y, front]
	_close_world(world)
	return err


func test_s09_fences_keep_courier_in() -> Variant:
	var world := await _open_world()
	if world.get_node_or_null("Town/Walls") == null or world.get_node_or_null("Town/Courier") == null:
		_close_world(world)
		return "World needs Town/Walls and Town/Courier first (see test_s09_world_layers)"
	var courier := world.get_node("Town/Courier") as Node2D
	courier.position = Vector2(40, 200)
	await _hold(&"move_left", 60)
	var x := courier.position.x
	courier.position = Vector2(328, 40)
	await _hold(&"move_up", 60)
	var y := courier.position.y
	_close_world(world)
	if x < 16.0:
		return "the courier walked through the left fence (x %.1f)" % x
	if y < 32.0:
		return "the courier walked through the top fence, on row 1 (y %.1f)" % y
	return ""


func test_s09_camera_limits_match_map() -> Variant:
	var world := await _open_world()
	if world.get_node_or_null("Town/Walls") == null or world.get_node_or_null("Town/Courier") == null:
		_close_world(world)
		return "World needs Town/Walls and Town/Courier first (see test_s09_world_layers)"
	var camera: Camera2D = null
	for child in world.get_node("Town/Courier").get_children():
		if child is Camera2D:
			camera = child
	var err := ""
	if camera == null:
		err = "the Courier scene needs a Camera2D"
	else:
		var limits := Rect2i(camera.limit_left, camera.limit_top,
				camera.limit_right - camera.limit_left, camera.limit_bottom - camera.limit_top)
		if limits != Rect2i(MAP_CELLS.position * 16, MAP_CELLS.size * 16):
			err = "the camera's limits are %s, expected the map's %s" % [
					limits, Rect2i(MAP_CELLS.position * 16, MAP_CELLS.size * 16)]
		elif not camera.is_current():
			err = "the courier's camera isn't the current camera"
	_close_world(world)
	return err


func test_s09_tree_scene() -> Variant:
	if not ResourceLoader.exists(TREE_SCENE):
		return "%s is missing" % TREE_SCENE
	var tree := (load(TREE_SCENE) as PackedScene).instantiate()
	var err := ""
	var sprite: Sprite2D = null
	var shape: CollisionShape2D = null
	for child in tree.get_children():
		if child is Sprite2D and (child as Sprite2D).texture != null \
				and _is_sheet((child as Sprite2D).texture.resource_path, PROPS_SHEET):
			sprite = child
		elif child is CollisionShape2D:
			shape = child
	if not (tree is StaticBody2D):
		err = "the tree's root must be a StaticBody2D"
	elif sprite == null or not sprite.region_enabled or sprite.region_rect != Rect2(96, 128, 48, 64):
		err = "the tree needs a Sprite2D showing town_props_summer.png with Region (96, 128, 48, 64)"
	elif sprite.offset != Vector2(0, -25):
		err = "the tree sprite's Offset is %s, expected (0, -25) so its trunk stands on the origin" % sprite.offset
	elif shape == null or shape.shape == null:
		err = "the tree needs a CollisionShape2D with a shape at its trunk"
	tree.free()
	return err


# Step 10: parcels and mailboxes ------------------------------------------

func test_s10_parcel_and_mailbox_scenes() -> Variant:
	for path: String in [PARCEL_SCENE, MAILBOX_SCENE]:
		if not ResourceLoader.exists(path):
			return "%s is missing" % path
	var parcel := (load(PARCEL_SCENE) as PackedScene).instantiate()
	var mailbox := (load(MAILBOX_SCENE) as PackedScene).instantiate()
	var err := ""
	if not (parcel is Area2D):
		err = "the parcel's root must be an Area2D, so the courier can walk onto it"
	elif not (mailbox is StaticBody2D):
		err = "the mailbox's root must be a StaticBody2D, so the courier can't walk through it"
	elif mailbox.get_node_or_null("Reach") is not Area2D:
		err = "the mailbox needs an Area2D child named Reach"
	elif not ("colour" in parcel) or not ("colour" in mailbox):
		err = "the parcel and the mailbox scripts need a colour property"
	elif not parcel.has_signal("picked_up") or not mailbox.has_signal("used"):
		err = "the parcel needs a picked_up signal and the mailbox a used signal"
	parcel.free()
	mailbox.free()
	return err


func test_s10_town_has_parcels_and_mailboxes() -> Variant:
	var world := await _open_world()
	var parcels := get_tree().get_nodes_in_group(&"parcels")
	var mailboxes := get_tree().get_nodes_in_group(&"mailboxes")
	var err := ""
	if parcels.size() != 8:
		err = "the town has %d parcels in the parcels group, expected 8" % parcels.size()
	elif mailboxes.size() != 4:
		err = "the town has %d mailboxes in the mailboxes group, expected 4" % mailboxes.size()
	else:
		for colour in COLOURS:
			var count := parcels.filter(func(p: Node) -> bool: return p.colour == colour).size()
			var boxes := mailboxes.filter(func(m: Node) -> bool: return m.colour == colour).size()
			if count != 2 or boxes != 1:
				err = "the town has %d %s parcels and %d %s mailboxes, expected 2 and 1" % [count, colour, boxes, colour]
				break
		for node: Node in parcels + mailboxes:
			if err != "":
				break
			var row := 0 if node in parcels else 64
			var sprite := node.get_node_or_null("Sprite") as Sprite2D
			var expected := Vector2(COLOURS.find(node.colour) * 48, row)
			if node.get_parent().name != "Town":
				err = "%s must be a child of Town, so it sorts with the courier" % node.name
			elif sprite == null or sprite.region_rect.position != expected:
				err = "%s is %s but its Sprite shows the picture at %s, expected %s" % [
						node.name, node.colour, str(sprite.region_rect.position) if sprite else "nothing", expected]
	_close_world(world)
	return err


func test_s10_walking_onto_parcel_picks_it_up() -> Variant:
	var world := await _open_world()
	if get_tree().get_nodes_in_group(&"parcels").is_empty():
		_close_world(world)
		return "the town has no parcels yet (see test_s10_town_has_parcels_and_mailboxes)"
	var parcel := _first_of(&"parcels", "gold")
	var parcel_name := String(parcel.name)
	var courier := world.get_node("Town/Courier") as Node2D
	courier.position = (parcel as Node2D).position
	for i in 4:
		await get_tree().physics_frame
	await get_tree().process_frame
	var state: Dictionary = _game().state
	var err := ""
	if is_instance_valid(parcel) and parcel.is_inside_tree():
		err = "the parcel is still there after the courier walked onto it"
	elif state["carried"] != ["gold"]:
		err = "Game.state[\"carried\"] is %s, expected [\"gold\"]" % [state["carried"]]
	elif state["collected"] != [parcel_name]:
		err = "Game.state[\"collected\"] is %s, expected [\"%s\"]" % [state["collected"], parcel_name]
	else:
		err = _hud_shows(world, 0, ["gold"])
	_close_world(world)
	return err


func test_s10_mailbox_takes_only_its_colour() -> Variant:
	var world := await _open_world()
	if get_tree().get_nodes_in_group(&"mailboxes").is_empty():
		_close_world(world)
		return "the town has no mailboxes yet (see test_s10_town_has_parcels_and_mailboxes)"
	var state: Dictionary = _game().state
	(state["carried"] as Array).append("red")
	(state["collected"] as Array).append(String(_first_of(&"parcels", "red").name))
	var courier := world.get_node("Town/Courier") as Node2D
	var err := ""
	courier.position = (_first_of(&"mailboxes", "blue") as Node2D).position + Vector2(0, 12)
	await _press_interact()
	if state["carried"] != ["red"]:
		err = "the blue mailbox took a red parcel"
	else:
		courier.position = (_first_of(&"mailboxes", "red") as Node2D).position + Vector2(0, 12)
		await _press_interact()
		if state["carried"] != []:
			err = "pressing interact at the red mailbox didn't deliver the red parcel (carried: %s)" % [state["carried"]]
		else:
			err = _hud_shows(world, 1, [])
	_close_world(world)
	return err


func test_s10_sounds_on_sfx_bus() -> Variant:
	var world := await _open_world()
	var err := ""
	for pair: Array in [["PickupSound", "sfx_pickup.wav"], ["DeliverSound", "sfx_deliver.wav"]]:
		var player := world.get_node_or_null(pair[0] as String) as AudioStreamPlayer
		if player == null:
			err = "World needs an AudioStreamPlayer named %s" % pair[0]
		elif player.stream == null or not player.stream.resource_path.ends_with(pair[1] as String):
			err = "%s must play assets/audio/%s" % pair
		elif player.bus != &"SFX":
			err = "%s plays on the %s bus, expected SFX" % [pair[0], player.bus]
		if err != "":
			break
	_close_world(world)
	return err


func test_s10_save_keeps_parcels() -> Variant:
	var game := _game()
	var saved := _use_test_saves()
	var world := await _open_world(false)
	if get_tree().get_nodes_in_group(&"parcels").is_empty():
		_close_world(world)
		_restore_saves(saved)
		return "the town has no parcels yet (see test_s10_town_has_parcels_and_mailboxes)"
	var parcel := _first_of(&"parcels", "green")
	var parcel_name := String(parcel.name)
	(world.get_node("Town/Courier") as Node2D).position = (parcel as Node2D).position
	for i in 4:
		await get_tree().physics_frame
	var ok: bool = game.save_run() == OK
	_close_world(world)
	var err := ""
	if not ok:
		err = "Game.save_run() failed"
	else:
		game.new_run(1)
		game.load_run(1)
		world = await _open_world(false)
		var names := get_tree().get_nodes_in_group(&"parcels").filter(
				func(p: Node) -> bool: return not p.is_queued_for_deletion()).map(
				func(p: Node) -> String: return String(p.name))
		await get_tree().process_frame
		if parcel_name in names:
			err = "after loading, the collected parcel %s is back in the town" % parcel_name
		elif names.size() != 7:
			err = "after loading, the town has %d parcels, expected 7" % names.size()
		else:
			err = _hud_shows(world, 0, ["green"])
		_close_world(world)
	_restore_saves(saved)
	return err


func test_s10_hud_fits_large_text() -> Variant:
	var world := await _open_world()
	var hud := world.get_node_or_null("Hud")
	if hud == null or hud.get_node_or_null("Bar") == null:
		_close_world(world)
		return "World needs the Hud scene, with its Bar"
	var theme := load("res://assets/ui/ui_kit.tres") as Theme
	var size_before := theme.default_font_size
	theme.default_font_size = 20
	hud.call("show_parcels", ["red", "red", "blue", "blue", "green", "green", "gold", "gold"], 0, 8)
	await get_tree().process_frame
	await get_tree().process_frame
	var bar := hud.get_node("Bar") as Control
	var label := hud.find_child("Delivered", true, false) as Label
	var right := bar.get_global_rect().end.x
	var font_size := label.get_theme_font_size(&"font_size")
	theme.default_font_size = size_before
	_close_world(world)
	if font_size != 20:
		return "the HUD's text doesn't grow with Large text: its font size stayed %d (give Bar the ui_kit theme)" % font_size
	if right > 320:
		return "with Large text and 8 parcels carried, the HUD bar is %d pixels wide and runs off the 320-pixel screen" % right
	return ""


# Step 11: the day clock, win and lose -------------------------------------

func test_s11_clock_text() -> Variant:
	var hud_script := load(HUD_SCRIPT) as Script
	var names := hud_script.get_script_method_list().map(func(m: Dictionary) -> String: return m["name"])
	if "clock_text" not in names:
		return "hud.gd needs a static function clock_text(seconds)"
	for case: Array in [[180.0, "3:00"], [125.0, "2:05"], [59.2, "1:00"], [0.4, "0:01"], [0.0, "0:00"]]:
		var got: Variant = hud_script.call("clock_text", case[0])
		if got != case[1]:
			return "clock_text(%s) gave \"%s\", expected \"%s\"" % [case[0], got, case[1]]
	return ""


func test_s11_day_clock_on_hud() -> Variant:
	var world := await _open_world()
	var timer := world.get_node_or_null("DayTimer") as Timer
	var hud := world.get_node_or_null("Hud")
	var time := hud.find_child("Time", true, false) as Label if hud else null
	# The lesson's day is 180 seconds; an exercise changes DAY_LENGTH, so the
	# test follows the game's own value.
	var day: Variant = _game().get("DAY_LENGTH")
	var err := ""
	if not (day is float) or day <= 0.0:
		err = "Game needs a DAY_LENGTH, the day's length in seconds: 180.0"
	elif _game().default_state().get("time_left") != day:
		err = "a new run's state needs \"time_left\": DAY_LENGTH, the whole day"
	elif timer == null:
		err = "World needs a Timer named DayTimer"
	elif not timer.one_shot:
		err = "DayTimer must be One Shot: the day ends once"
	elif timer.is_stopped() or timer.time_left <= day - 5.0 or timer.time_left > day:
		err = "DayTimer should be running from %d seconds, but has %.1f left" % [day, timer.time_left]
	elif time == null:
		err = "the HUD needs a Label named Time"
	else:
		await get_tree().process_frame
		var start := "%d:%02d" % [floori(day / 60.0), int(day) % 60]
		if time.text != start:
			err = "the HUD's clock reads \"%s\" as the day starts, expected \"%s\"" % [time.text, start]
	_close_world(world)
	return err


func test_s11_pause_stops_clock() -> Variant:
	var world := await _open_world()
	var timer := world.get_node_or_null("DayTimer") as Timer
	if timer == null:
		_close_world(world)
		return "World needs a Timer named DayTimer"
	get_tree().paused = true
	var before := timer.time_left
	await get_tree().create_timer(0.3, true).timeout
	var after := timer.time_left
	_close_world(world)
	if after < before:
		return "the day clock ran while the game was paused (%.2f s went by)" % (before - after)
	return ""


func test_s11_save_keeps_time() -> Variant:
	var game := _game()
	var saved := _use_test_saves()
	var world := await _open_world(false)
	var err := ""
	if world.get_node_or_null("DayTimer") == null:
		err = "World needs a Timer named DayTimer"
	else:
		(world.get_node("DayTimer") as Timer).start(100.0)
		world.get_node("PauseMenu").emit_signal(&"save_requested")
		_close_world(world)
		game.new_run(1)
		game.load_run(1)
		world = await _open_world(false)
		var left := (world.get_node("DayTimer") as Timer).time_left
		await get_tree().process_frame
		var time := world.get_node("Hud").find_child("Time", true, false) as Label
		if left > 100.0 or left < 98.0:
			err = "a run saved with 100 seconds left loaded with %.1f left" % left
		elif time.text != "1:40":
			err = "after loading, the HUD's clock reads \"%s\", expected \"1:40\"" % time.text
	_close_world(world)
	_restore_saves(saved)
	return err


func test_s11_delivering_every_parcel_wins() -> Variant:
	var world := await _open_world()
	if world.get_node_or_null("DayTimer") == null or get_tree().get_nodes_in_group(&"mailboxes").is_empty():
		_close_world(world)
		return "World needs its DayTimer, parcels and mailboxes first"
	# Seven parcels are delivered and the courier carries the eighth, red.
	var state: Dictionary = _game().state
	state["collected"] = get_tree().get_nodes_in_group(&"parcels").map(func(p: Node) -> String: return String(p.name))
	state["carried"] = ["red"]
	var courier := world.get_node("Town/Courier") as Node2D
	courier.position = (_first_of(&"mailboxes", "red") as Node2D).position + Vector2(0, 12)
	await _press_interact()
	var err := await _expect_end_screen("All delivered!", "to spare")
	_close_world(world)
	return err


func test_s11_time_out_loses() -> Variant:
	var world := await _open_world()
	if world.get_node_or_null("DayTimer") == null:
		_close_world(world)
		return "World needs a Timer named DayTimer"
	(world.get_node("DayTimer") as Timer).start(0.05)
	var err := await _expect_end_screen("The day is over", "0 of 8 parcels delivered.")
	_close_world(world)
	return err


func test_s11_day_end_leaves_save() -> Variant:
	var game := _game()
	var saved := _use_test_saves()
	var world := await _open_world(false)
	var err := ""
	if world.get_node_or_null("DayTimer") == null:
		err = "World needs a Timer named DayTimer"
	else:
		world.get_node("PauseMenu").emit_signal(&"save_requested")
		var before := FileAccess.get_file_as_string(game.slot_path(1))
		(world.get_node("DayTimer") as Timer).start(0.05)
		var end := await _wait_for_scene(END_SCENE)
		if end == null:
			err = "the end screen didn't open when the day ran out"
		elif FileAccess.get_file_as_string(game.slot_path(1)) != before:
			err = "the end of the day changed the save; it should be left as it was"
		elif not game.has_any_save():
			err = "after the day ended, Game.has_any_save() is false"
		_close(end)
	_close_world(world)
	_restore_saves(saved)
	return err


func _source(tile_set: TileSet, sheet: String) -> TileSetAtlasSource:
	var id := _source_id(tile_set, sheet)
	return tile_set.get_source(id) as TileSetAtlasSource if id >= 0 else null


func _source_id(tile_set: TileSet, sheet: String) -> int:
	for i in tile_set.get_source_count():
		var id := tile_set.get_source_id(i)
		var atlas := tile_set.get_source(id) as TileSetAtlasSource
		if atlas != null and atlas.texture != null and _is_sheet(atlas.texture.resource_path, sheet):
			return id
	return -1


# Whether a texture is one season of a town sheet: "town_props_winter.png" is
# a "res://assets/art/town_props_" sheet.
func _is_sheet(path: String, sheet: String) -> bool:
	return path.begins_with(sheet) and path.ends_with(".png")


func _collision_count(atlas: TileSetAtlasSource, coords: Vector2i) -> int:
	if not atlas.has_tile(coords):
		return 0
	return atlas.get_tile_data(coords, 0).get_collision_polygons_count(0)


func _tile_set_path(layer: TileMapLayer) -> String:
	return layer.tile_set.resource_path if layer.tile_set != null else ""


# Opens the world on a new run (unless fresh is false: then on the run in
# Game.state as it is), so earlier tests' parcels don't carry over.
func _open_world(fresh := true) -> Node:
	var game := _game()
	if game != null and fresh:
		_state_before = game.state
		game.state = game.default_state()
	var world := (load(WORLD_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(world)
	get_tree().current_scene = world
	await get_tree().process_frame
	await get_tree().physics_frame
	return world


func _close_world(world: Variant) -> void:
	get_tree().paused = false
	if is_instance_valid(world):
		(world as Node).free()
	if _state_before != null:
		_game().state = _state_before
		_state_before = null


func _game() -> Node:
	return get_tree().root.get_node_or_null("Game")


# The first parcel or mailbox of a colour in the open world.
func _first_of(group: StringName, colour: String) -> Node:
	for node in get_tree().get_nodes_in_group(group):
		if node.colour == colour and not node.is_queued_for_deletion():
			return node
	return null


# Presses interact as the player would, then lets the world react.
func _press_interact() -> void:
	for i in 4:
		await get_tree().physics_frame
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = &"interact"
		event.pressed = pressed
		get_tree().root.push_input(event)
	await get_tree().process_frame


# "" if the HUD shows the delivered count out of 8 and a picture for each
# carried parcel, in order; otherwise what's wrong.
func _hud_shows(world: Node, delivered: int, carried: Array) -> String:
	var hud := world.get_node_or_null("Hud")
	var label := hud.find_child("Delivered", true, false) as Label if hud else null
	var row := hud.find_child("Carried", true, false) if hud else null
	if label == null or row == null:
		return "World needs the Hud scene, with a Label named Delivered and an HBoxContainer named Carried"
	if label.text != "Delivered %d/8" % delivered:
		return "the HUD says \"%s\", expected \"Delivered %d/8\"" % [label.text, delivered]
	var pictures := row.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion())
	if pictures.size() != carried.size():
		return "the HUD shows %d carried parcels, expected %d" % [pictures.size(), carried.size()]
	for i in carried.size():
		var texture := (pictures[i] as TextureRect).texture as AtlasTexture
		var x := COLOURS.find(carried[i] as String) * 48 + 17
		if texture == null or texture.region.position.x != x:
			return "the HUD's carried parcel %d isn't the %s parcel" % [i + 1, carried[i]]
	return ""


# Waits for the end screen, checks its heading and message, then presses
# Back to Title with the focused button, as a keyboard or controller would,
# and checks that the title opens. "" if all is well.
func _expect_end_screen(heading: String, message_part: String) -> String:
	var end := await _wait_for_scene(END_SCENE)
	if end == null:
		var current := get_tree().current_scene
		return "the end screen didn't open (the current scene is %s)" % (current.scene_file_path if current else "nothing")
	var err := ""
	var heading_label := end.find_child("Heading", true, false) as Label
	var message_label := end.find_child("Message", true, false) as Label
	var focused := end.get_viewport().gui_get_focus_owner()
	if heading_label == null or heading_label.text != heading:
		err = "the end screen's Heading reads \"%s\", expected \"%s\"" % [heading_label.text if heading_label else "nothing", heading]
	elif message_label == null or not message_label.text.contains(message_part):
		err = "the end screen's Message reads \"%s\", expected it to contain \"%s\"" % [message_label.text if message_label else "nothing", message_part]
	elif focused == null or focused.name != "ToTitle":
		err = "Back to Title should have the focus, so a keyboard or controller can press it"
	else:
		await _press(&"ui_accept")
		var title := await _wait_for_scene(TITLE_SCENE, 1.0)
		if title == null:
			err = "Back to Title didn't open the title"
		_close(title)
	_close(end)
	return err


# Waits up to a few seconds for the current scene to become the one at
# path, and returns it; null if it doesn't.
func _wait_for_scene(path: String, seconds := 6.0) -> Node:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		var current := get_tree().current_scene
		if current != null and current.scene_file_path == path:
			return current
	return null


# Presses and releases an action, as the player would.
func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		get_tree().root.push_input(event)
		await get_tree().process_frame


func _close(scene: Variant) -> void:
	if is_instance_valid(scene):
		(scene as Node).free()


# Points Game at an empty test folder and a new run in slot 1, so tests never
# read or change the player's own saves. Returns what to put back.
func _use_test_saves() -> Dictionary:
	var game := _game()
	var saved := {"save_dir": game.save_dir, "slot": game.slot, "state": game.state}
	game.save_dir = TEST_SAVES
	_remove_test_saves()
	game.new_run(1)
	return saved


func _restore_saves(saved: Dictionary) -> void:
	var game := _game()
	_remove_test_saves()
	game.save_dir = saved["save_dir"]
	game.slot = saved["slot"]
	game.state = saved["state"]


func _remove_test_saves() -> void:
	var dir := ProjectSettings.globalize_path(TEST_SAVES)
	if not DirAccess.dir_exists_absolute(dir):
		return
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))
	DirAccess.remove_absolute(dir)


func _hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	for i in frames:
		await get_tree().physics_frame
	Input.action_release(action)
