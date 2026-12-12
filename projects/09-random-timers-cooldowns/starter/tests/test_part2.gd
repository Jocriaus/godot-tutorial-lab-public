# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 8 to 17): a day on the farm.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const FARM_SCENE := "res://scenes/farm.tscn"
const TILES := "res://scenes/farm_tiles.tres"
const INSIDE_TILES := "res://scenes/inside_tiles.tres"
const ROOM_SCENE := "res://scenes/maps/farmhouse_inside.tscn"
const CHURCH_ROOM := "res://scenes/maps/church_inside.tscn"
const CHURCH := "res://scenes/places/church.tscn"
const FIELD := "res://scenes/places/field.tscn"
const HEN := "res://scenes/hen.tscn"
const HEN_HOUSE := "res://scenes/places/hen_house.tscn"
const TEST_SAVES := "user://test_saves"


# Step 8: delta time and the day clock ----------------------------------------

# 60 game minutes take 15 seconds of frames, whatever the frame rate.
func test_s08_an_hour_takes_15_seconds_at_any_rate() -> Variant:
	var game := _game()
	_new_week()
	game.set(&"running", true)
	for fps: int in [30, 60, 144]:
		game.call(&"set_minute", 360.0)
		for frame in 15 * fps:
			game.call(&"_process", 1.0 / fps)
		var minute: float = game.call(&"minute")
		if absf(minute - 420.0) > 0.01:
			game.set(&"running", false)
			return "15 seconds of frames at %d fps took the clock from 06:00 to %s, not 07:00" % [
					fps, game.call(&"clock_text", minute)]
	game.set(&"running", false)
	return ""


func test_s08_clock_stands_still_off_the_farm() -> Variant:
	var game := _game()
	_new_week()
	game.call(&"_process", 1.0)
	var minute: float = game.call(&"minute")
	return "" if minute == 360.0 else "with no farm running, a second moved the clock to minute %s" % minute


# The farm runs the clock, a pause stops it, and leaving the farm stops it.
func test_s08_farm_runs_the_clock_and_pause_stops_it() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var start: float = _game().call(&"minute")
	await get_tree().create_timer(1.0).timeout
	var ran: float = _game().call(&"minute") - start
	get_tree().paused = true
	var held: float = _game().call(&"minute")
	await get_tree().create_timer(0.5, true).timeout
	var moved_paused: float = _game().call(&"minute") - held
	get_tree().paused = false
	var label := (farm.get_node("HUD/Clock/Row/Time") as Label).text
	_close(farm)
	var after_close: bool = _game().get(&"running")
	if ran < 3.0 or ran > 5.0:
		return "a second on the farm moved the clock %.2f minutes, expected about 4" % ran
	if moved_paused != 0.0:
		return "the clock moved %.2f minutes while the game was paused" % moved_paused
	if label != _game().call(&"clock_text", held):
		return "the HUD's clock reads %s, not the time %s" % [label, _game().call(&"clock_text", held)]
	if after_close:
		return "leaving the farm should set Game.running back to false"
	return ""


# Step 9: inside the farmhouse ------------------------------------------------

func test_s09_inside_tiles() -> Variant:
	var tiles := load(INSIDE_TILES) as TileSet
	if tiles == null:
		return "no TileSet at %s" % INSIDE_TILES
	if tiles.tile_size != Vector2i(16, 16) or tiles.get_physics_layers_count() < 1:
		return "the inside TileSet needs 16 x 16 tiles and a physics layer"
	if tiles.get_source_count() < 2:
		return "the inside TileSet needs two atlases: tiles_inside and furniture"
	var walls := tiles.get_source(0) as TileSetAtlasSource
	var furniture := tiles.get_source(1) as TileSetAtlasSource
	if walls == null or not walls.texture.resource_path.ends_with("tiles_inside.png"):
		return "source 0 should be tiles_inside.png"
	if furniture == null or furniture.texture_region_size != Vector2i(32, 32):
		return "source 1 should be furniture.png in 32 x 32 regions"
	# Wall caps and faces block; floors and the mat don't; the bed blocks,
	# the rug doesn't.
	var checks := [[walls, Vector2i(1, 0), true], [walls, Vector2i(1, 4), true],
			[walls, Vector2i(5, 0), false], [walls, Vector2i(7, 0), false],
			[furniture, Vector2i(0, 0), true], [furniture, Vector2i(0, 1), false]]
	for check: Array in checks:
		var source := check[0] as TileSetAtlasSource
		var data := source.get_tile_data(check[1], 0)
		if data == null:
			return "the inside TileSet has no tile at %s" % check[1]
		var blocks := data.get_collision_polygons_count(0) > 0
		if blocks != check[2]:
			return "tile %s of %s should %s" % [check[1], source.texture.resource_path.get_file(),
					"block" if check[2] else "not block"]
	var bed := furniture.get_tile_data(Vector2i(0, 0), 0)
	if bed.texture_origin != Vector2i(0, 7) or bed.y_sort_origin != 7:
		return "the 32 x 32 furniture needs Texture Origin (0, 7) and Y Sort Origin 7"
	return ""


func test_s09_farmhouse_room() -> Variant:
	var packed := load(ROOM_SCENE) as PackedScene
	if packed == null:
		return "no scene at %s" % ROOM_SCENE
	var room := packed.instantiate() as Node2D
	var err := ""
	if room.get_script() == null or (room.get_script() as Script).resource_path != "res://scripts/map.gd":
		err = "the farmhouse room needs map.gd"
	elif not room.y_sort_enabled:
		err = "the farmhouse room needs Y Sort Enabled"
	elif room.get(&"size") != Vector2i(320, 180):
		err = "the farmhouse room's size should be 320 x 180, one screen"
	else:
		for spec: Array in [["Floor", -3], ["Walls", -3], ["Furniture", 0]]:
			var layer := room.get_node_or_null(String(spec[0])) as TileMapLayer
			if layer == null or layer.tile_set == null or layer.tile_set.resource_path != INSIDE_TILES:
				err = "the room needs a TileMapLayer %s using %s" % [spec[0], INSIDE_TILES]
				break
			if layer.z_index != spec[1]:
				err = "%s should have Z Index %d" % [spec[0], spec[1]]
				break
		if err == "" and not (room.get_node("Furniture") as TileMapLayer).y_sort_enabled:
			err = "Furniture needs Y Sort Enabled, so the farmer walks behind the bed"
		if err == "" and (room.get_node("Furniture") as TileMapLayer).get_used_cells().size() < 5:
			err = "the room's Furniture layer looks empty"
	var door: Node = null
	if err == "":
		door = room.call(&"door", &"front")
		if door == null:
			err = "the room needs a Door named front"
		elif door.get(&"to_map") != "outside" or door.get(&"to_door") != &"farmhouse":
			err = "the room's front door should lead to outside, door farmhouse"
		elif (door.get(&"exit") as Vector2).y >= 0.0:
			err = "the room's door is in its bottom wall: its Exit should point up, into the room"
	room.free()
	return err


func test_s09_door_shape_finds_only_the_farmer() -> Variant:
	var door := (load("res://scenes/door.tscn") as PackedScene).instantiate() as Area2D
	var err := ""
	if door.collision_layer != 0 or door.collision_mask != 2:
		err = "the Door should be on no layer and mask only layer 2, farmer (it is %d / %d)" % [
				door.collision_layer, door.collision_mask]
	elif door.get_node_or_null("Shape") == null:
		err = "the Door needs a CollisionShape2D named Shape"
	elif not door.is_connected(&"body_entered", Callable(door, &"_on_body_entered")):
		err = "connect the Door's body_entered to _on_body_entered in the Node dock"
	door.free()
	return err


func test_s09_new_week_starts_at_the_farmhouse_door() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	var map: Node = farm.get(&"map")
	var map_name := String(map.name) if map != null else "nothing"
	var first := farm.get_node("World").get_child(0) == map
	var at := farmer.position
	var limit := (farmer.get_node("Camera") as Camera2D).limit_right
	_close(farm)
	if map_name != "Outside":
		return "a new week should show the Outside map, not %s" % map_name
	if not first:
		return "the map should be the World's first child, under the farmer"
	if at.distance_to(Vector2(232, 226)) > 0.5:
		return "a new week should start the farmer at the farmhouse door's exit (232, 226), not %s" % at
	if limit != 1024:
		return "outside, the camera's right limit should be the map's 1024, not %d" % limit
	return ""


# Walking up into the farmhouse door fades to black and shows the room;
# walking down out of the room's door comes back outside below the door.
func test_s09_doors_go_in_and_out() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	var black := farm.get_node("Fade/Black") as ColorRect
	await _hold([&"move_up"], 20)
	var darkest := black.color.a
	for i in 60:
		await get_tree().process_frame
		darkest = maxf(darkest, black.color.a)
	await get_tree().create_timer(0.6).timeout
	var inside: Node = farm.get(&"map")
	var maps_in_world := farm.get_node("World").get_children().filter(
			func(n: Node) -> bool: return n.has_method(&"door")).size()
	var at := farmer.position
	var limit := (farmer.get_node("Camera") as Camera2D).limit_right
	var map_saved: Variant = _game().call(&"map")
	var faded_back := black.color.a
	var err := ""
	if inside == null or inside.name != "FarmhouseInside":
		err = "walking up into the farmhouse door should show FarmhouseInside, not %s" % inside
	elif darkest < 0.8 or faded_back > 0.01:
		err = "the screen should fade to black and back (darkest %.2f, now %.2f)" % [darkest, faded_back]
	elif maps_in_world != 1:
		err = "after the fade the World should hold one map, not %d" % maps_in_world
	elif at.distance_to(Vector2(152, 152)) > 0.5 or farmer.get(&"facing") != "up":
		err = "the farmer should come in at (152, 152) facing up, not %s facing %s" % [at, farmer.get(&"facing")]
	elif limit != 320:
		err = "inside, the camera's right limit should be the room's 320, not %d" % limit
	elif map_saved != "farmhouse_inside":
		err = "Game.map() should say farmhouse_inside, not %s" % map_saved
	if err == "":
		await _hold([&"move_down"], 30)
		await get_tree().create_timer(0.8).timeout
		var outside: Node = farm.get(&"map")
		at = farmer.position
		if outside == null or outside.name != "Outside":
			err = "walking down out of the room's door should show Outside, not %s" % outside
		elif at.distance_to(Vector2(232, 226)) > 0.5 or farmer.get(&"facing") != "down":
			err = "the farmer should come out at (232, 226) facing down, not %s facing %s" % [at, farmer.get(&"facing")]
	_close(farm)
	return err


# A save inside the farmhouse puts Continue back inside.
func test_s09_continue_inside_the_farmhouse() -> Variant:
	var saves := _saves()
	_write_json(TEST_SAVES + "/slot_2.json", {"version": 1,
			"state": {"map": "farmhouse_inside", "spot": [200.0, 120.0], "facing": "left"}})
	var loaded: bool = saves.call(&"load_run", 2)
	var farm := await _open_farm()
	var map: Node = farm.get(&"map")
	var map_name := String(map.name) if map != null else "nothing"
	var at := (farm.get_node("World/Farmer") as Node2D).position
	_close(farm)
	if not loaded:
		return "the test save didn't load"
	if map_name != "FarmhouseInside" or at.distance_to(Vector2(200, 120)) > 0.5:
		return "Continue from a save inside should show the farmhouse with the farmer at (200, 120), not %s at %s" % [map_name, at]
	return ""


# Step 10: nights and the calendar --------------------------------------------

func test_s10_clock_announces_hours_and_stops_at_midnight() -> Variant:
	var game := _game()
	_new_week()
	var hours: Array[int] = []
	var ends := [0]
	var on_hour := func(hour: int) -> void: hours.append(hour)
	var on_end := func() -> void: ends[0] += 1
	game.connect(&"hour_changed", on_hour)
	game.connect(&"day_ended", on_end)
	game.call(&"set_minute", 419.0)
	game.call(&"set_minute", 421.0)
	# One jump over two hours still announces both.
	game.call(&"set_minute", 545.0)
	game.call(&"set_minute", 1430.0)
	hours.clear()
	game.call(&"set_minute", 1500.0)
	game.set(&"running", true)
	game.call(&"_process", 5.0)
	game.set(&"running", false)
	var minute: float = game.call(&"minute")
	game.disconnect(&"hour_changed", on_hour)
	game.disconnect(&"day_ended", on_end)
	if hours != [24]:
		return "going from 23:50 to past midnight should announce hour 24 once, not %s" % [hours]
	if ends[0] != 1:
		return "day_ended should come once at 24:00, not %d times" % ends[0]
	if minute != 1440.0:
		return "the clock should stop at 24:00 (minute 1440), not %s" % minute
	return ""


func test_s10_hours_in_order() -> Variant:
	var game := _game()
	_new_week()
	var hours: Array[int] = []
	var on_hour := func(hour: int) -> void: hours.append(hour)
	game.connect(&"hour_changed", on_hour)
	game.call(&"set_minute", 419.0)
	game.call(&"set_minute", 421.0)
	game.call(&"set_minute", 545.0)
	game.disconnect(&"hour_changed", on_hour)
	return "" if hours == [7, 8, 9] else "06:59 to 07:01 to 09:05 should announce hours 7, 8, 9, not %s" % [hours]


func test_s10_start_day() -> Variant:
	var game := _game()
	_new_week()
	game.call(&"set_minute", 1440.0)
	var days: Array[int] = []
	var on_day := func(day: int) -> void: days.append(day)
	game.connect(&"day_started", on_day)
	game.call(&"start_day")
	game.disconnect(&"day_started", on_day)
	if game.call(&"day") != 2 or game.call(&"minute") != 360.0:
		return "start_day should make it day 2 at 06:00, not day %s minute %s" % [game.call(&"day"), game.call(&"minute")]
	return "" if days == [2] else "start_day should emit day_started(2), not %s" % [days]


func test_s10_farmhouse_has_a_bed_reach_and_spot() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate() as Node2D
	var bed := room.get_node_or_null("Bed") as Area2D
	var spot := room.get_node_or_null("Spots/Bed") as Marker2D
	var err := ""
	if bed == null or bed.get_script() == null or (bed.get_script() as Script).resource_path != "res://scripts/reach.gd":
		err = "the farmhouse needs an Area2D named Bed with reach.gd"
	elif bed.collision_layer != 0 or bed.collision_mask != 2:
		err = "the Bed reach should be on no layer and mask layer 2, farmer"
	elif spot == null:
		err = "the farmhouse needs a Marker2D at Spots/Bed, where the farmer wakes"
	elif spot.position.distance_to(bed.position) > 32.0:
		err = "Spots/Bed should be beside the bed"
	room.free()
	return err


# Using the bed before 18:00 says it is too early; after 18:00 the farmer
# sleeps, and wakes by the bed at 06:00 the next day.
func test_s10_bed_before_and_after_18() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farm.call(&"_on_used", &"Bed")
	var day_after_early: int = _game().call(&"day")
	_game().call(&"set_minute", 18.5 * 60)
	farm.call(&"_on_used", &"Bed")
	await get_tree().create_timer(3.0).timeout
	var map: Node = farm.get(&"map")
	var map_name := String(map.name) if map != null else "nothing"
	var at := farmer.position
	var day: int = _game().call(&"day")
	var minute: float = _game().call(&"minute")
	var running: bool = _game().get(&"running")
	var black := (farm.get_node("Fade/Black") as ColorRect).color.a
	var week := (farm.get_node("HUD/Week/Row/Day") as Label).text
	_close(farm)
	if day_after_early != 1:
		return "the bed at 06:00 should not end the day"
	if day != 2 or minute < 360.0 or minute > 375.0:
		return "sleeping at 18:30 should wake the farmer on day 2 just after 06:00, not day %d at %s" % [
				day, _game().call(&"clock_text", minute)]
	if map_name != "FarmhouseInside" or at.distance_to(Vector2(232, 112)) > 0.5:
		return "the farmer should wake in the farmhouse at Spots/Bed (232, 112), not in %s at %s" % [map_name, at]
	if not running or black > 0.01:
		return "after the night the clock should run again and the screen fade back in"
	if week != "Day 2":
		return "the HUD should say Day 2 after the night, not %s" % week
	return ""


# At 24:00 the farmer falls asleep where they are, outside too.
func test_s10_midnight_puts_the_farmer_to_bed() -> Variant:
	_new_week()
	var farm := await _open_farm()
	_game().call(&"set_minute", 1439.9)
	await get_tree().create_timer(3.0).timeout
	var map: Node = farm.get(&"map")
	var map_name := String(map.name) if map != null else "nothing"
	var day: int = _game().call(&"day")
	_close(farm)
	if day != 2 or map_name != "FarmhouseInside":
		return "midnight outside should end in the farmhouse on day 2, not %s on day %d" % [map_name, day]
	return ""


func test_s10_calendar_boxes() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var hud := farm.get_node("HUD")
	var days := farm.get_node("HUD/Week/Row/Days")
	hud.call(&"show_day", 3)
	var regions: Array[Rect2] = []
	for box: TextureRect in days.get_children():
		regions.append((box.texture as AtlasTexture).region)
	_close(farm)
	var past := Rect2(48, 16, 16, 16)
	var today := Rect2(64, 16, 16, 16)
	var box := Rect2(32, 16, 16, 16)
	var fair := Rect2(80, 16, 16, 16)
	var want: Array[Rect2] = [past, past, today, box, box, box, fair]
	return "" if regions == want else "on day 3 the calendar should show past, past, today, three boxes and the fair, not %s" % [regions]


# Step 11: day and night ------------------------------------------------------

func test_s11_day_light_reads_the_gradient() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var day_light := farm.get_node_or_null("DayLight") as CanvasModulate
	if day_light == null:
		_close(farm)
		return "the Farm needs a CanvasModulate named DayLight"
	var image := (load("res://assets/art/day_gradient.png") as Texture2D).get_image()
	var noon: Color = day_light.call(&"color_at", 12.0 * 60)
	var night: Color = day_light.call(&"color_at", 2.0 * 60)
	var half: Color = day_light.call(&"color_at", 18.5 * 60)
	var want_half := image.get_pixel(18, 0).lerp(image.get_pixel(19, 0), 0.5)
	_game().call(&"set_minute", 2.0 * 60)
	# process_frame comes before the frame's _process calls: wait two.
	await get_tree().process_frame
	await get_tree().process_frame
	var shown := day_light.color
	_close(farm)
	if not noon.is_equal_approx(image.get_pixel(12, 0)) or not night.is_equal_approx(image.get_pixel(2, 0)):
		return "color_at(12:00) and color_at(02:00) should be the gradient's pixels 12 and 2"
	if not half.is_equal_approx(want_half):
		return "color_at(18:30) should be halfway between pixels 18 and 19, not %s" % half
	if not shown.is_equal_approx(night):
		return "at 02:00 the DayLight's color should be the night colour %s, not %s" % [night, shown]
	return ""


func test_s11_night_lights_on_19_to_6() -> Variant:
	_new_week()
	var lamp := (load("res://scenes/lamp.tscn") as PackedScene).instantiate() as Node2D
	add_child(lamp)
	var light := lamp.get_node("Light") as PointLight2D
	var sprite := lamp.get_node("Sprite") as AnimatedSprite2D
	var morning := light.enabled
	var texture_size := light.texture.get_size() if light.texture != null else Vector2.ZERO
	_game().call(&"set_minute", 18.9 * 60)
	var before := light.enabled
	_game().call(&"set_minute", 19.1 * 60)
	var evening := light.enabled
	var flame := sprite.animation
	_game().call(&"set_minute", 1440.0)
	var midnight := light.enabled
	_game().call(&"start_day")
	var next_morning := light.enabled
	var out := sprite.animation
	_close(lamp)
	if texture_size != Vector2(64, 64):
		return "the lamp's light should use the 64 x 64 lamp glow cut from glows.png, not a texture of %s" % texture_size
	if morning or before:
		return "a lamp should be off at 06:00 and at 18:54"
	if not evening or flame != &"lit":
		return "at 19:00 the lamp's light should come on and its flame play lit"
	if not midnight:
		return "a lamp should still be on at 24:00"
	if next_morning or out != &"unlit":
		return "a new day at 06:00 should put the lamp out"
	return ""


func test_s11_lit_windows_and_lamps() -> Variant:
	var counts := {}
	for place: String in ["farmhouse", "church", "neighbour_house"]:
		var scene := (load("res://scenes/places/%s.tscn" % place) as PackedScene).instantiate()
		counts[place] = scene.find_children("*", "NightLight", true, false).size()
		scene.free()
	var outside := (load("res://scenes/maps/outside.tscn") as PackedScene).instantiate()
	var lamps := outside.get_node_or_null("Lamps")
	var lamp_count := lamps.get_child_count() if lamps != null else 0
	outside.free()
	for place: String in counts:
		if counts[place] < 2:
			return "the %s should have a NightLight at each of its two front windows" % place
	return "" if lamp_count >= 3 else "the outside map should have a Lamps node with at least three lamps"


# Step 12: the church and its hours ------------------------------------------

func test_s12_door_hours() -> Variant:
	var door := (load("res://scenes/door.tscn") as PackedScene).instantiate()
	var always: bool = door.call(&"is_open", 3.0 * 60)
	door.set(&"opens", 8)
	door.set(&"closes", 18)
	var results := []
	for minute: float in [7.99 * 60, 8.0 * 60, 17.99 * 60, 18.0 * 60]:
		results.append(door.call(&"is_open", minute))
	var has_sound := door.get_node_or_null("LockedSound") is AudioStreamPlayer
	door.free()
	if not always:
		return "a Door with no hours (opens -1) should always be open"
	if results != [false, true, true, false]:
		return "a door open 8 to 18 should be shut at 07:59, open at 08:00 and 17:59, shut at 18:00: got %s" % [results]
	return "" if has_sound else "the Door needs a LockedSound AudioStreamPlayer with sfx_locked"


func test_s12_church_doors() -> Variant:
	var church := (load(CHURCH) as PackedScene).instantiate()
	var outer := church.get_node_or_null("Door")
	var err := ""
	if outer == null or outer.get(&"door_name") != &"church" or outer.get(&"to_map") != "church_inside" 			or outer.get(&"to_door") != &"front":
		err = "the church needs a Door named church leading to church_inside, door front"
	elif outer.get(&"opens") != 8 or outer.get(&"closes") != 18:
		err = "the church's door should open at 8 and close at 18"
	church.free()
	if err != "":
		return err
	var room := (load(CHURCH_ROOM) as PackedScene).instantiate()
	var inner: Node = room.call(&"door", &"front")
	var furniture := room.get_node_or_null("Furniture") as TileMapLayer
	var cells := furniture.get_used_cells().size() if furniture != null else 0
	if inner == null or inner.get(&"to_map") != "outside" or inner.get(&"to_door") != &"church":
		err = "the church room's front door should lead to outside, door church"
	elif inner.get(&"opens") != -1:
		err = "the church room's door has no hours: it always lets the farmer out"
	elif cells < 8:
		err = "the church room should have its pews, lectern, candles and notice board"
	room.free()
	return err


# Walking into the church door at 07:00 leaves the farmer outside; at 10:00
# it takes them in.
func test_s12_church_shut_then_open() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	_game().call(&"set_minute", 7.0 * 60)
	farmer.call(&"place", Vector2(216, 640), "up")
	await _hold([&"move_up"], 30)
	await get_tree().create_timer(0.8).timeout
	var early: Node = farm.get(&"map")
	var early_name := String(early.name) if early != null else "nothing"
	await _hold([&"move_down"], 20)
	_game().call(&"set_minute", 10.0 * 60)
	await _hold([&"move_up"], 30)
	await get_tree().create_timer(0.8).timeout
	var later: Node = farm.get(&"map")
	var later_name := String(later.name) if later != null else "nothing"
	_close(farm)
	if early_name != "Outside":
		return "at 07:00 the church door should stay shut, but the farmer went into %s" % early_name
	if later_name != "ChurchInside":
		return "at 10:00 the church door should let the farmer in, not leave them in %s" % later_name
	return ""


func test_s12_bell_rings_7_to_21() -> Variant:
	var church := (load(CHURCH) as PackedScene).instantiate()
	add_child(church)
	var bell := church.get_node("Picture/Bell") as AnimatedSprite2D
	var sound := church.get_node("Picture/Bell/Sound") as AudioStreamPlayer2D
	var err := ""
	for hour: int in [6, 22, 24]:
		church.call(&"_on_hour_changed", hour)
		if bell.animation != &"idle" or sound.playing:
			err = "the bell shouldn't ring at %d:00" % hour
			break
	if err == "":
		_game().emit_signal(&"hour_changed", 7)
		if bell.animation != &"ring" or not sound.playing:
			err = "at 07:00 the bell should swing (ring) and its sound play"
	if err == "":
		sound.stop()
		sound.finished.emit()
		await get_tree().process_frame
		if bell.animation != &"idle":
			err = "when the bell's sound ends the bell should come to rest (idle)"
	_close(church)
	return err


# Step 13: tilling with the hoe ----------------------------------------------

func test_s13_tilled_terrain() -> Variant:
	var tiles := load(TILES) as TileSet
	if tiles.get_terrains_count(0) < 3 or tiles.get_terrain_name(0, 2) != "tilled":
		return "terrain set 0 needs a third terrain, tilled"
	var ground := tiles.get_source(0) as TileSetAtlasSource
	var sides := [TileSet.CELL_NEIGHBOR_TOP_SIDE, TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
			TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, TileSet.CELL_NEIGHBOR_LEFT_SIDE]
	for m in 16:
		var coords := Vector2i(4 + m % 4, m >> 2)
		var data := ground.get_tile_data(coords, 0)
		if data == null or data.terrain_set != 0 or data.terrain != 2:
			return "tilled tile %s should be terrain set 0, terrain tilled" % coords
		for bit in 4:
			var joined := data.get_terrain_peering_bit(sides[bit]) == 2
			if joined != bool(m & (1 << bit)):
				return "tilled tile %s has the wrong side bits: it should join on mask %d" % [coords, m]
	return ""


func test_s13_field_scene() -> Variant:
	var field := (load(FIELD) as PackedScene).instantiate() as Node2D
	var err := ""
	var soil := field.get_node_or_null("Soil") as TileMapLayer
	if field.get_script() == null or (field.get_script() as Script).resource_path != "res://scripts/field.gd":
		err = "the Field needs field.gd"
	elif soil == null or soil.tile_set == null or soil.tile_set.resource_path != TILES:
		err = "the Field needs a TileMapLayer Soil using farm_tiles.tres"
	elif soil.z_index != -2 or soil.get_index() < field.get_node("Earth").get_index():
		err = "Soil should have Z Index -2 and come after Earth, to draw over it"
	elif not field.get_node_or_null("TillSound") is AudioStreamPlayer2D:
		err = "the Field needs a TillSound AudioStreamPlayer2D"
	field.free()
	return err


func test_s13_till_joins_neighbours() -> Variant:
	_new_week()
	var field := (load(FIELD) as PackedScene).instantiate() as Node2D
	add_child(field)
	field.position = Vector2(176, 304)
	var first: bool = field.call(&"till", Vector2(176 + 24, 304 + 24))
	var again: bool = field.call(&"till", Vector2(176 + 24, 304 + 24))
	var off: bool = field.call(&"till", Vector2(100, 100))
	field.call(&"till", Vector2(176 + 40, 304 + 24))
	var soil := field.get_node("Soil") as TileMapLayer
	var left := soil.get_cell_atlas_coords(Vector2i(1, 1))
	var right := soil.get_cell_atlas_coords(Vector2i(2, 1))
	var tilled: Array = _game().call(&"tilled_cells")
	_close(field)
	if not first or again or off:
		return "till should be true on untilled field earth (%s), false on tilled soil (%s) and off the field (%s)" % [first, again, off]
	if not tilled.has(Vector2i(1, 1)) or not tilled.has(Vector2i(2, 1)):
		return "Game should record the tilled cells (1, 1) and (2, 1), not %s" % [tilled]
	if left != Vector2i(6, 0) or right != Vector2i(4, 2):
		return "two tilled cells side by side should join: tiles (6, 0) and (4, 2), not %s and %s" % [left, right]
	return ""


func test_s13_hoe_animation_then_till() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.call(&"place", Vector2(232, 300), "down")
	var used := []
	var on_used := func(tool: String, at: Vector2) -> void: used.append([tool, at])
	farmer.connect(&"tool_used", on_used)
	await _press(&"use_tool")
	var busy: bool = farmer.get(&"busy")
	var anim := (farmer.get_node("Doll/Tool") as AnimatedSprite2D).animation
	await _hold([&"move_left"], 10)
	var held := farmer.position
	await get_tree().create_timer(0.6).timeout
	var tilled: bool = _game().call(&"is_tilled", Vector2i(3, 0))
	_close(farm)
	if not busy or anim != &"tilling_down":
		return "use_tool should play tilling_down on every layer and make the farmer busy (%s, %s)" % [anim, busy]
	if held.distance_to(Vector2(232, 300)) > 0.5:
		return "the farmer should stand still while the hoe swings, but moved to %s" % held
	if used.size() != 1 or used[0][0] != "hoe" or (used[0][1] as Vector2).distance_to(Vector2(232, 308)) > 0.5:
		return "after the swing, tool_used should come once with the hoe and the point in front (232, 308): %s" % [used]
	return "" if tilled else "the hoe in front of the field should till its cell (3, 0)"


func test_s13_tilled_soil_saves() -> Variant:
	_new_week()
	_game().call(&"till", Vector2i(4, 2))
	_saves().call(&"save_run")
	_saves().call(&"new_run", 2)
	var loaded: bool = _saves().call(&"load_run", 1)
	var farm := await _open_farm()
	var soil := (farm.get(&"map") as Node).call(&"field").get_node("Soil") as TileMapLayer
	var drawn := soil.get_cell_source_id(Vector2i(4, 2))
	_close(farm)
	if not loaded:
		return "the test save didn't load"
	return "" if drawn == 0 else "a tilled cell in the save should be drawn on the Soil layer when the farm opens"


# Step 14: seeds, the watering can, and growing overnight ---------------------

func test_s14_crop_data() -> Variant:
	var want := {"turnip": [0, 2], "bean": [1, 3], "pumpkin": [2, 4]}
	for id: String in want:
		var crop := load("res://data/crops/%s.tres" % id) as Resource
		if crop == null or crop.get_script() == null or (crop.get_script() as Script).resource_path != "res://scripts/crop_data.gd":
			return "data/crops/%s.tres should be a CropData resource" % id
		if crop.get(&"id") != id or crop.get(&"seeds") != "seeds_" + id or crop.get(&"row") != want[id][0]:
			return "the %s CropData needs id %s, seeds seeds_%s and row %d" % [id, id, id, want[id][0]]
		if crop.call(&"days") != want[id][1]:
			return "a %s should take %d watered nights, not %d" % [id, want[id][1], crop.call(&"days")]
	var turnip := load("res://data/crops/turnip.tres")
	var ripe: Rect2 = turnip.call(&"region", 2)
	return "" if ripe == Rect2(64, 0, 16, 32) else "a ready turnip should be crops.png (64, 0, 16, 32), not %s" % ripe


func test_s14_tools_cycle() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer")
	var tool_layer := farmer.get_node("Doll/Tool") as AnimatedSprite2D
	var seen: Array[String] = []
	for i in 5:
		await _press(&"next_tool")
		seen.append(farmer.get(&"tool"))
	var can_frames := ""
	farmer.call(&"set_tool", "can")
	can_frames = tool_layer.sprite_frames.resource_path.get_file()
	await _press(&"previous_tool")
	var back: String = farmer.get(&"tool")
	await _press(&"previous_tool")
	var wrapped: String = farmer.get(&"tool")
	var ring := (farm.get_node("HUD/Tools/seeds_pumpkin") as TextureRect).texture as AtlasTexture
	var count := (farm.get_node("HUD/Tools/seeds_bean/Count") as Label).text
	_close(farm)
	if seen != ["can", "seeds_turnip", "seeds_bean", "seeds_pumpkin", "hoe"]:
		return "next_tool from the hoe should step can, turnip, bean, pumpkin seeds, then back to the hoe: %s" % [seen]
	if can_frames != "char_farm_6tla_wcan_v01.tres":
		return "with the can in hand the Tool layer should show char_farm_6tla_wcan_v01.tres, not %s" % can_frames
	if back != "hoe" or wrapped != "seeds_pumpkin":
		return "previous_tool from the can should give the hoe, then wrap to the pumpkin seeds (%s, %s)" % [back, wrapped]
	if ring.region != Rect2(24, 0, 24, 24):
		return "the tool bar should ring the pumpkin seeds' slot"
	return "" if count == "4" else "the bean seeds' slot should count 4, not %s" % count


func test_s14_water_and_plant() -> Variant:
	_new_week()
	var field := (load(FIELD) as PackedScene).instantiate() as Node2D
	add_child(field)
	var point := Vector2(24, 24)
	var turnip := _game().call(&"crop", "turnip") as Resource
	var water_untilled: bool = field.call(&"water", point)
	var plant_untilled: bool = field.call(&"plant", point, turnip)
	field.call(&"till", point)
	field.call(&"till", point + Vector2(16, 0))
	var watered: bool = field.call(&"water", point)
	var planted: bool = field.call(&"plant", point, turnip)
	var twice: bool = field.call(&"plant", point, turnip)
	var soil := field.get_node("Soil") as TileMapLayer
	var wet_tile := soil.get_cell_atlas_coords(Vector2i(1, 1))
	var dry_tile := soil.get_cell_atlas_coords(Vector2i(2, 1))
	var sprites := field.get_node("Crops").get_child_count()
	_close(field)
	if water_untilled or plant_untilled:
		return "untilled earth can't be watered or planted"
	if not watered or not planted or twice:
		return "tilled soil should take water and one crop (%s, %s, %s)" % [watered, planted, twice]
	if wet_tile != Vector2i(10, 0) or dry_tile != Vector2i(4, 2):
		return "the watered tile should be its dry twin four columns right, (10, 0), still joined to the dry (4, 2): %s, %s" % [wet_tile, dry_tile]
	if _game().call(&"crop_at", Vector2i(1, 1)) != "turnip" or sprites != 1:
		return "the cell should hold a turnip and the field draw one crop sprite"
	return ""


# Seeds in hand, on tilled soil: the seeding row, a seed planted, one fewer
# in the bag.
func test_s14_planting_uses_a_seed() -> Variant:
	_new_week()
	_game().call(&"till", Vector2i(3, 0))
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.call(&"place", Vector2(232, 300), "down")
	farmer.call(&"set_tool", "seeds_bean")
	await _press(&"use_tool")
	var anim := (farmer.get_node("Doll/Body") as AnimatedSprite2D).animation
	await get_tree().create_timer(0.9).timeout
	var crop: String = _game().call(&"crop_at", Vector2i(3, 0))
	var left: int = _game().call(&"count", "seeds_bean")
	var shown := (farm.get_node("HUD/Tools/seeds_bean/Count") as Label).text
	_close(farm)
	if anim != &"seeding_down":
		return "seeds should play the seeding row, not %s" % anim
	if crop != "bean" or left != 3 or shown != "3":
		return "planting should put a bean in (3, 0) and leave 3 bean seeds on the bar: %s, %d, %s" % [crop, left, shown]
	return ""


func test_s14_growth_overnight() -> Variant:
	var game := _game()
	_new_week()
	for x in 4:
		game.call(&"till", Vector2i(x, 0))
	game.call(&"plant", Vector2i(0, 0), "turnip")
	game.call(&"plant", Vector2i(1, 0), "turnip")
	game.call(&"plant", Vector2i(2, 0), "bean")
	game.call(&"water", Vector2i(0, 0))
	game.call(&"water", Vector2i(3, 0))
	game.call(&"start_day")
	var watered_grew: int = game.call(&"crop_stage", Vector2i(0, 0))
	var dry_stayed: int = game.call(&"crop_stage", Vector2i(1, 0))
	var all_dry := (game.call(&"wet_cells") as Array).is_empty()
	game.call(&"water", Vector2i(0, 0))
	game.call(&"start_day")
	var ripe: bool = game.call(&"is_ready", Vector2i(0, 0))
	var wilted: bool = game.call(&"is_wilted", Vector2i(1, 0))
	var bean_wilted: bool = game.call(&"is_wilted", Vector2i(2, 0))
	game.call(&"start_day")
	game.call(&"start_day")
	var ready_waits: bool = game.call(&"is_ready", Vector2i(0, 0)) and not game.call(&"is_wilted", Vector2i(0, 0))
	if watered_grew != 1 or dry_stayed != 0:
		return "overnight a watered crop should grow a stage (%d) and a dry one stay (%d)" % [watered_grew, dry_stayed]
	if not all_dry:
		return "every tile should be dry in the morning"
	if not ripe:
		return "a turnip watered two nights should be ripe"
	if not wilted or not bean_wilted:
		return "a crop dry two nights running should wilt"
	return "" if ready_waits else "a ripe crop should wait to be picked, not wilt"


# Step 15: harvest through the event bus --------------------------------------

func test_s15_events_autoload_before_game() -> Variant:
	var names: Array[String] = []
	for property in ProjectSettings.get_property_list():
		var key: String = property["name"]
		if key.begins_with("autoload/"):
			names.append(key.trim_prefix("autoload/"))
	if not names.has("Events"):
		return "add scripts/events.gd as the autoload Events"
	if names.find("Events") > names.find("Game"):
		return "put Events above Game in the autoload list, as step 15 does"
	return ""


func test_s15_bus_items_reach_game_and_hud() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var bag := farm.get_node("HUD/Bag") as Control
	var empty_hidden := not bag.visible
	get_tree().root.get_node("Events").emit_signal(&"item_gained", "turnip", 2)
	var count: int = _game().call(&"count", "turnip")
	var label := farm.get_node_or_null("HUD/Bag/Row/turnip_count") as Label
	var shown := label.text if label != null else "nothing"
	var visible := bag.visible
	_close(farm)
	if not empty_hidden:
		return "the bag should be hidden while it is empty"
	if count != 2:
		return "item_gained(turnip, 2) on the bus should give the farmer 2 turnips, not %d" % count
	if not visible or shown != "2":
		return "the HUD's bag should show 2 turnips, not %s" % shown
	return ""


func test_s15_harvest_with_interact() -> Variant:
	_new_week()
	_game().call(&"till", Vector2i(3, 0))
	_game().call(&"plant", Vector2i(3, 0), "turnip")
	for night in 2:
		_game().call(&"water", Vector2i(3, 0))
		_game().call(&"start_day")
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.call(&"place", Vector2(232, 300), "down")
	var field := (farm.get(&"map") as Node).call(&"field") as Node
	var sparkles := field.find_children("Sparkle", "AnimatedSprite2D", true, false).size()
	await _press(&"interact")
	var anim := (farmer.get_node("Doll/Body") as AnimatedSprite2D).animation
	await get_tree().create_timer(0.3).timeout
	var turnips: int = _game().call(&"count", "turnip")
	var left: String = _game().call(&"crop_at", Vector2i(3, 0))
	var still_tilled: bool = _game().call(&"is_tilled", Vector2i(3, 0))
	await _press(&"interact")
	await get_tree().create_timer(0.3).timeout
	var twice: int = _game().call(&"count", "turnip")
	_close(farm)
	if sparkles != 1:
		return "a ready crop should sparkle (an AnimatedSprite2D named Sparkle), found %d" % sparkles
	if anim != &"pickup_down":
		return "picking should play the pickup row, not %s" % anim
	if turnips != 1 or left != "" or not still_tilled:
		return "interact at a ready turnip should give one turnip and leave tilled soil (%d, %s, %s)" % [turnips, left, still_tilled]
	return "" if twice == 1 else "interact at empty soil shouldn't give anything"


func test_s15_hoe_digs_up_a_wilted_crop() -> Variant:
	_new_week()
	var field := (load(FIELD) as PackedScene).instantiate() as Node2D
	add_child(field)
	_game().call(&"till", Vector2i(1, 1))
	_game().call(&"plant", Vector2i(1, 1), "bean")
	_game().call(&"start_day")
	_game().call(&"start_day")
	field.call(&"redraw")
	var harvested: bool = field.call(&"harvest", Vector2(24, 24))
	var dug: bool = field.call(&"till", Vector2(24, 24))
	var crop: String = _game().call(&"crop_at", Vector2i(1, 1))
	_close(field)
	if harvested:
		return "a wilted crop can't be picked"
	return "" if dug and crop == "" else "the hoe should dig up a wilted crop"


# Step 16: Timer or SceneTreeTimer? -------------------------------------------

func test_s16_hen_scene() -> Variant:
	var hen := (load(HEN) as PackedScene).instantiate()
	var timer := hen.get_node_or_null("Timer") as Timer
	var err := ""
	if timer == null or not timer.one_shot or timer.autostart:
		err = "the Hen needs a one-shot Timer that doesn't autostart (the script starts it)"
	elif not timer.is_connected(&"timeout", Callable(hen, &"_on_timer_timeout")):
		err = "connect the Timer's timeout to the Hen's _on_timer_timeout"
	elif (hen.get_node("Sprite") as AnimatedSprite2D).sprite_frames.resource_path != "res://assets/art/hen.tres":
		err = "the Hen's Sprite needs hen.tres"
	elif (hen.get_node("Bubble") as CanvasItem).visible:
		err = "the cluck Bubble should start hidden"
	hen.free()
	if err == "":
		var house := (load(HEN_HOUSE) as PackedScene).instantiate()
		var hens := house.find_children("*", "Hen", true, false).size()
		house.free()
		if hens != 3:
			err = "the hen house should have three hens, not %d" % hens
	return err


# Every timeout draws a new activity and a new wait, so the hens never fall
# into step.
func test_s16_each_timeout_draws_a_new_wait() -> Variant:
	var hen := (load(HEN) as PackedScene).instantiate() as Node2D
	add_child(hen)
	hen.position = Vector2(60, 70)
	var timer := hen.get_node("Timer") as Timer
	var waits := {}
	for i in 40:
		hen.call(&"_on_timer_timeout")
		if timer.is_stopped() or timer.wait_time < 1.0 or timer.wait_time > 6.0:
			_close(hen)
			return "after a timeout the Timer should run again with a wait of 1 to 6 seconds, not %s" % timer.wait_time
		waits[snappedf(timer.wait_time, 0.01)] = true
	_close(hen)
	return "" if waits.size() > 10 else "40 timeouts drew only %d different waits" % waits.size()


func test_s16_hens_stay_in_the_yard() -> Variant:
	var hen := (load(HEN) as PackedScene).instantiate() as Node2D
	add_child(hen)
	var yard: Rect2 = hen.get(&"yard")
	hen.position = yard.get_center()
	for i in 30:
		hen.call(&"_wander")
		for frame in 300:
			hen.call(&"_process", 0.05)
		if not yard.grow(0.5).has_point(hen.position):
			_close(hen)
			return "a wandering hen left the yard %s: she is at %s" % [yard, hen.position]
	_close(hen)
	return ""


# The cluck's SceneTreeTimer: 1.2 seconds, stopped by the pause, and a second
# cluck keeps the bubble up for its own 1.2 seconds.
func test_s16_cluck_lasts_and_pauses() -> Variant:
	var hen := (load(HEN) as PackedScene).instantiate() as Node2D
	add_child(hen)
	var bubble := hen.get_node("Bubble") as CanvasItem
	hen.call(&"cluck")
	await get_tree().create_timer(0.6).timeout
	var at_06 := bubble.visible
	get_tree().paused = true
	await get_tree().create_timer(1.0, true).timeout
	var while_paused := bubble.visible
	get_tree().paused = false
	await get_tree().create_timer(0.8).timeout
	var after := bubble.visible
	hen.call(&"cluck")
	await get_tree().create_timer(0.8).timeout
	hen.call(&"cluck")
	await get_tree().create_timer(0.7).timeout
	var second_kept := bubble.visible
	await get_tree().create_timer(0.7).timeout
	var second_gone := not bubble.visible
	_close(hen)
	if not at_06:
		return "the bubble should show for 1.2 s after a cluck"
	if not while_paused:
		return "the cluck's timer should stop while paused: create_timer(1.2, false)"
	if after:
		return "the bubble should hide 1.2 s of play after the cluck"
	if not second_kept or not second_gone:
		return "a second cluck should keep the bubble up for its own 1.2 s, then hide it"
	return ""


func test_s16_hen_timer_pauses() -> Variant:
	var hen := (load(HEN) as PackedScene).instantiate() as Node2D
	add_child(hen)
	var timer := hen.get_node("Timer") as Timer
	timer.start(5.0)
	get_tree().paused = true
	await get_tree().create_timer(0.5, true).timeout
	var left := timer.time_left
	get_tree().paused = false
	_close(hen)
	return "" if left > 4.99 else "a hen's Timer should stop while the game is paused (%.2f s left of 5)" % left


func test_s16_eggs_laid_each_morning() -> Variant:
	var game := _game()
	_new_week()
	var day_one := (game.call(&"eggs") as Dictionary).size()
	seed(16)
	var total := 0
	for day in 200:
		game.call(&"start_day")
		var eggs: Dictionary = game.call(&"eggs")
		for key: String in eggs:
			var spot: Array = eggs[key]
			if not key in ["0", "1", "2"] or spot[0] < 0.0 or spot[0] > 1.0 or spot[1] < 0.0 or spot[1] > 1.0:
				return "eggs should be keyed by hen 0 to 2 with places from 0 to 1, not %s: %s" % [key, spot]
		total += eggs.size()
	if day_one != 0:
		return "there should be no eggs on day 1"
	return "" if total > 240 and total < 360 else "three hens laying half the time should give about 300 eggs in 200 days, not %d" % total


func test_s16_pick_up_an_egg() -> Variant:
	_new_week()
	_saves().get(&"state")["eggs"] = {"1": [0.5, 0.5]}
	var house := (load(HEN_HOUSE) as PackedScene).instantiate() as Node2D
	add_child(house)
	var eggs := house.get_node("Eggs")
	var egg := eggs.get_child(0) if eggs.get_child_count() > 0 else null
	if egg == null:
		_close(house)
		return "the hen house should put this morning's eggs in its Eggs node"
	var at := (egg as Node2D).position
	egg.call(&"_on_reach_used")
	var count: int = _game().call(&"count", "egg")
	var left := (_game().call(&"eggs") as Dictionary).size()
	_close(house)
	if at.distance_to(Vector2(64, 72)) > 0.5:
		return "an egg at (0.5, 0.5) of the yard (8, 52, 112, 40) should lie at (64, 72), not %s" % at
	return "" if count == 1 and left == 0 else "picking up the egg should give one egg and take it out of the save (%d, %d)" % [count, left]


# Step 17: the fair and the deadline ------------------------------------------

func test_s17_fair_rules() -> Variant:
	var game := _game()
	_new_week()
	var state: Dictionary = _saves().get(&"state")
	var list: Dictionary = game.call(&"fair_list")
	if list != {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}:
		return "the fair's list should be 2 turnips, a bean, an egg and a pumpkin, not %s" % list
	var empty_full: bool = game.call(&"basket_full")
	for item: String in list:
		game.call(&"add_item", item, int(list[item]))
	var full: bool = game.call(&"basket_full")
	var open := []
	for when: Array in [[6, 600.0], [7, 539.0], [7, 540.0], [7, 1079.0], [7, 1080.0]]:
		state["day"] = when[0]
		state["minute"] = when[1]
		open.append([game.call(&"fair_open"), game.call(&"fair_over")])
	if empty_full or not full:
		return "basket_full should be false with nothing and true with everything on the list"
	var want := [[false, false], [false, false], [true, false], [true, false], [false, true]]
	return "" if open == want else "fair_open and fair_over on day 6 10:00, day 7 08:59, 09:00, 17:59, 18:00 should be %s, not %s" % [want, open]


func test_s17_reaches_for_the_judge_and_the_list() -> Variant:
	var stall := (load("res://scenes/places/stall.tscn") as PackedScene).instantiate()
	var judge := stall.get_node_or_null("Judge")
	var judge_ok := judge is Area2D and judge.get_script() != null
	stall.free()
	var room := (load(CHURCH_ROOM) as PackedScene).instantiate()
	var board := room.get_node_or_null("NoticeBoard")
	var board_ok := board is Area2D and board.get_script() != null
	room.free()
	if not judge_ok:
		return "the stall needs a Reach named Judge"
	return "" if board_ok else "the church room needs a Reach named NoticeBoard"


func test_s17_hud_basket() -> Variant:
	_new_week()
	var farm := await _open_farm()
	_game().call(&"add_item", "turnip", 2)
	_game().call(&"add_item", "bean", 1)
	var row := farm.get_node("HUD/Basket/Row")
	var turnip_tick := row.get_node_or_null("turnip_tick") != null
	var egg := row.get_node_or_null("egg_count") as Label
	var egg_text := egg.text if egg != null else "nothing"
	_close(farm)
	if not turnip_tick:
		return "with two turnips the basket should tick the turnips"
	return "" if egg_text == "0/1" else "with no egg the basket should say 0/1 by the egg, not %s" % egg_text


# The judge: before day 7 a toast; on day 7 at 10:00 with a full basket, the
# win and the end screen, with no pause menu.
func test_s17_judge_win() -> Variant:
	_new_week()
	var farm := await _open_farm()
	farm.call(&"_on_used", &"Judge")
	await get_tree().create_timer(1.8).timeout
	var early := (farm.get_node("EndScreen") as CanvasLayer).visible
	var state: Dictionary = _saves().get(&"state")
	state["day"] = 7
	_game().call(&"set_minute", 10.0 * 60)
	farm.call(&"_on_used", &"Judge")
	await get_tree().create_timer(1.8).timeout
	var missing := (farm.get_node("EndScreen") as CanvasLayer).visible
	for item: String in _game().call(&"fair_list"):
		_game().call(&"add_item", item, 3)
	farm.call(&"_on_used", &"Judge")
	var pause_off := farm.get_node("PauseMenu").process_mode == Node.PROCESS_MODE_DISABLED
	await get_tree().create_timer(1.8).timeout
	var end := farm.get_node("EndScreen") as CanvasLayer
	var shown := end.visible
	var heading := (end.get_node("Dim/Panel/Menu/Heading") as Label).text
	get_tree().paused = false
	_close(farm)
	if early or missing:
		return "the judge should only take a full basket on day 7 in the fair's hours"
	if not pause_off:
		return "once the week is won the pause menu should be off (process mode Disabled)"
	return "" if shown and heading == "First prize!" else "a full basket at 10:00 on day 7 should end with First prize! (%s, %s)" % [shown, heading]


func test_s17_deadline_loses() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var state: Dictionary = _saves().get(&"state")
	state["day"] = 7
	_game().call(&"set_minute", 17.9 * 60)
	await get_tree().create_timer(0.3).timeout
	var before := (farm.get_node("EndScreen") as CanvasLayer).visible
	_game().call(&"set_minute", 18.05 * 60)
	await get_tree().create_timer(1.8).timeout
	var end := farm.get_node("EndScreen") as CanvasLayer
	var shown := end.visible
	var heading := (end.get_node("Dim/Panel/Menu/Heading") as Label).text
	get_tree().paused = false
	_close(farm)
	if before:
		return "nothing should end before 18:00 on day 7"
	return "" if shown and heading == "The fair is over" else "18:00 on day 7 should end the week with The fair is over (%s, %s)" % [shown, heading]


func _game() -> Node:
	return get_tree().root.get_node("Game")


func _saves() -> Node:
	return get_tree().root.get_node("Saves")


func _new_week() -> void:
	_saves().call(&"new_run", 1)
	_game().set(&"running", false)


# Loading the farm can take longer than a physics tick, and then the next
# ticks run back to back with no _process between: a process frame is waited
# for too.
func _open_farm() -> Node2D:
	var farm := (load(FARM_SCENE) as PackedScene).instantiate() as Node2D
	add_child(farm)
	await _wait_physics(2)
	await get_tree().process_frame
	return farm


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Holds actions down for a number of physics frames, then lets them go.
func _hold(actions: Array[StringName], frames: int) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame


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


func _write_json(path: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
