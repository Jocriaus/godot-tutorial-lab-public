# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5
## How many times faster the game runs while fast_forward is held, in a
## test build.
const FAST_FORWARD := 8.0
## How far Keen Eye sees from the farmer, in pixels: 8 tiles.
const KEEN_RANGE := 8 * 16.0
## How far Keen Eye's blue spreads, in pixels: past the screen's far corner
## from wherever the farmer stands on it.
const KEEN_SPREAD := 370.0
## How long the blue takes to spread out, and to draw back.
const KEEN_SPREAD_TIME := 0.5
## The z index of a thing Keen Eye found in blue and red: above the trees.
const FOUND_Z := 10
## Out of doors before this minute, 06:30, counts for Early Bird.
const EARLY_UNTIL := 6 * 60 + 30

## The map on show.
var map: Map

## How far Keen Eye's blue has spread from the farmer: the shader's
## keen_radius, set for every node that uses it.
var keen_radius := 0.0:
	set(value):
		keen_radius = value
		RenderingServer.global_shader_parameter_set(&"keen_radius", value)

## The fade between two maps, while it runs.
var _fade: Tween
## The blue spreading out or drawing back, while it runs.
var _spread: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_hud.show_cooldowns(_farmer.cooldowns)
	# Continue: each ability's cooldown goes on from where the save left it.
	var left := Game.cooldowns_left()
	for ability: String in Farmer.ABILITIES:
		_farmer.cooldowns[ability].time_left = float(left.get(ability, 0.0))
	_farmer.ability_started.connect(_on_ability_started)
	_farmer.ability_ended.connect(_on_ability_ended)
	# Everything drawn in the World draws with the World's material, the
	# Keen Eye shader: the farmer now, and each map's nodes as they come.
	_use_world_material(_farmer)
	get_tree().node_added.connect(_on_node_added)
	keen_radius = 0.0
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# The shader's centre follows the farmer while the blue is out. In a test
# build, holding fast_forward runs the whole game 8 times faster.
func _process(_delta: float) -> void:
	if keen_radius > 0.0:
		RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
	if OS.is_debug_build():
		Engine.time_scale = FAST_FORWARD if Input.is_action_pressed(&"fast_forward") else 1.0


# The pause brings the speed back to normal: the pause menu's sliding
# buttons and the toasts are tweens, and would run 8 times faster too.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		Engine.time_scale = 1.0


# Leaving the farm, for the title or a test: the clock stops, and the
# speed is normal again.
func _exit_tree() -> void:
	Game.running = false
	Engine.time_scale = 1.0


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")
	if to_map == "outside" and Game.minute() < EARLY_UNTIL:
		Events.stat_added.emit(&"early_starts", 1)
	# A map come into during Keen Eye shows what is near too.
	if _farmer.is_active("keen_eye"):
		_show_keen(true)


func _on_ability_started(ability: String) -> void:
	_hud.show_ability(ability, true)
	if ability == "keen_eye":
		_show_keen(true)
		if Settings.keen_look == Settings.KeenLook.BLUE_AND_RED:
			RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
			_spread_blue(KEEN_SPREAD)


func _on_ability_ended(ability: String) -> void:
	_hud.show_ability(ability, false)
	if ability != "keen_eye":
		return
	if keen_radius > 0.0:
		# The red things keep their mark until the blue has drawn back.
		_spread_blue(0.0).tween_callback(_show_keen.bind(false))
	else:
		_show_keen(false)


# Keen Eye: every forage and closed chest within KEEN_RANGE of the farmer is
# found, or, when it ends, none is. A found thing glows; in blue and red it
# is marked for the shader's red instead and drawn above the trees. The
# forage and the chests are in the keen group, so this needs no path into
# the map.
func _show_keen(on: bool) -> void:
	var blue := Settings.keen_look == Settings.KeenLook.BLUE_AND_RED
	for thing: Node2D in get_tree().get_nodes_in_group(&"keen"):
		var found := on and thing.global_position.distance_to(_farmer.global_position) <= KEEN_RANGE
		var glow := thing.get_node("Glow") as AnimatedSprite2D
		glow.visible = found and not blue
		if glow.visible:
			glow.play()
		thing.z_index = FOUND_Z if found and blue else 0
		(thing.get_node("Sprite") as CanvasItem).set_instance_shader_parameter(&"keen_found", found and blue)


# Spreads the blue out from the farmer to a radius, or draws it back to 0,
# over half a second. Returns the tween, to add a step after it.
func _spread_blue(radius: float) -> Tween:
	if _spread != null:
		_spread.kill()
	_spread = create_tween()
	_spread.tween_property(self, ^"keen_radius", radius, KEEN_SPREAD_TIME)
	return _spread


# A node and everything under it draw with their parent's material.
func _use_world_material(node: Node) -> void:
	if node is CanvasItem:
		(node as CanvasItem).use_parent_material = true
	for child in node.get_children():
		_use_world_material(child)


# Any node that enters the World, such as a map's, uses the World's
# material too.
func _on_node_added(node: Node) -> void:
	if node is CanvasItem and _world.is_ancestor_of(node):
		(node as CanvasItem).use_parent_material = true


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	Events.stat_added.emit(&"fairs_won", 1)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "Turnip x2, Wild leek x1 and Egg x1" from {"turnip": 2, "wild_leek": 1,
# "egg": 1}: each item by the name in its ItemData.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		parts.append("%s x%d" % [ItemData.find(item).display_name, int(items[item])])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	# The jingle plays at its own speed, whatever Engine.time_scale is: so
	# does this wait (ignore_time_scale, the timer's fourth argument).
	await get_tree().create_timer(END_WAIT, false, false, true).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	if Game.weather() == "rain":
		Events.stat_added.emit(&"rain_work", 1)
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	Events.stat_added.emit(&"midnights", 1)
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true
	# Each morning saves by itself, with the icon up; the day goes on.
	Saves.autosave()


# Just before a save: where the farmer stands is where Continue will put
# them, and the abilities' cooldowns go on from what they have left.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
	var left := {}
	for ability: String in Farmer.ABILITIES:
		left[ability] = _farmer.cooldowns[ability].time_left
	Game.set_cooldowns(left)
