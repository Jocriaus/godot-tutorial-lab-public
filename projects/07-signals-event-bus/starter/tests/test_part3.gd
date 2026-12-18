# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 17 to 24): across scenes, the event bus.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
const HALL_SCENE := "res://scenes/rooms/hall.tscn"
const HUD_SCENE := "res://scenes/hud.tscn"
const ADVENTURER_SCENE := "res://scenes/adventurer.tscn"
const COIN_SCENE := "res://scenes/coin.tscn"
const SPIKES_SCENE := "res://scenes/spikes.tscn"
const TREASURE_SCENE := "res://scenes/treasure.tscn"
const LEVER_SCENE := "res://scenes/lever.tscn"
const DOOR_SCENE := "res://scenes/door.tscn"
const VAULT_DOOR_SCENE := "res://scenes/vault_door.tscn"
const TITLE_SCENE := "res://shell/title.tscn"
const DEN_SCENE := "res://scenes/rooms/den.tscn"
const TORCH_SCENE := "res://scenes/torch.tscn"
const EVENT_LOG_SCENE := "res://scenes/event_log.tscn"
const ROOM_PATH := "res://scenes/rooms/%s.tscn"
const DUNGEON_TILES := "res://scenes/dungeon_tiles.tres"
const CAVE_TILES := "res://scenes/cave_tiles.tres"
const TEST_SAVES := "user://test_saves"
## The crossing's ring of spikes round the spot for step 20's lever: each
## one's position and delay, in the order of the README's table.
const CROSSING_SPIKES := [
	[Vector2(136, 56), 0.0], [Vector2(136, 72), 0.4], [Vector2(136, 88), 0.8],
	[Vector2(152, 88), 1.2], [Vector2(168, 88), 1.6], [Vector2(184, 88), 2.0],
	[Vector2(184, 72), 2.4], [Vector2(184, 56), 2.8],
]
const Part2 := preload("res://tests/test_part2.gd")

## Saves.state before a test opened the dungeon, put back when it closes.
var _saved_state: Dictionary = {}


# Step 17: coins on the HUD by path (the wrong way, on purpose) -------------

func test_s17_hud_shows_coins() -> Variant:
	var hud := (load(HUD_SCENE) as PackedScene).instantiate()
	if not hud.has_method(&"show_coins"):
		hud.free()
		return "hud.gd needs show_coins(total: int)"
	add_child(hud)
	hud.call(&"show_coins", 7)
	var shown := (hud.get_node("Bar/Coins/Count") as Label).text
	_close(hud)
	if shown != "7":
		return "show_coins(7) shows '%s' in Bar/Coins/Count, not 7" % shown
	return ""


func test_s17_dungeon_shows_coins_at_start() -> Variant:
	var dungeon := await _open_dungeon(4)
	var shown := (dungeon.get_node("HUD/Bar/Coins/Count") as Label).text
	_close_dungeon(dungeon)
	if shown != "4":
		return "a dungeon opened with 4 coins shows '%s': show them in its _ready, as the hearts" % shown
	return ""


func test_s17_coin_counts_on_the_hud() -> Variant:
	var dungeon := await _open_dungeon()
	var room := dungeon.get(&"room") as Node
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var game := get_tree().root.get_node("Game")
	adventurer.position = (room.get_node("Coins/Coin1") as Node2D).position
	await _wait_physics(4)
	var after_one := [game.call(&"coins"), (dungeon.get_node("HUD/Bar/Coins/Count") as Label).text]
	adventurer.position = (room.get_node("Coins/Coin2") as Node2D).position
	await _wait_physics(4)
	var after_two := [game.call(&"coins"), (dungeon.get_node("HUD/Bar/Coins/Count") as Label).text]
	_close_dungeon(dungeon)
	if after_one != [1, "1"]:
		return "after one coin, Game.coins() and the HUD read %s, not [1, \"1\"]" % [after_one]
	if after_two != [2, "2"]:
		return "after two coins, Game.coins() and the HUD read %s, not [2, \"2\"]" % [after_two]
	return ""


func test_s17_s17_coin_finds_the_hud_by_path() -> Variant:
	var code := FileAccess.get_file_as_string("res://scripts/coin.gd")
	if not code.contains("get_node(\"/root/Dungeon/HUD\")"):
		return "step 17's coin.gd finds the HUD with get_node(\"/root/Dungeon/HUD\")"
	return ""


func test_s17_s17_the_path_breaks_alone() -> Variant:
	# The hall run on its own, as F6 runs it, with an adventurer dropped in.
	var hall := (load(HALL_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(hall)
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate() as Node2D
	adventurer.position = Vector2(160, 184)
	hall.add_child(adventurer)
	await _wait_physics(2)
	var error_log := Part2.ErrorLog.new()
	OS.add_logger(error_log)
	adventurer.position = (hall.get_node("Coins/Coin1") as Node2D).position
	await _wait_physics(4)
	OS.remove_logger(error_log)
	_close(hall)
	var found := error_log.errors.filter(func(e: String) -> bool: return e.contains("/root/Dungeon/HUD"))
	if found.is_empty():
		return "the hall run alone took a coin without the path failing (errors: %s)" % [error_log.errors]
	return ""


# Step 18: the event bus -----------------------------------------------------

func test_s18_events_autoload() -> Variant:
	var setting := str(ProjectSettings.get_setting("autoload/Events", ""))
	if _autoload_path("Events") != "res://scripts/events.gd" or not setting.begins_with("*"):
		return "Project Settings > Globals > Autoload needs scripts/events.gd as Events, Global Variable on"
	var events := get_tree().root.get_node_or_null("Events")
	if events == null:
		return "there is no Events autoload in the running game"
	var want := {"coin_collected": [["value", TYPE_INT]], "coins_changed": [["total", TYPE_INT]]}
	for signal_name: String in want:
		if _signal_args(events, signal_name) != want[signal_name]:
			return "events.gd must declare signal %s(%s: int)" % [signal_name, want[signal_name][0][0]]
	return ""


func test_s18_game_adds_up_the_bus() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_saved_state = saves.get(&"state")
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var events := get_tree().root.get_node("Events")
	var totals: Array[int] = []
	var listener := func(total: int) -> void: totals.append(total)
	events.connect(&"coins_changed", listener)
	events.emit_signal(&"coin_collected", 3)
	events.emit_signal(&"coin_collected", 1)
	var coins: int = get_tree().root.get_node("Game").call(&"coins")
	events.disconnect(&"coins_changed", listener)
	saves.set(&"state", _saved_state)
	if coins != 4:
		return "Events.coin_collected with 3, then 1, left Game.coins() at %d, not 4: connect it to add_coins" % coins
	if totals != [3, 4]:
		return "Game emitted coins_changed with %s, not [3, 4]: emit it in add_coins" % [totals]
	return ""


func test_s18_hud_listens_to_the_bus() -> Variant:
	var hud := (load(HUD_SCENE) as PackedScene).instantiate()
	add_child(hud)
	get_tree().root.get_node("Events").emit_signal(&"coins_changed", 9)
	var shown := (hud.get_node("Bar/Coins/Count") as Label).text
	_close(hud)
	if shown != "9":
		return "Events.coins_changed with 9 shows '%s' on the HUD: connect it to show_coins in _ready" % shown
	return ""


func test_s18_coin_emits_on_the_bus() -> Variant:
	var code := FileAccess.get_file_as_string("res://scripts/coin.gd")
	for word in ["HUD", "Hud", "/root", "get_node", "Game."]:
		if code.contains(word):
			return "coin.gd still mentions %s: the coin only emits, on the bus and to its room" % word
	var coin := (load(COIN_SCENE) as PackedScene).instantiate() as Node2D
	add_child(coin)
	var heard: Array[int] = []
	var listener := func(value: int) -> void: heard.append(value)
	get_tree().root.get_node("Events").connect(&"coin_collected", listener)
	var room_heard: Array[int] = []
	coin.connect(&"collected", func(value: int) -> void: room_heard.append(value))
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate() as Node2D
	coin.call(&"_on_body_entered", adventurer)
	get_tree().root.get_node("Events").disconnect(&"coin_collected", listener)
	adventurer.free()
	_close(coin)
	if heard != [1]:
		return "a coin taken emitted Events.coin_collected %s, not [1]" % [heard]
	if room_heard != [1]:
		return "a coin taken must still emit its own collected for its room (got %s)" % [room_heard]
	return ""


func test_s18_the_hall_runs_alone() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_saved_state = saves.get(&"state")
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var hall := (load(HALL_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(hall)
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate() as Node2D
	adventurer.position = Vector2(160, 184)
	hall.add_child(adventurer)
	await _wait_physics(2)
	var error_log := Part2.ErrorLog.new()
	OS.add_logger(error_log)
	adventurer.position = (hall.get_node("Coins/Coin1") as Node2D).position
	await _wait_physics(4)
	OS.remove_logger(error_log)
	var coins: int = get_tree().root.get_node("Game").call(&"coins")
	_close(hall)
	saves.set(&"state", _saved_state)
	if not error_log.errors.is_empty():
		return "a coin taken in the hall run alone logged %s" % [error_log.errors]
	if coins != 1:
		return "a coin taken in the hall run alone left Game.coins() at %d, not 1" % coins
	return ""


func test_s18_a_renamed_dungeon_still_counts() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_saved_state = saves.get(&"state")
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node2D
	dungeon.name = "World"
	get_tree().root.add_child(dungeon)
	get_tree().current_scene = dungeon
	await _wait_physics(2)
	var error_log := Part2.ErrorLog.new()
	OS.add_logger(error_log)
	var room := dungeon.get(&"room") as Node
	(dungeon.get_node("Adventurer") as Node2D).position = (room.get_node("Coins/Coin1") as Node2D).position
	await _wait_physics(4)
	OS.remove_logger(error_log)
	var shown := (dungeon.get_node("HUD/Bar/Coins/Count") as Label).text
	_close_dungeon(dungeon)
	if not error_log.errors.is_empty():
		return "a coin taken in a dungeon renamed World logged %s" % [error_log.errors]
	if shown != "1":
		return "a coin taken in a dungeon renamed World shows '%s' on the HUD, not 1" % shown
	return ""


func test_s18_coins_in_two_rooms_add_up() -> Variant:
	var dungeon := await _open_dungeon()
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var room := dungeon.get(&"room") as Node
	adventurer.position = (room.get_node("Coins/Coin1") as Node2D).position
	await _wait_physics(4)
	room.emit_signal(&"exit_requested", "store", &"South")
	await get_tree().create_timer(0.8).timeout
	room = dungeon.get(&"room") as Node
	var pot := room.get_node("Pots/Pot4") as Node2D
	# Into the pot: it breaks, and its coin lands where the adventurer stands.
	adventurer.position = pot.position + Vector2(12, 0)
	await _wait_physics(2)
	Input.action_press(&"move_left")
	await _wait_until(func() -> bool: return not is_instance_valid(pot) or not pot.get_node("Sprite").visible, 2.0)
	# On through the shards, onto the coin.
	await _wait_physics(12)
	Input.action_release(&"move_left")
	await _wait_physics(4)
	var coins: int = get_tree().root.get_node("Game").call(&"coins")
	var shown := (dungeon.get_node("HUD/Bar/Coins/Count") as Label).text
	var room_name := String(room.name)
	_close_dungeon(dungeon)
	if room_name != "Store":
		return "the store didn't open"
	if coins != 2 or shown != "2":
		return "a coin in the hall and a pot's coin in the store gave Game %d and the HUD '%s', not 2" % [coins, shown]
	return ""


func test_s18_no_dead_signals() -> Variant:
	var code := ""
	for path in _scripts("res://scripts") + _scripts("res://shell"):
		code += FileAccess.get_file_as_string(path)
	var events := get_tree().root.get_node_or_null("Events")
	if events == null:
		return "there is no Events autoload"
	for info: Dictionary in (events.get_script() as Script).get_script_signal_list():
		var signal_name: String = info["name"]
		if not code.contains("Events.%s.emit(" % signal_name):
			return "nothing emits Events.%s: a signal nobody emits is dead" % signal_name
		if not code.contains("Events.%s.connect(" % signal_name):
			return "nothing connects to Events.%s: a signal nobody hears is dead" % signal_name
	return ""


# Step 19: the crossing and the vault ----------------------------------------

func test_s19_cave_tiles() -> Variant:
	if not ResourceLoader.exists(CAVE_TILES):
		return "there is no %s: duplicate dungeon_tiles.tres" % CAVE_TILES
	var cave := load(CAVE_TILES) as TileSet
	var stone := load(DUNGEON_TILES) as TileSet
	var sheets := ["res://assets/art/tiles_ground_cave.png", "res://assets/art/tiles_walls_cave.png"]
	if cave.get_source_count() != 2:
		return "cave_tiles.tres has %d atlases, not 2" % cave.get_source_count()
	for id in 2:
		var source := cave.get_source(id) as TileSetAtlasSource
		var same := stone.get_source(id) as TileSetAtlasSource
		if source == null or source.texture == null or source.texture.resource_path != sheets[id]:
			return "atlas %d of cave_tiles.tres must show %s" % [id, sheets[id].get_file()]
		if source.get_tiles_count() != same.get_tiles_count():
			return "atlas %d of cave_tiles.tres has %d tiles, the dungeon's %d" % [
					id, source.get_tiles_count(), same.get_tiles_count()]
		# Same layout, same walls: every tile solid where the dungeon's is.
		for i in same.get_tiles_count():
			var at := same.get_tile_id(i)
			if not source.has_tile(at):
				return "atlas %d of cave_tiles.tres has no tile at %s" % [id, at]
			var walls := source.get_tile_data(at, 0).get_collision_polygons_count(0)
			if walls != same.get_tile_data(at, 0).get_collision_polygons_count(0):
				return "the cave's tile %s in atlas %d isn't solid where the dungeon's is" % [at, id]
	return ""


func test_s19_cave_rooms() -> Variant:
	for room_name in ["crossing", "vault"]:
		var path := ROOM_PATH % room_name
		if not ResourceLoader.exists(path):
			return "there is no %s" % path
		var room := (load(path) as PackedScene).instantiate()
		var script := room.get_script() as Script
		var bad := ""
		if script == null or script.resource_path != "res://scripts/room.gd":
			bad = "%s's root needs room.gd" % path.get_file()
		for layer_name in ["Floor", "Walls"]:
			var layer := room.get_node_or_null(layer_name) as TileMapLayer
			if layer == null or layer.tile_set == null or layer.tile_set.resource_path != CAVE_TILES:
				bad = "%s's %s must use cave_tiles.tres" % [path.get_file(), layer_name]
			elif layer.get_used_cells().size() < 90:
				bad = "%s's %s has only %d tiles" % [path.get_file(), layer_name, layer.get_used_cells().size()]
		room.free()
		if bad != "":
			return bad
	return ""


func test_s19_every_doorway_leads_back() -> Variant:
	var rooms := {}
	for file in DirAccess.get_files_at("res://scenes/rooms"):
		if file.get_extension() == "tscn":
			rooms[file.get_basename()] = (load("res://scenes/rooms/" + file) as PackedScene).instantiate()
	var bad := ""
	for room_name: String in rooms:
		var doorways := (rooms[room_name] as Node).get_node_or_null("Doorways")
		if doorways == null:
			continue
		for doorway in doorways.get_children():
			var to_room := str(doorway.get(&"to_room"))
			var to_entry := str(doorway.get(&"to_entry"))
			if not rooms.has(to_room):
				bad = "%s's doorway %s leads to \"%s\", which isn't a room" % [room_name, doorway.name, to_room]
				break
			var there := rooms[to_room] as Node
			if there.get_node_or_null(NodePath("Entries/" + to_entry)) == null:
				bad = "%s's doorway %s leads to the %s's entry %s, which isn't there" % [
						room_name, doorway.name, to_room, to_entry]
				break
			var back := false
			for other in there.get_node("Doorways").get_children():
				back = back or str(other.get(&"to_room")) == room_name
			if not back:
				bad = "%s's doorway %s leads to the %s, but no doorway there leads back" % [
						room_name, doorway.name, to_room]
				break
	for room: Node in rooms.values():
		room.free()
	if bad != "":
		return bad
	if not rooms.has("crossing") or not rooms.has("vault"):
		return "scenes/rooms needs crossing.tscn and vault.tscn"
	return ""


func test_s19_den_leads_to_the_crossing() -> Variant:
	return await _walk_through("den", &"North", &"move_up", "Crossing", Vector2(160, 196))


func test_s19_crossing_leads_back_to_the_den() -> Variant:
	return await _walk_through("crossing", &"South", &"move_down", "Den", Vector2(160, 64))


# Until step 20 puts the vault door in the way.
func test_s19_s19_levers_lead_to_the_vault() -> Variant:
	return await _walk_through("levers", &"NorthEast", &"move_up", "Vault", Vector2(240, 196))


func test_s19_vault_leads_back_to_the_levers() -> Variant:
	return await _walk_through("vault", &"South", &"move_down", "Levers", Vector2(240, 72))


func test_s19_spikes_wait_their_delay() -> Variant:
	var spikes := (load(SPIKES_SCENE) as PackedScene).instantiate() as Node2D
	if not &"delay" in spikes:
		spikes.free()
		return "spikes.gd needs @export var delay := 0.0"
	spikes.set(&"down_time", 0.3)
	spikes.set(&"warning_time", 0.2)
	spikes.set(&"up_time", 0.3)
	spikes.set(&"delay", 0.4)
	add_child(spikes)
	var sprite := spikes.get_node("Sprite") as AnimatedSprite2D
	var seen: Array[String] = []
	# Down to 0.7 s (0.3 and the delay), warning to 0.9, up to 1.2, then down
	# only 0.3 s, to 1.5, and warning: a look at 0.45, 0.8, 1.05 and 1.6 s.
	for wait in [0.45, 0.35, 0.25, 0.55]:
		await get_tree().create_timer(wait).timeout
		seen.append(String(sprite.animation))
	_close(spikes)
	var want: Array[String] = ["down", "warning", "up", "warning"]
	if seen != want:
		return "spikes with a 0.4 s delay went %s, not %s: the delay is added to the first wait only" % [seen, want]
	return ""


func test_s19_crossing_spikes_in_a_wave() -> Variant:
	var room := (load(ROOM_PATH % "crossing") as PackedScene).instantiate()
	var traps := room.get_node_or_null("Traps") as Node2D
	var found: Array = []
	var sorting := false
	var has_traps := traps != null
	if has_traps:
		sorting = traps.y_sort_enabled
		for spikes in traps.get_children():
			found.append([(spikes as Node2D).position, float(spikes.get(&"delay"))])
	room.free()
	if not has_traps:
		return "the crossing needs a Node2D named Traps for its spikes"
	if sorting:
		return "the crossing's Traps must not sort its children by y: spikes lie on the floor"
	var same := found.size() == CROSSING_SPIKES.size()
	for i in mini(found.size(), CROSSING_SPIKES.size()):
		same = same and found[i][0] == CROSSING_SPIKES[i][0] 				and is_equal_approx(found[i][1], CROSSING_SPIKES[i][1])
	if not same:
		return "the crossing's spikes, [position, delay] in order, are %s, not %s" % [found, CROSSING_SPIKES]
	return ""


func test_s19_treasure_wins() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var win := dungeon.get_node_or_null("WinSound") as AudioStreamPlayer
	var sound_ok := win != null and win.stream != null and win.bus == &"SFX" \
			and win.stream.resource_path == "res://assets/audio/sfx_win.wav" \
			and win.process_mode == Node.PROCESS_MODE_ALWAYS
	dungeon.free()
	if not sound_ok:
		return "Dungeon needs an AudioStreamPlayer named WinSound playing sfx_win.wav on SFX, Process Mode Always"
	var events := get_tree().root.get_node("Events")
	if not events.has_signal(&"treasure_found"):
		return "Events needs signal treasure_found"
	var found: Array[int] = []
	var count := func() -> void: found.append(1)
	events.connect(&"treasure_found", count)
	dungeon = await _open_dungeon(3, "vault", &"South")
	var treasure := (dungeon.get(&"room") as Node).get_node_or_null("Treasure") as Node2D
	if treasure == null or treasure.scene_file_path != TREASURE_SCENE:
		events.disconnect(&"treasure_found", count)
		_close_dungeon(dungeon)
		return "the vault needs a Treasure, an instance of treasure.tscn"
	var at := treasure.position
	# Opened twice: the second time, the lid is up already.
	treasure.get_node("Reach").emit_signal(&"used")
	await _wait_physics(2)
	treasure.get_node("Reach").emit_signal(&"used")
	var end := dungeon.get_node("EndScreen") as CanvasLayer
	var early := end.visible
	var shown := await _wait_until(func() -> bool: return end.visible, 3.0)
	var heading := (end.get_node("Dim/Panel/Menu/Heading") as Label).text
	var message := (end.get_node("Dim/Panel/Menu/Message") as Label).text
	var pause_off := dungeon.get_node("PauseMenu").process_mode == Node.PROCESS_MODE_DISABLED
	var still := not dungeon.get_node("Adventurer").is_physics_processing()
	var picture := String((treasure.get_node("Sprite") as AnimatedSprite2D).animation)
	(end.get_node("Dim/Panel/Menu/ToTitle") as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	events.disconnect(&"treasure_found", count)
	_close(current)
	if is_instance_valid(dungeon):
		_close(dungeon)
	get_tree().paused = false
	get_tree().root.get_node("Saves").set(&"state", _saved_state)
	if at != Vector2(160, 112):
		return "the vault's Treasure is at %s, not (160, 112)" % at
	if found != [1]:
		return "opening the treasure twice emitted Events.treasure_found %d times, not once" % found.size()
	if early or not shown:
		return "the end screen should show after the lid and WIN_WAIT, not at once and not never"
	if heading != "Treasure!" or not message.contains("3 coins"):
		return "the end screen says '%s' / '%s', not 'Treasure!' and the 3 coins carried" % [heading, message]
	if picture != "open":
		return "the treasure shows '%s' after opening, not 'open'" % picture
	if not pause_off:
		return "after the treasure, the pause menu must be switched off (Process Mode Disabled)"
	if not still:
		return "the adventurer should stand still once the treasure is found"
	if opened != TITLE_SCENE:
		return "Title on the end screen opened %s, not the title" % opened
	return ""


# Step 20: a lever that opens a door three rooms away ------------------------

func test_s20_channel_signal() -> Variant:
	var args := _signal_args(get_tree().root.get_node("Events"), &"channel_changed")
	if args != [["channel", TYPE_STRING_NAME], ["on", TYPE_BOOL]]:
		return "Events needs signal channel_changed(channel: StringName, on: bool), not %s" % [args]
	return ""


func test_s20_game_remembers_channels() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var events := get_tree().root.get_node("Events")
	var defaults: Dictionary = saves.get(&"defaults")
	if defaults.get("channels") != []:
		return "Saves.defaults needs \"channels\": [] for a new run (game.gd)"
	if not game.has_method(&"is_channel_on"):
		return "game.gd needs is_channel_on(channel: StringName) -> bool"
	_saved_state = saves.get(&"state")
	saves.set(&"state", defaults.duplicate(true))
	events.emit_signal(&"channel_changed", &"vault", true)
	var on: bool = game.call(&"is_channel_on", &"vault")
	var other: bool = game.call(&"is_channel_on", &"cellar")
	events.emit_signal(&"channel_changed", &"vault", true)
	var kept: Array = ((saves.get(&"state") as Dictionary).get("channels", []) as Array).duplicate()
	events.emit_signal(&"channel_changed", &"vault", false)
	var off: bool = game.call(&"is_channel_on", &"vault")
	# A save loaded from JSON holds the names as text.
	(saves.get(&"state") as Dictionary)["channels"] = ["vault"]
	var loaded: bool = game.call(&"is_channel_on", &"vault")
	var fresh: Array = defaults.get("channels", [])
	saves.set(&"state", _saved_state)
	if not on or other:
		return "after channel_changed(vault, true), Game should say vault is on and cellar is not"
	if kept != ["vault"]:
		return "pulled on twice, the save's channels are %s, not [\"vault\"]: names as text, once each" % [kept]
	if off:
		return "after channel_changed(vault, false), Game still says vault is on"
	if not loaded:
		return "with \"vault\" (text) in a loaded save's channels, is_channel_on(&\"vault\") is false"
	if not fresh.is_empty():
		return "a channel pulled in a run went into Saves.defaults: give the state its own list"
	return ""



# A save made with a channel on keeps it: the channels are in Saves.state.
func test_s20_channels_save_and_load() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var events := get_tree().root.get_node("Events")
	var saved := {"dir": saves.get(&"save_dir"), "slot": saves.get(&"slot"), "state": saves.get(&"state")}
	saves.set(&"save_dir", TEST_SAVES)
	_clear_test_saves()
	saves.call(&"new_run", 2)
	events.emit_signal(&"channel_changed", &"vault", true)
	var error: Error = saves.call(&"save_run")
	saves.call(&"new_run", 1)
	var fresh: bool = game.call(&"is_channel_on", &"vault")
	var loaded: bool = saves.call(&"load_run", 2)
	var back: bool = game.call(&"is_channel_on", &"vault")
	_clear_test_saves()
	saves.set(&"save_dir", saved["dir"])
	saves.set(&"slot", saved["slot"])
	saves.set(&"state", saved["state"])
	if error != OK or not loaded:
		return "saving slot 2 gave %s and loading it gave %s" % [error_string(error), loaded]
	if fresh:
		return "a new run started with the vault channel on"
	if not back:
		return "a save made with the vault channel on loaded with it off"
	return ""

func test_s20_lever_on_a_channel() -> Variant:
	var lever := (load(LEVER_SCENE) as PackedScene).instantiate()
	if not &"channel" in lever:
		lever.free()
		return "lever.gd needs @export var channel: StringName"
	var saves := get_tree().root.get_node("Saves")
	var events := get_tree().root.get_node("Events")
	_saved_state = saves.get(&"state")
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var heard: Array = []
	var listen := func(channel: StringName, on: bool) -> void: heard.append([channel, on])
	events.connect(&"channel_changed", listen)
	lever.set(&"channel", &"test_channel")
	add_child(lever)
	var plain := (load(LEVER_SCENE) as PackedScene).instantiate()
	add_child(plain)
	lever.get_node("Reach").emit_signal(&"used")
	plain.get_node("Reach").emit_signal(&"used")
	lever.get_node("Reach").emit_signal(&"used")
	lever.get_node("Reach").emit_signal(&"used")
	events.disconnect(&"channel_changed", listen)
	_close(lever)
	_close(plain)
	# The channel is on now: a lever made on it shows on.
	var again := (load(LEVER_SCENE) as PackedScene).instantiate()
	again.set(&"channel", &"test_channel")
	add_child(again)
	var shows_on: bool = again.get(&"is_on") \
			and (again.get_node("Sprite") as AnimatedSprite2D).animation == &"on"
	_close(again)
	saves.set(&"state", _saved_state)
	var want := [[&"test_channel", true], [&"test_channel", false], [&"test_channel", true]]
	if heard != want:
		return "pulling a lever on test_channel three times and one with no channel once put %s on the bus, not %s" % [
				heard, want]
	if not shows_on:
		return "a lever made while its channel is on should start on, showing its on picture"
	return ""


func test_s20_door_on_a_channel() -> Variant:
	var door := (load(DOOR_SCENE) as PackedScene).instantiate()
	var glints := door.get_node_or_null("Glints") as AnimatedSprite2D
	var parts_ok := glints != null and not glints.visible and glints.z_index == 1 \
			and glints.position == Vector2(0, -16) and glints.sprite_frames != null \
			and glints.sprite_frames.resource_path == "res://assets/art/dungeon_effects.tres" \
			and glints.animation == &"secret" and is_equal_approx(glints.speed_scale, 0.4)
	var has_channel := &"channel" in door
	door.free()
	if not parts_ok:
		return "door.tscn needs Glints (AnimatedSprite2D: dungeon_effects.tres, secret, Speed Scale 0.4, at (0, -16), Z Index 1, hidden)"
	if not has_channel:
		return "door.gd needs @export var channel: StringName"
	var saves := get_tree().root.get_node("Saves")
	var events := get_tree().root.get_node("Events")
	_saved_state = saves.get(&"state")
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var listeners := events.get_signal_connection_list(&"channel_changed").size()
	var plain := (load(DOOR_SCENE) as PackedScene).instantiate()
	add_child(plain)
	var plain_listens := events.get_signal_connection_list(&"channel_changed").size() != listeners
	door = (load(DOOR_SCENE) as PackedScene).instantiate()
	door.set(&"channel", &"test_channel")
	add_child(door)
	var at_first: bool = door.get(&"is_open")
	events.emit_signal(&"channel_changed", &"other_channel", true)
	var for_others: bool = door.get(&"is_open")
	events.emit_signal(&"channel_changed", &"test_channel", true)
	var opened: bool = door.get(&"is_open")
	var quiet := not (door.get_node("Glints") as AnimatedSprite2D).visible
	events.emit_signal(&"channel_changed", &"test_channel", false)
	await get_tree().create_timer(1.8).timeout
	var shut: bool = not door.get(&"is_open")
	# Made while the channel is on: open from the start, glinting.
	events.emit_signal(&"channel_changed", &"test_channel", true)
	var late := (load(DOOR_SCENE) as PackedScene).instantiate()
	late.set(&"channel", &"test_channel")
	add_child(late)
	await _wait_physics(2)
	var late_open: bool = late.get(&"is_open")
	var picture := String((late.get_node("Sprite") as AnimatedSprite2D).animation)
	var solid := not (late.get_node("Shape") as CollisionShape2D).disabled
	var glinting := (late.get_node("Glints") as AnimatedSprite2D).visible
	_close(plain)
	_close(door)
	_close(late)
	saves.set(&"state", _saved_state)
	if plain_listens:
		return "a door with no channel shouldn't connect to Events.channel_changed"
	if at_first or for_others:
		return "a door on test_channel should start shut and stay shut for other channels"
	if not opened or not quiet:
		return "a door hearing its channel turned on should open, without the glints (those are for doors found open)"
	if not shut:
		return "a door hearing its channel turned off should shut once its CloseTimer runs out"
	if not late_open or picture != "open" or solid or not glinting:
		return "a door made while its channel is on should start open (showing 'open', shape off) and glint; it was open %s, '%s', solid %s, glinting %s" % [
				late_open, picture, solid, glinting]
	return ""


func test_s20_vault_door_and_lever() -> Variant:
	if not ResourceLoader.exists(VAULT_DOOR_SCENE):
		return "there is no scenes/vault_door.tscn: duplicate door.tscn"
	var levers := (load(ROOM_PATH % "levers") as PackedScene).instantiate()
	var door := levers.get_node_or_null("VaultDoor") as Node2D
	var door_ok: bool = door != null and door.scene_file_path == VAULT_DOOR_SCENE \
			and door.position == Vector2(240, 48) and door.get(&"channel") == &"vault" \
			and (door.get_node("Sprite") as AnimatedSprite2D).sprite_frames.resource_path \
					== "res://assets/art/vault_n.tres"
	levers.free()
	if not door_ok:
		return "the levers room needs VaultDoor, an instance of vault_door.tscn (Sprite Frames vault_n.tres) at (240, 48) on the channel vault"
	var crossing := (load(ROOM_PATH % "crossing") as PackedScene).instantiate()
	var lever := crossing.get_node_or_null("Lever") as Node2D
	var lever_ok: bool = lever != null and lever.scene_file_path == LEVER_SCENE \
			and lever.position == Vector2(160, 64) and lever.get(&"channel") == &"vault"
	crossing.free()
	if not lever_ok:
		return "the crossing needs Lever, an instance of lever.tscn at (160, 64) on the channel vault"
	return ""


func test_s20_shut_vault_door_blocks_the_way() -> Variant:
	var result: Variant = await _walk_through("levers", &"NorthEast", &"move_up", "Vault", Vector2(240, 196))
	if result == "":
		return "with the vault channel off, the adventurer walked through the vault door"
	return ""


func test_s20_open_vault_door_leads_to_the_vault() -> Variant:
	return await _walk_through("levers", &"NorthEast", &"move_up", "Vault", Vector2(240, 196), ["vault"])


func test_s20_lever_opens_the_vault_three_rooms_away() -> Variant:
	var dungeon := await _open_dungeon(0, "crossing", &"South")
	var toast := get_tree().root.get_node("Toast")
	var message := toast.get_node("Row/Panel/Message") as Label
	var lever := (dungeon.get(&"room") as Node).get_node("Lever")
	var jingle := dungeon.get_node_or_null("SecretSound") as AudioStreamPlayer
	if jingle == null or jingle.stream == null or jingle.bus != &"SFX" \
			or jingle.stream.resource_path != "res://assets/audio/sfx_secret.wav":
		_close_dungeon(dungeon)
		return "the dungeon needs SecretSound (AudioStreamPlayer: sfx_secret.wav on SFX)"
	var said: Array[String] = []
	var played: Array[bool] = []
	for i in 3:
		jingle.stop()
		lever.get_node("Reach").emit_signal(&"used")
		await _wait_physics(2)
		said.append(message.text if toast.visible else "")
		played.append(jingle.playing)
	# Back the way the adventurer came: the den, the store, the levers room.
	for way: Array in [["den", &"North"], ["store", &"East"], ["levers", &"NorthWest"]]:
		var from := dungeon.get(&"room") as Node
		var from_id := from.get_instance_id()
		from.emit_signal(&"exit_requested", way[0], way[1])
		await _wait_until(func() -> bool:
			var now: Variant = dungeon.get(&"room")
			return is_instance_valid(now) and (now as Node).get_instance_id() != from_id, 2.0)
	var room := dungeon.get(&"room") as Node
	var room_name := String(room.name)
	var door := room.get_node_or_null("VaultDoor")
	var open: bool = door != null and door.get(&"is_open")
	var glinting: bool = door != null and (door.get_node("Glints") as AnimatedSprite2D).visible
	_close_dungeon(dungeon)
	var want: Array[String] = ["Somewhere, a door opened.", "Somewhere, a door shut.", "Somewhere, a door opened."]
	if said != want:
		return "pulling the crossing's lever on, off and on showed the toasts %s, not %s" % [said, want]
	if played != [true, false, true]:
		return "pulling the crossing's lever on, off and on, SecretSound played %s, not [true, false, true]: the jingle is for a door opening" % [played]
	if room_name != "Levers":
		return "the way back reached %s, not the levers room" % room_name
	if not open or not glinting:
		return "back in the levers room, the vault door should stand open and glint (open %s, glinting %s)" % [
				open, glinting]
	return ""


# Step 21: saving the dungeon -------------------------------------------------

func test_s21_game_marks_things() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var defaults: Dictionary = saves.get(&"defaults")
	if defaults.get("marked") != []:
		return "Saves.defaults needs \"marked\": [] for a new run (game.gd)"
	for method: StringName in [&"id_of", &"is_marked", &"mark"]:
		if not game.has_method(method):
			return "game.gd needs id_of(node), is_marked(id) and mark(id, on := true)"
	_saved_state = saves.get(&"state")
	saves.set(&"state", defaults.duplicate(true))
	game.call(&"mark", "hall/Coins/Coin1")
	game.call(&"mark", "hall/Coins/Coin1")
	game.call(&"mark", "levers/Lever2")
	game.call(&"mark", "levers/Lever2", false)
	game.call(&"mark", "")
	var marked: Array = ((saves.get(&"state") as Dictionary).get("marked", []) as Array).duplicate()
	var taken: bool = game.call(&"is_marked", "hall/Coins/Coin1")
	var other: bool = game.call(&"is_marked", "hall/Coins/Coin2")
	var fresh: Array = defaults.get("marked", [])
	saves.set(&"state", _saved_state)
	if marked != ["hall/Coins/Coin1"]:
		return "marking Coin1 twice, Lever2 on then off, and \"\" left %s, not [\"hall/Coins/Coin1\"]" % [marked]
	if not taken or other:
		return "after marking Coin1, is_marked should be true for it and false for Coin2"
	if not fresh.is_empty():
		return "a thing marked in a run went into Saves.defaults: give the state its own list"
	return ""


func test_s21_ids_from_room_and_node_names() -> Variant:
	var game := get_tree().root.get_node("Game")
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	add_child(hall)
	var coin_id: String = game.call(&"id_of", hall.get_node("Coins/Coin3"))
	var chest_id: String = game.call(&"id_of", hall.get_node("Chest"))
	var dropped := (load(COIN_SCENE) as PackedScene).instantiate()
	hall.add_child(dropped)
	var error_log := Part2.ErrorLog.new()
	OS.add_logger(error_log)
	var dropped_id: String = game.call(&"id_of", dropped)
	OS.remove_logger(error_log)
	_close(hall)
	if not error_log.errors.is_empty():
		return "id_of() on a coin added in code logged %s: it has no owner, so check for null first" % [error_log.errors]
	if coin_id != "hall/Coins/Coin3" or chest_id != "hall/Chest":
		return "id_of gave '%s' and '%s' for the hall's Coins/Coin3 and Chest, not hall/Coins/Coin3 and hall/Chest" % [
				coin_id, chest_id]
	if dropped_id != "":
		return "a coin added in code got the id '%s', not '': it belongs to no scene file" % dropped_id
	return ""


func test_s21_taken_coin_stays_taken() -> Variant:
	var dungeon := await _open_dungeon()
	var adventurer := dungeon.get_node("Adventurer")
	var room := dungeon.get(&"room") as Node
	room.get_node("Coins/Coin2").emit_signal(&"body_entered", adventurer)
	await _wait_physics(2)
	room = await _go_to(dungeon, "levers", &"South")
	room = await _go_to(dungeon, "hall", &"North")
	var names: Array[String] = []
	for coin: Node in room.get_node("Coins").get_children():
		names.append(String(coin.name))
	var chest := room.get_node("Chest") as Node2D
	var hidden_then := not chest.visible
	# The three left are counted: the last of them still brings the chest.
	for coin: Node in room.get_node("Coins").get_children():
		coin.emit_signal(&"body_entered", adventurer)
	await _wait_physics(2)
	var shown := chest.visible
	var coins: int = get_tree().root.get_node("Game").call(&"coins")
	_close_dungeon(dungeon)
	if names != ["Coin1", "Coin3", "Coin4"]:
		return "back in the hall after taking Coin2, its coins are %s, not Coin1, Coin3, Coin4" % [names]
	if not hidden_then:
		return "back in the hall with three coins left, the chest was already there"
	if not shown:
		return "taking the three coins left after coming back didn't bring the chest: count only the coins still there"
	if coins != 4:
		return "four coins taken, one before leaving and three after, gave %d coins" % coins
	return ""


func test_s21_hall_reward_already_there() -> Variant:
	var all := ["hall/Coins/Coin1", "hall/Coins/Coin2", "hall/Coins/Coin3", "hall/Coins/Coin4"]
	var dungeon := await _open_dungeon(4, "hall", &"Start", [], all)
	var chest := (dungeon.get(&"room") as Node).get_node("Chest")
	var visible: bool = chest.visible
	var solid := not (chest.get_node("Shape") as CollisionShape2D).disabled
	var puff := (chest.get_node("Poof") as AnimatedSprite2D).visible
	var jingle := (chest.get_node("Sound") as AudioStreamPlayer2D).playing
	var shut: bool = not chest.get(&"is_open")
	_close_dungeon(dungeon)
	dungeon = await _open_dungeon(4, "hall", &"Start", [], all + ["hall/Chest"])
	chest = (dungeon.get(&"room") as Node).get_node("Chest")
	var opened: bool = chest.visible and chest.get(&"is_open") \
			and (chest.get_node("Sprite") as AnimatedSprite2D).animation == &"open"
	_close_dungeon(dungeon)
	if not visible or not solid:
		return "with every hall coin taken before, the chest should be there and solid when the hall loads (visible %s, solid %s)" % [
				visible, solid]
	if puff or jingle:
		return "a chest that appeared on an earlier visit came back with its puff of dust or jingle: use show_at_once()"
	if not shut:
		return "a chest that was never opened came back open"
	if not opened:
		return "with the hall's chest marked, it should come back open, showing open"
	return ""


func test_s21_opened_chest_stays_open() -> Variant:
	var dungeon := await _open_dungeon(0, "store", &"South")
	var room := dungeon.get(&"room") as Node
	room.get_node("Chest/Reach").emit_signal(&"used")
	await get_tree().create_timer(1.6).timeout
	var given := room.find_children("*", "Coin", true, false).size()
	room = await _go_to(dungeon, "levers", &"NorthWest")
	room = await _go_to(dungeon, "store", &"South")
	var chest := room.get_node("Chest")
	var open: bool = chest.get(&"is_open") and (chest.get_node("Sprite") as AnimatedSprite2D).animation == &"open"
	# Shut it and open it again: no more coins.
	chest.get_node("Reach").emit_signal(&"used")
	await get_tree().create_timer(0.6).timeout
	chest.get_node("Reach").emit_signal(&"used")
	await get_tree().create_timer(1.6).timeout
	var more := room.find_children("*", "Coin", true, false).size()
	_close_dungeon(dungeon)
	if given != 5:
		return "the store's chest gave %d coins the first time, not 5" % given
	if not open:
		return "back in the store, the chest opened before should stand open"
	if more != 0:
		return "the store's chest, opened on an earlier visit, gave %d more coins" % more
	return ""


func test_s21_broken_pot_stays_broken() -> Variant:
	var dungeon := await _open_dungeon(0, "store", &"South")
	var room := dungeon.get(&"room") as Node
	room.get_node("Pots/Pot2/Bump").emit_signal(&"body_entered", dungeon.get_node("Adventurer"))
	await get_tree().create_timer(0.8).timeout
	room = await _go_to(dungeon, "levers", &"NorthWest")
	room = await _go_to(dungeon, "store", &"South")
	var names: Array[String] = []
	for pot: Node in room.get_node("Pots").get_children():
		names.append(String(pot.name))
	_close_dungeon(dungeon)
	if names != ["Pot1", "Pot3", "Pot4"]:
		return "back in the store after breaking Pot2, its pots are %s, not Pot1, Pot3, Pot4" % [names]
	return ""


func test_s21_levers_and_gate_remembered() -> Variant:
	var dungeon := await _open_dungeon(0, "levers", &"South")
	var room := dungeon.get(&"room") as Node
	for i in [1, 2, 3]:
		room.get_node("Lever%d/Reach" % i).emit_signal(&"used")
	await _wait_physics(2)
	room = await _go_to(dungeon, "store", &"South")
	room = await _go_to(dungeon, "levers", &"NorthWest")
	var levers_on: Array = []
	for i in [1, 2, 3]:
		var lever := room.get_node("Lever%d" % i)
		levers_on.append(lever.get(&"is_on") and (lever.get_node("Sprite") as AnimatedSprite2D).animation == &"on")
	var gate := room.get_node("Gate")
	var up: bool = gate.get(&"is_open") and (gate.get_node("Shape") as CollisionShape2D).disabled \
			and (gate.get_node("Sprite") as AnimatedSprite2D).animation == &"open"
	var noise := (gate.get_node("Sound") as AudioStreamPlayer2D).playing
	# Lever 2 back off: next time the gate is down.
	room.get_node("Lever2/Reach").emit_signal(&"used")
	await _wait_physics(2)
	room = await _go_to(dungeon, "store", &"South")
	room = await _go_to(dungeon, "levers", &"NorthWest")
	var second_off: bool = not room.get_node("Lever2").get(&"is_on")
	gate = room.get_node("Gate")
	var down: bool = not gate.get(&"is_open") and not (gate.get_node("Shape") as CollisionShape2D).disabled
	_close_dungeon(dungeon)
	if levers_on != [true, true, true]:
		return "back in the levers room after pulling all three, levers on (showing on) are %s" % [levers_on]
	if not up:
		return "back in the levers room with every lever on, the gate should be up already: open, its shape off, showing open"
	if noise:
		return "a gate found up made its sound as the room loaded: it was raised on an earlier visit"
	if not second_off or not down:
		return "with lever 2 pulled back off before leaving, it should come back off and the gate down (off %s, down %s)" % [
				second_off, down]
	return ""


func test_s21_slimes_come_back() -> Variant:
	var dungeon := await _open_dungeon(0, "den", &"West")
	var room := dungeon.get(&"room") as Node
	for slime: Node in room.get_node("Slimes").get_children():
		slime.free()
	room = await _go_to(dungeon, "store", &"East")
	room = await _go_to(dungeon, "den", &"West")
	var slimes := room.get_node("Slimes").get_child_count()
	_close_dungeon(dungeon)
	if slimes != 4:
		return "back in the den, it has %d slimes, not 4: slimes aren't remembered" % slimes
	return ""


func test_s21_continue_puts_it_all_back() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var saved := {"dir": saves.get(&"save_dir"), "slot": saves.get(&"slot"), "state": saves.get(&"state")}
	saves.set(&"save_dir", TEST_SAVES)
	_clear_test_saves()
	saves.call(&"new_run", 3)
	for id: String in ["store/Chest", "store/Pots/Pot1", "levers/Lever1"]:
		game.call(&"mark", id)
	game.call(&"enter", "store", &"South")
	var error: Error = saves.call(&"save_run")
	saves.call(&"new_run", 1)
	var loaded: bool = saves.call(&"load_run", 3)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(dungeon)
	get_tree().current_scene = dungeon
	await _wait_physics(2)
	var room := dungeon.get(&"room") as Node
	var room_name := String(room.name)
	var chest_open: bool = room.get_node("Chest").get(&"is_open")
	var pot_gone := not room.has_node("Pots/Pot1")
	var lever: bool = game.call(&"is_marked", "levers/Lever1")
	_close(dungeon)
	_clear_test_saves()
	saves.set(&"save_dir", saved["dir"])
	saves.set(&"slot", saved["slot"])
	saves.set(&"state", saved["state"])
	if error != OK or not loaded:
		return "saving slot 3 gave %s and loading it gave %s" % [error_string(error), loaded]
	if room_name != "Store":
		return "Continue opened the %s, not the store" % room_name
	if not chest_open or not pot_gone or not lever:
		return "after save and Continue: chest open %s, Pot1 gone %s, Lever1 marked %s (all should be true)" % [
				chest_open, pot_gone, lever]
	return ""


# Step 22: when not to use a bus ----------------------------------------------

func test_s22_torches_are_a_group() -> Variant:
	var torch := (load(TORCH_SCENE) as PackedScene).instantiate()
	var grouped := torch.is_in_group(&"torches")
	torch.free()
	if not grouped:
		return "torch.tscn's root needs the group torches (Groups tab, beside Signals)"
	return ""


func test_s22_den_has_no_torch_wires() -> Variant:
	var state := (load(DEN_SCENE) as PackedScene).get_state()
	for i in state.get_connection_count():
		if String(state.get_connection_target(i)).begins_with("Torch"):
			return "den.tscn still connects %s to %s: disconnect both torches in the Signals dock" % [
					state.get_connection_signal(i), state.get_connection_target(i)]
	return ""


func test_s22_cleared_lights_every_torch() -> Variant:
	var den := (load(DEN_SCENE) as PackedScene).instantiate()
	# A third torch, added with no wire to anything: the group finds it.
	var extra := (load(TORCH_SCENE) as PackedScene).instantiate() as Node2D
	extra.name = "Torch3"
	extra.position = Vector2(64, 48)
	den.add_child(extra)
	add_child(den)
	var before: Array[StringName] = []
	for torch: Node in den.find_children("Torch*", "", false, false):
		before.append((torch as AnimatedSprite2D).animation)
	for slime: Node in den.get_node("Slimes").get_children():
		slime.emit_signal(&"died")
	var after: Array[StringName] = []
	for torch: Node in den.find_children("Torch*", "", false, false):
		after.append((torch as AnimatedSprite2D).animation)
	_close(den)
	if before != [&"unlit", &"unlit", &"unlit"]:
		return "before the den is cleared its three torches show %s, not unlit" % [before]
	if after != [&"lit", &"lit", &"lit"]:
		return "the den cleared, its torches (two of its own and one added in code) show %s, not lit: call_group(&\"torches\", &\"light\")" % [
				after]
	return ""


# The audit's rule: no signal on the bus has one emitter and one listener in
# the same scene. Such a pair takes a direct connection, or a group call.
func test_s22_bus_audit() -> Variant:
	var events := get_tree().root.get_node("Events")
	var sources := {}
	for path in _scripts("res://scripts"):
		sources[path] = FileAccess.get_file_as_string(path)
	var scenes := _scene_files("res://scenes")
	for info: Dictionary in (events.get_script() as Script).get_script_signal_list():
		var signal_name: String = info["name"]
		var emitters: Array[String] = []
		var listeners: Array[String] = []
		for path: String in sources:
			var text: String = sources[path]
			if text.contains("Events.%s.emit(" % signal_name):
				emitters.append(path)
			if text.contains("Events.%s.connect(" % signal_name):
				listeners.append(path)
		if emitters.size() != 1 or listeners.size() != 1:
			continue
		for scene in scenes:
			var used := _scripts_in_scene(scene)
			if emitters[0] in used and listeners[0] in used:
				return "Events.%s has one emitter, %s, and one listener, %s, both in %s: connect them there, not on the bus" % [
						signal_name, emitters[0].get_file(), listeners[0].get_file(), scene.get_file()]
	return ""


# Step 23: seeing the signals -------------------------------------------------

func test_s23_show_events_action() -> Variant:
	if not InputMap.has_action(&"show_events"):
		return "the Input Map needs an action show_events"
	var key := false
	var pad := false
	for event in InputMap.action_get_events(&"show_events"):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_F3:
			key = true
		if event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == JOY_BUTTON_BACK:
			pad = true
	if not key or not pad:
		return "show_events needs F3 and the controller's Back button (key %s, pad %s)" % [key, pad]
	return ""


func test_s23_event_log_scene() -> Variant:
	if not ResourceLoader.exists(EVENT_LOG_SCENE):
		return "there is no scenes/event_log.tscn"
	var event_log := (load(EVENT_LOG_SCENE) as PackedScene).instantiate()
	var err := ""
	if event_log is not CanvasLayer or event_log.name != "EventLog" or not event_log.has_method(&"show_room"):
		err = "event_log.tscn's root must be a CanvasLayer named EventLog with event_log.gd"
	elif (event_log as CanvasLayer).visible or (event_log as CanvasLayer).layer != 30:
		err = "EventLog starts hidden (Visible unticked), on Layer 30, over the HUD and the toast"
	elif event_log.process_mode != Node.PROCESS_MODE_ALWAYS:
		err = "EventLog's Process Mode must be Always, so F3 works while paused"
	elif event_log.get_node_or_null("Bus") is not Label or event_log.get_node_or_null("Wires") is not Label:
		err = "EventLog needs two Labels, Bus and Wires"
	event_log.free()
	return err


func test_s23_one_function_hears_the_bus() -> Variant:
	var text := FileAccess.get_file_as_string("res://scripts/event_log.gd")
	if not text.contains("...args"):
		return "event_log.gd needs one variadic function, func _on_bus_signal(...args: Array)"
	var dungeon := await _open_dungeon()
	var event_log := dungeon.get_node_or_null("EventLog")
	var events := get_tree().root.get_node("Events")
	var err := ""
	if event_log == null:
		err = "the dungeon needs an instance of event_log.tscn named EventLog"
	else:
		for info: Dictionary in (events.get_script() as Script).get_script_signal_list():
			var methods: Array[StringName] = []
			for connection: Dictionary in events.get_signal_connection_list(info["name"]):
				var callable: Callable = connection["callable"]
				if callable.get_object() == event_log:
					methods.append(callable.get_method())
			if methods != [&"_on_bus_signal"]:
				err = "Events.%s should be connected once to the event log's _on_bus_signal, not %s" % [info["name"], methods]
				break
	_close_dungeon(dungeon)
	return err


func test_s23_logs_the_bus() -> Variant:
	var dungeon := await _open_dungeon()
	var event_log := dungeon.get_node("EventLog")
	var events := get_tree().root.get_node("Events")
	events.emit_signal(&"coin_collected", 2)
	events.emit_signal(&"channel_changed", &"cellar", false)
	var text := (event_log.get_node("Bus") as Label).text
	for i in 6:
		events.emit_signal(&"coin_collected", 1)
	var lines := (event_log.get_node("Bus") as Label).text.split("\n").size()
	_close_dungeon(dungeon)
	for want in ["coin_collected(2)", "coins_changed(2)", "channel_changed(cellar, false)"]:
		if not text.contains(want):
			return "after coin_collected(2) and channel_changed(&\"cellar\", false), the log's Bus doesn't show %s:\n%s" % [
					want, text]
	if lines != 6:
		return "after many signals the Bus shows %d lines, not the heading and the last 5" % lines
	return ""


func test_s23_lists_the_room_wires() -> Variant:
	var dungeon := await _open_dungeon()
	var event_log := dungeon.get_node("EventLog") as CanvasLayer
	event_log.visible = true
	event_log.call(&"show_room", dungeon.get(&"room"))
	var hall := (event_log.get_node("Wires") as Label).text
	var room := await _go_to(dungeon, "levers", &"South")
	var levers := (event_log.get_node("Wires") as Label).text
	var room_name := String(room.name)
	_close_dungeon(dungeon)
	for want in ["WIRES IN HALL", "Coin.collected > Hall._on_coin_collected x4", "Switch.toggled > Door.set_open",
			"Hall.exit_requested > Dungeon._on_room_exit_requested"]:
		if not hall.contains(want):
			return "in the hall, the log's Wires doesn't list '%s':\n%s" % [want, hall]
	if hall.contains("::") or hall.contains("Coin.body_entered"):
		return "the Wires list should leave out the engine's own wiring (::) and a node's signal to itself:\n%s" % hall
	if not levers.contains("Lever.toggled > Gate._on_lever_toggled x3") or room_name != "Levers":
		return "in the levers room, the log's Wires doesn't list 'Lever.toggled > Gate._on_lever_toggled x3':\n%s" % levers
	return ""


func test_s23_f3_shows_the_log() -> Variant:
	var dungeon := await _open_dungeon()
	var event_log := dungeon.get_node("EventLog") as CanvasLayer
	var shown: Array[bool] = []
	for i in 2:
		var press := InputEventKey.new()
		press.physical_keycode = KEY_F3
		press.pressed = true
		get_tree().root.push_input(press)
		var release := press.duplicate() as InputEventKey
		release.pressed = false
		get_tree().root.push_input(release)
		await _wait_physics(1)
		shown.append(event_log.visible)
	_close_dungeon(dungeon)
	if shown != [true, false]:
		return "pressing F3 twice left the event log shown %s, not [true, false]" % [shown]
	return ""


# Step 24: every room runs on its own -----------------------------------------

const ROOMS := ["hall", "levers", "store", "den", "crossing", "vault"]


func test_s24_every_room_runs_alone() -> Variant:
	for room_name: String in ROOMS:
		var error_log := Part2.ErrorLog.new()
		OS.add_logger(error_log)
		var changed := get_tree().change_scene_to_file(ROOM_PATH % room_name)
		await _wait_until(func() -> bool: return get_tree().current_scene != null, 1.0)
		var room := get_tree().current_scene
		if room == null:
			OS.remove_logger(error_log)
			return "the %s didn't open as the current scene (%s, %s)" % [room_name, error_string(changed), error_log.errors]
		await _wait_physics(4)
		# A moment of play: walk up and swing.
		Input.action_press(&"move_up")
		await _wait_physics(10)
		Input.action_release(&"move_up")
		Input.action_press(&"attack")
		await _wait_physics(2)
		Input.action_release(&"attack")
		await get_tree().create_timer(0.4).timeout
		OS.remove_logger(error_log)
		var adventurers := room.find_children("*", "Adventurer", false, false).size()
		var huds := room.find_children("*", "Hud", false, false).size()
		var entry := (room.get_node("Entries").get_child(0) as Node2D).position
		_close(room)
		if adventurers != 1 or huds != 1:
			return "the %s run alone has %d adventurers and %d HUDs, not one of each: add stand-ins when it is the current scene" % [
					room_name, adventurers, huds]
		if not error_log.errors.is_empty():
			return "the %s run alone logged %s" % [room_name, error_log.errors]
		if entry == Vector2.ZERO:
			return "the %s has no entry for the stand-in" % room_name
	return ""


func test_s24_stand_ins_work() -> Variant:
	get_tree().change_scene_to_file(HALL_SCENE)
	await _wait_until(func() -> bool: return get_tree().current_scene != null, 1.0)
	var hall := get_tree().current_scene
	await _wait_physics(2)
	var adventurer := hall.find_children("*", "Adventurer", false, false)[0] as Node2D
	var hud := hall.find_children("*", "Hud", false, false)[0]
	var at := adventurer.position
	hall.get_node("Coins/Coin1").emit_signal(&"body_entered", adventurer)
	await _wait_physics(1)
	var count := (hud.get_node("Bar/Coins/Count") as Label).text
	adventurer.get_node("Hurtbox").call(&"take_hit", 1)
	await _wait_physics(1)
	var heart := (hud.get_node("Bar/Hearts").get_child(2) as TextureRect).texture
	hall.get_node("Doorways/North").emit_signal(&"entered", "levers", &"South")
	await _wait_physics(1)
	var toast := get_tree().root.get_node("Toast")
	var said := (toast.get_node("Row/Panel/Message") as Label).text if toast.visible else ""
	var still := get_tree().current_scene == hall
	var half: Texture2D = hud.get(&"half_heart")
	_close(hall)
	if at != Vector2(160, 184):
		return "the hall's stand-in adventurer starts at %s, not at its first entry, Start (160, 184)" % at
	if count != "1":
		return "a coin taken in the hall run alone shows '%s' on the stand-in HUD, not 1" % count
	if heart != half:
		return "a hit in the hall run alone didn't show half a heart on the stand-in HUD: connect health_changed to show_health"
	if not still or said != "This way leads to the levers (South).":
		return "the hall's doorway, run alone, should keep the hall and toast 'This way leads to the levers (South).', not '%s'" % said
	return ""


func test_s24_no_stand_ins_in_the_dungeon() -> Variant:
	var dungeon := await _open_dungeon()
	var room := dungeon.get(&"room") as Node
	var adventurers := room.find_children("*", "Adventurer", false, false).size()
	var huds := room.find_children("*", "Hud", false, false).size()
	_close_dungeon(dungeon)
	if adventurers != 0 or huds != 0:
		return "a room in the dungeon added %d stand-in adventurers and %d HUDs: only when it is the current scene" % [
				adventurers, huds]
	return ""


func test_s24_no_paths_out_of_a_scene() -> Variant:
	for path in _scripts("res://scripts"):
		var text := FileAccess.get_file_as_string(path)
		for bad in ["\"/root/", "\"../", "$\"..", "get_parent()"]:
			if text.contains(bad):
				return "%s uses %s: a script reaches only into its own scene; signal up, or use the bus" % [
						path.get_file(), bad]
	return ""


# Opens the dungeon in a room at an entry, holds an action until the dungeon
# shows another room, and checks it is the one expected, entered at `entry_at`.
# A door in the way is opened first.
func _walk_through(room_name: String, entry: StringName, action: StringName, to_room: String,
		entry_at: Vector2, channels: Array = []) -> Variant:
	if not ResourceLoader.exists(ROOM_PATH % room_name):
		return "there is no %s" % (ROOM_PATH % room_name)
	var dungeon := await _open_dungeon(0, room_name, entry, channels)
	var room := dungeon.get(&"room") as Node
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var start := adventurer.position
	var door := room.get_node_or_null("Door")
	if door != null:
		door.call(&"open")
	await _wait_physics(2)
	Input.action_press(action)
	var went := await _wait_until(func() -> bool:
		var now: Variant = dungeon.get(&"room")
		return is_instance_valid(now) and String((now as Node).name) == to_room, 3.0)
	Input.action_release(action)
	var at := adventurer.position
	_close_dungeon(dungeon)
	if went and at.distance_to(entry_at) > 4.0:
		return "from the %s room's %s entry, %s led to the right room but to %s, not %s" % [
				room_name, entry, action, at, entry_at]
	if not went:
		return "from the %s room's %s entry at %s, holding %s didn't lead to the %s" % [
				room_name, entry, start, action, to_room]
	return ""


# Opens the dungeon at the root of the game, as the title opens it, with
# coins if given, in a room if given, two physics frames in.
func _open_dungeon(coins := 0, room_name := "hall", entry := &"Start", channels: Array = [],
		marked: Array = []) -> Node2D:
	var saves := get_tree().root.get_node("Saves")
	_saved_state = saves.get(&"state")
	var state: Dictionary = (saves.get(&"defaults") as Dictionary).duplicate(true)
	state["coins"] = coins
	state["room"] = room_name
	state["entry"] = String(entry)
	if not channels.is_empty():
		state["channels"] = channels.duplicate()
	if not marked.is_empty():
		state["marked"] = marked.duplicate()
	saves.set(&"state", state)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(dungeon)
	get_tree().current_scene = dungeon
	await _wait_physics(2)
	return dungeon


# Leaves the room on show for another, as its doorway would, and waits until
# the dungeon shows the new one.
func _go_to(dungeon: Node, room_name: String, entry: StringName) -> Node:
	var from := dungeon.get(&"room") as Node
	var from_id := from.get_instance_id()
	from.emit_signal(&"exit_requested", room_name, entry)
	await _wait_until(func() -> bool:
		var now: Variant = dungeon.get(&"room")
		return is_instance_valid(now) and (now as Node).get_instance_id() != from_id, 2.0)
	await _wait_physics(2)
	return dungeon.get(&"room") as Node


func _close_dungeon(dungeon: Node) -> void:
	_close(dungeon)
	get_tree().paused = false
	get_tree().root.get_node("Saves").set(&"state", _saved_state)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Waits until done returns true, for at most seconds of game time.
func _wait_until(done: Callable, seconds: float) -> bool:
	var frames := int(seconds * Engine.physics_ticks_per_second)
	for i in frames:
		if done.call():
			return true
		await get_tree().physics_frame
	return done.call()


func _signal_args(node: Object, signal_name: StringName) -> Array:
	for info: Dictionary in node.get_signal_list():
		if info["name"] == signal_name:
			var args: Array = []
			for arg: Dictionary in info["args"]:
				args.append([arg["name"], arg["type"]])
			return args
	return []


# Every .gd file under a folder, at any depth.
func _scripts(dir_path: String) -> PackedStringArray:
	var out := PackedStringArray()
	for file in DirAccess.get_files_at(dir_path):
		if file.get_extension() == "gd":
			out.append(dir_path.path_join(file))
	for sub in DirAccess.get_directories_at(dir_path):
		out.append_array(_scripts(dir_path.path_join(sub)))
	return out


func _clear_test_saves() -> void:
	var dir := ProjectSettings.globalize_path(TEST_SAVES)
	if not DirAccess.dir_exists_absolute(dir):
		return
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))


# Every .tscn file under a folder, at any depth.
func _scene_files(dir_path: String) -> PackedStringArray:
	var out := PackedStringArray()
	for file in DirAccess.get_files_at(dir_path):
		if file.get_extension() == "tscn":
			out.append(dir_path.path_join(file))
	for sub in DirAccess.get_directories_at(dir_path):
		out.append_array(_scene_files(dir_path.path_join(sub)))
	return out


# Every script a scene uses, in its own nodes and in the scenes it instances.
func _scripts_in_scene(scene_path: String) -> PackedStringArray:
	var out := PackedStringArray()
	var paths := RegEx.create_from_string('\\[ext_resource[^\\]]*path="([^"]+)"')
	for found in paths.search_all(FileAccess.get_file_as_string(scene_path)):
		var path := found.get_string(1)
		if path.get_extension() == "gd":
			out.append(path)
		elif path.get_extension() == "tscn":
			out.append_array(_scripts_in_scene(path))
	return out


# An autoload's file, such as res://shell/saves.gd, or "" if there is no
# such autoload. The Autoload list stores a script it adds as uid://, so a
# uid is turned back into its path.
func _autoload_path(autoload: String) -> String:
	var setting := str(ProjectSettings.get_setting("autoload/" + autoload, "")).trim_prefix("*")
	if setting.begins_with("uid://"):
		var id := ResourceUID.text_to_id(setting)
		if ResourceUID.has_id(id):
			return ResourceUID.get_id_path(id)
	return setting
