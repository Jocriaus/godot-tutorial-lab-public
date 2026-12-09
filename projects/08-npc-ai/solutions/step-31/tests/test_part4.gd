# SPDX-License-Identifier: MIT
# Tests for Part 4 (steps 26 to 29): a steady 60 fps. Measuring the AI, then
# making it think less often, then drawing less, then quality presets.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const MAP_SCENE := "res://scenes/map.tscn"
const GUARD_SCENE := "res://scenes/guard.tscn"
const VILLAGER_SCENE := "res://scenes/villager.tscn"
const SCHEDULE_SCRIPT := "res://scripts/schedule.gd"
const ENTRY_SCRIPT := "res://scripts/schedule_entry.gd"


# Step 26: measure first ------------------------------------------------------

const CROWD_SCENE := "res://scenes/crowd_test.tscn"
## The AI monitors, and whether each is a time.
const AI_MONITORS: Dictionary[StringName, bool] = {
	&"Village/People": false,
	&"Village/Paths per second": false,
	&"Village/Thinking per frame": true,
	&"Village/Thinking peak": true,
	&"Village/Brains peak": false,
}
## The crowd test's places, handed out in turn.
const CROWD_PLACES: Array[StringName] = [&"Well", &"BakerFront", &"FruitFront", &"ClothStall",
		&"BakerHome"]


func test_s26_the_ai_monitors() -> Variant:
	var stats := get_tree().root.get_node_or_null("AiStats")
	if stats == null:
		return "add scripts/ai_stats.gd as an autoload named AiStats"
	var names := Performance.get_custom_monitor_names()
	var types := Performance.get_custom_monitor_types()
	for id: StringName in AI_MONITORS:
		var at := names.find(id)
		if at < 0:
			return "AiStats adds a monitor %s" % id
		var is_time := types[at] == Performance.MONITOR_TYPE_TIME
		if is_time != AI_MONITORS[id]:
			return "the monitor %s is %s" % [id, "a time" if AI_MONITORS[id] else "a quantity"]
	if stats.get(&"process_physics_priority") <= 0:
		return "AiStats adds up each physics frame after everyone else: a priority above 0"
	return ""


# The monitors leave with AiStats: left in Performance, they outlive its
# script and the game crashes as it quits.
func test_s26_monitors_leave_with_ai_stats() -> Variant:
	var stats := get_tree().root.get_node_or_null("AiStats")
	if stats == null:
		return "add the AiStats autoload"
	stats.call(&"_exit_tree")
	var left: Array[StringName] = []
	for id: StringName in Performance.get_custom_monitor_names():
		if String(id).begins_with("Village/"):
			left.append(id)
	# Put them back, as the autoload's _ready() does.
	stats.call(&"_ready")
	if not left.is_empty():
		return "AiStats removes its monitors in _exit_tree(): %s stay" % [left]
	if not Performance.has_custom_monitor(&"Village/People"):
		return "AiStats adds its monitors in _ready()"
	return ""


# The sums: what is reported in one physics frame shows once the second is
# up, as that frame's thinking, the busiest frame's, and the paths a second.
func test_s26_adding_up() -> Variant:
	var stats := get_tree().root.get_node_or_null("AiStats")
	if stats == null:
		return "add the AiStats autoload"
	# Start just after a second is worked out, so the reports below fall in
	# the next one.
	await _next_window(stats)
	stats.call(&"add_brain", 1500)
	stats.call(&"add_brain", 1500)
	stats.call(&"add_thinking", 1000)
	for i in 3:
		stats.call(&"add_path")
	await _next_window(stats)
	var err := ""
	if stats.get(&"brains_peak") != 2:
		err = "two brain ticks in one frame make Brains Peak 2, not %s" % [stats.get(&"brains_peak")]
	elif not is_equal_approx(stats.get(&"think_time_peak"), 0.004):
		err = "1.5 + 1.5 + 1 ms in one frame make Thinking Peak 0.004 s, not %s" % [stats.get(&"think_time_peak")]
	elif absf(stats.get(&"think_time") * 60.0 - 0.004) > 0.0001:
		err = "4 ms in a second of 60 frames make Thinking Per Frame %.6f s, not %s" % [0.004 / 60.0, stats.get(&"think_time")]
	elif stats.get(&"paths_per_second") != 3:
		err = "three paths in a second make Paths Per Second 3, not %s" % [stats.get(&"paths_per_second")]
	else:
		await _next_window(stats)
		if stats.get(&"brains_peak") != 0 or stats.get(&"think_time_peak") != 0.0 \
				or stats.get(&"paths_per_second") != 0:
			err = "each second starts again from nothing"
	return err


# Guards and villagers report to AiStats: villagers each brain tick, guards
# each frame, and both their new paths.
func test_s26_people_report() -> Variant:
	var stats := get_tree().root.get_node_or_null("AiStats")
	if stats == null:
		return "add the AiStats autoload"
	var world := await _open_world()
	_place(world, &"Spot", Vector3(-6, 0, 6))
	var villager := _villager_with([[0.0, &"Spot", "wander"]])
	villager.position = Vector3(-6, 0, 6)
	world.add_child(villager)
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = Vector3(8, 0, 4)
	world.add_child(guard)
	var err := ""
	var add_path := Callable(stats, &"add_path")
	if not (villager.get_node("Agent") as NavigationAgent3D).path_changed.is_connected(add_path):
		err = "a villager's Agent path_changed is connected to AiStats.add_path"
	elif not (guard.get_node("Agent") as NavigationAgent3D).path_changed.is_connected(add_path):
		err = "a guard's Agent path_changed is connected to AiStats.add_path"
	elif Performance.get_custom_monitor(&"Village/People") != 2:
		err = "with a guard and a villager, People is 2, not %s" % [Performance.get_custom_monitor(&"Village/People")]
	if err == "":
		await _next_window(stats)
		await _next_window(stats)
		# Once a tick, and once more if they arrive somewhere in that frame.
		if stats.get(&"brains_peak") < 1 or stats.get(&"brains_peak") > 2:
			err = "one villager's brain ticks once or twice in its busiest frame, not %s times" % [stats.get(&"brains_peak")]
		elif stats.get(&"think_time") <= 0.0 or stats.get(&"think_time_peak") < stats.get(&"think_time"):
			err = "their thinking takes time, most in the busiest frame"
	if err == "":
		# The guard alone: they think every frame, with no brain.
		villager.free()
		await _next_window(stats)
		await _next_window(stats)
		if stats.get(&"brains_peak") != 0 or stats.get(&"think_time") <= 0.0:
			err = "a guard thinks every frame, timed, with no brain ticks"
	if err == "":
		# A guard sent somewhere gets a path.
		await _next_window(stats)
		guard.call(&"go_to", Vector3(-6, 0, 6))
		await _next_window(stats)
		if stats.get(&"paths_per_second") < 1:
			err = "a guard sent across the map gets a path, counted in Paths Per Second"
	_close(world)
	return err


func test_s26_the_crowd_test() -> Variant:
	if not ResourceLoader.exists(CROWD_SCENE):
		return "make scenes/crowd_test.tscn"
	var crowd := (load(CROWD_SCENE) as PackedScene).instantiate() as Node3D
	var err := ""
	if crowd.name != "CrowdTest" or (crowd.get_script() as Script).resource_path != "res://scripts/crowd_test.gd":
		err = "the crowd test's root is CrowdTest, with scripts/crowd_test.gd"
	elif crowd.get(&"count") != 40:
		err = "Count is 40"
	elif crowd.get(&"places") != CROWD_PLACES:
		err = "Places are %s" % [CROWD_PLACES]
	elif crowd.get_node_or_null("Map") == null \
			or crowd.get_node("Map").scene_file_path != MAP_SCENE:
		err = "Map is an instance of map.tscn"
	elif not crowd.get_node_or_null("Camera") is Camera3D:
		err = "the crowd test has a Camera3D named Camera"
	if err != "":
		crowd.free()
		return err
	var camera := crowd.get_node("Camera") as Camera3D
	if not camera.position.is_equal_approx(Vector3(0, 14.142, 12.142)) \
			or not camera.rotation_degrees.is_equal_approx(Vector3(-45, 0, 0)) \
			or not is_equal_approx(camera.fov, 40.0):
		crowd.free()
		return "the Camera is at (0, 14.142, 12.142), turned (-45, 0, 0), with FOV 40"
	add_child(crowd)
	await _wait_physics(2)
	var villagers := get_tree().get_nodes_in_group(&"villagers")
	var outfits := {}
	var hats := 0
	if villagers.size() != 40:
		err = "the crowd test makes 40 villagers, not %d" % villagers.size()
	elif not (crowd.get_node("Map/GatePath") as NavigationRegion3D).enabled:
		err = "the crowd test lights the map for noon: the gate is open"
	else:
		for i in villagers.size():
			var villager := villagers[i] as Node3D
			var entries: Array = villager.get(&"schedule").get(&"entries")
			if villager.name != "Crowd%d" % (i + 1) or villager.get_parent() != crowd:
				err = "villager %d is Crowd%d, a child of CrowdTest" % [i + 1, i + 1]
			elif entries.size() != 1 or entries[0].get(&"activity") != "wander" \
					or entries[0].get(&"place") != CROWD_PLACES[i % CROWD_PLACES.size()]:
				err = "Crowd%d wanders near %s all day" % [i + 1, CROWD_PLACES[i % CROWD_PLACES.size()]]
			elif villager.get(&"body") == null or villager.get(&"outfit") == null \
					or villager.get(&"hair") == null:
				err = "Crowd%d is dressed: a body, an outfit and hair" % [i + 1]
			if err != "":
				break
			outfits[villager.get(&"outfit")] = true
			if villager.get(&"hat") != null:
				hats += 1
		if err == "" and (outfits.size() < 5 or hats != 20):
			err = "the crowd wear the seven outfits in turn and every other one a hat"
	_close(crowd)
	return err


# At step 26 every brain in the crowd ticks in the same frame: they all
# started together.
func test_s26_s26_brains_bunch() -> Variant:
	var stats := get_tree().root.get_node_or_null("AiStats")
	if stats == null or not ResourceLoader.exists(CROWD_SCENE):
		return "add the AiStats autoload and the crowd test"
	var crowd := (load(CROWD_SCENE) as PackedScene).instantiate() as Node3D
	add_child(crowd)
	await _next_window(stats)
	await _next_window(stats)
	var err := ""
	if stats.get(&"brains_peak") < 40:
		err = "the crowd's 40 brains all tick in their busiest frame, not %s" % [stats.get(&"brains_peak")]
	elif stats.get(&"think_time_peak") < stats.get(&"think_time") * 4.0:
		err = "thinking bunches up: the busiest frame is far over the average"
	_close(crowd)
	return err


# Step 27: AI that thinks less often --------------------------------------------

# Villagers take turns: they join the queue in the tree and leave it with
# the tree, and each thinks ten times a second, spread over the frames.
func test_s27_villagers_take_turns() -> Variant:
	var turns := get_tree().root.get_node_or_null("Turns")
	var stats := get_tree().root.get_node_or_null("AiStats")
	if turns == null or stats == null:
		return "add scripts/turns.gd as an autoload named Turns, after AiStats"
	var world := await _open_world()
	_place(world, &"Spot", Vector3(-6, 0, 6))
	var before: int = turns.call(&"size")
	var game := get_tree().root.get_node("Game")
	var hour: float = game.call(&"hour")
	game.call(&"set_hour", 11.5)
	# Twelve at work on one spot, chatting there from noon: standing, so they
	# never arrive anywhere and think only in their turns.
	for i in 12:
		var villager := _villager_with([[0.0, &"Spot", "work"], [12.0, &"Spot", "chat"]])
		villager.name = "Turner%d" % (i + 1)
		world.add_child(villager)
	var err := ""
	if turns.call(&"size") != before + 12:
		err = "villagers join Turns as they come into the tree: 12 more, not %d" % [turns.call(&"size") - before]
	if err == "":
		await _next_window(stats)
		await _next_window(stats)
		var per_second: int = stats.get(&"brains_per_second")
		if per_second < 115 or per_second > 125:
			err = "twelve villagers think ten times a second each: 120 brain ticks a second, not %d (Village/Brains per second)" % per_second
		elif stats.get(&"brains_peak") > 3:
			err = "taking turns, twelve villagers are two a frame, not %d in the busiest" % [stats.get(&"brains_peak")]
		elif not Performance.has_custom_monitor(&"Village/Brains per second"):
			err = "AiStats adds a monitor Village/Brains per second"
	if err == "":
		# Every one of them thinks within a tenth of a second: at noon each
		# turns to chatting, not just a few.
		game.call(&"set_hour", 12.0)
		await _wait_physics(8)
		for villager in world.get_children():
			if villager.name.begins_with("Turner") and (villager.get(&"entry") as Resource).get(&"activity") != "chat":
				err = "everyone takes turns: %s hasn't thought for 8 frames" % villager.name
				break
	game.call(&"set_hour", hour)
	if err == "":
		world.get_node("Turner1").free()
		if turns.call(&"size") != before + 11:
			err = "a villager leaves Turns as they leave the tree"
	_close(world)
	if err == "" and turns.call(&"size") != before:
		err = "villagers leave Turns with the scene"
	return err


# The crowd's forty brains think as often as at step 26, six or seven a
# frame.
func test_s27_the_crowd_spreads_out() -> Variant:
	var stats := get_tree().root.get_node_or_null("AiStats")
	if stats == null or not ResourceLoader.exists(CROWD_SCENE):
		return "add the AiStats autoload and the crowd test"
	var crowd := (load(CROWD_SCENE) as PackedScene).instantiate() as Node3D
	add_child(crowd)
	await _next_window(stats)
	await _next_window(stats)
	var err := ""
	var per_second: int = stats.get(&"brains_per_second")
	if per_second < 400 or per_second > 440:
		err = "the crowd's brains still tick 400 times a second, and a few more as they arrive: not %d" % per_second
	# Seven turns, and two or three who arrive somewhere in the same frame.
	elif stats.get(&"brains_peak") > 10:
		err = "taking turns, the crowd is six or seven brains a frame, not %d in the busiest" % [stats.get(&"brains_peak")]
	_close(crowd)
	return err


# Chasing, a guard finds a new path only when whoever they chase has moved a
# metre from where their path leads, or once they are there without them.
func test_s27_a_chase_repaths_less() -> Variant:
	var world := await _open_world()
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = Vector3(8, 0, 4)
	world.add_child(guard)
	# The map's navigation settles over the first frames, repathing everyone.
	await _wait_physics(30)
	var machine := guard.get_node("Machine")
	var chase := machine.get_node("Chase")
	if chase.get(&"REPATH_DISTANCE") != 1.0:
		_close(world)
		return "Chase has a REPATH_DISTANCE of 1 m"
	# Long enough unseen not to give up during the test.
	chase.set(&"lose_time", 30.0)
	var paths: Array[int] = [0]
	(guard.get_node("Agent") as NavigationAgent3D).path_changed.connect(func() -> void: paths[0] += 1)
	guard.set(&"last_seen", Vector3(-8, 0, 4))
	machine.call(&"transition_to", &"Suspicious")
	machine.call(&"transition_to", &"Chase")
	var err := ""
	await _wait_physics(50)
	if paths[0] != 1:
		err = "with the place they chase to still, a guard finds one path, not %d in 50 frames" % paths[0]
	if err == "":
		guard.set(&"last_seen", Vector3(-8, 0, 4.6))
		await _wait_physics(20)
		if paths[0] != 1:
			err = "moved 0.6 m, the place is near enough the path's end: no new path"
	if err == "":
		guard.set(&"last_seen", Vector3(-8, 0, 5.5))
		await _wait_physics(20)
		if paths[0] != 2:
			err = "moved 1.5 m, the place needs a new path: one more, not %d" % [paths[0] - 1]
	var near := Vector3.ZERO
	if err == "":
		# Somewhere near: the guard runs there and stands at the path's end.
		near = guard.global_position + Vector3(0, 0, 2.5)
		guard.set(&"last_seen", near)
		for i in 120:
			await get_tree().physics_frame
			if paths[0] == 3 and guard.call(&"is_standing"):
				break
		if paths[0] != 3 or not guard.call(&"is_standing"):
			err = "sent 2.5 m off, the guard finds a path and gets to its end"
	if err == "":
		# They are 0.8 m from it: under a metre, but the guard is there without
		# them, so a path to them.
		guard.set(&"last_seen", near + Vector3(0.8, 0, 0))
		await _wait_physics(20)
		if paths[0] != 4:
			err = "standing at the end of their path without them, the guard finds a new one"
	_close(world)
	return err


# Step 28: a shadow budget and a light budget ----------------------------------

const VILLAGE_SCENE := "res://scenes/village.tscn"
const BACKDROP_SCENE := "res://scenes/backdrop.tscn"
## The scenes with lights of their own: lamps, windows and the lantern.
const LIT_SCENES: Array[String] = ["res://scenes/lamp_post.tscn", "res://scenes/house.tscn",
		"res://scenes/hall.tscn", "res://scenes/guard.tscn"]


# The map passes its shadow_distance to the sun: 100 by default, 40 where
# the game's camera looks.
func test_s28_shadow_distance() -> Variant:
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	if not &"shadow_distance" in map:
		map.free()
		return "Map has a shadow_distance (scripts/map.gd)"
	var err := ""
	if map.get(&"shadow_distance") != 100.0:
		err = "Map's shadow_distance is 100 by default, Godot's own"
	else:
		map.set(&"shadow_distance", 33.0)
		add_child(map)
		if (map.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance != 33.0:
			err = "the map sets its Sun's Directional Shadow > Max Distance to shadow_distance in _ready()"
	map.free()
	if err == "":
		for path: String in [VILLAGE_SCENE, CROWD_SCENE]:
			var scene := (load(path) as PackedScene).instantiate()
			var distance: float = scene.get_node("Map").get(&"shadow_distance")
			scene.free()
			if distance != 40.0:
				err = "%s's Map has a Shadow Distance of 40, not %s" % [path.get_file(), distance]
				break
	if err == "":
		var backdrop := (load(BACKDROP_SCENE) as PackedScene).instantiate()
		var maps := backdrop.find_children("*", "Map", true, false)
		var distance: float = maps[0].get(&"shadow_distance") if not maps.is_empty() else -1.0
		backdrop.free()
		if distance != 100.0:
			err = "the title's backdrop sees the whole village: its Map keeps a Shadow Distance of 100"
	return err


# Only the sun casts shadows: lamps, windows and lanterns light without
# them, and the eight-a-mesh light limit is left as it is.
func test_s28_one_light_casts_shadows() -> Variant:
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	var sun_shadows := (map.get_node("Sun") as DirectionalLight3D).shadow_enabled
	map.free()
	if not sun_shadows:
		return "the Sun casts shadows"
	for path in LIT_SCENES:
		var scene := (load(path) as PackedScene).instantiate()
		var lights := scene.find_children("*", "Light3D", true, false)
		var shadowed := lights.filter(func(light: Node) -> bool: return (light as Light3D).shadow_enabled)
		scene.free()
		if lights.is_empty():
			return "%s has a light" % path.get_file()
		if not shadowed.is_empty():
			return "%s's %s casts shadows: only the sun does" % [path.get_file(), shadowed[0].name]
	if ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object") != 8:
		return "Max Lights Per Object stays at 8"
	return ""


# Step 29: Low, Medium and High ---------------------------------------------------

const MAP_SCRIPT := "res://scripts/map.gd"
const OPTIONS_SCENE := "res://shell/options.tscn"
## What each quality sets: MSAA, render scale and the window lights.
const PRESETS: Array[Array] = [
	[Viewport.MSAA_DISABLED, 0.75, false],
	[Viewport.MSAA_DISABLED, 1.0, false],
	[Viewport.MSAA_2X, 1.0, true],
]


# Settings keeps the graphics quality in settings.cfg as display/quality: -1
# until the game picks one, with High in use meanwhile.
func test_s29_quality_is_saved() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	if not &"quality" in settings or not settings.has_signal(&"applied"):
		return "Settings has a quality and an applied signal (shell/settings.gd)"
	var kept: int = settings.get(&"quality")
	var path: String = settings.get(&"path")
	var err := ""
	settings.set(&"quality", -1)
	if settings.call(&"current_quality") != 2:
		err = "with no quality picked yet, current_quality() is High (2)"
	if err == "":
		settings.set(&"quality", 0)
		settings.call(&"save_settings")
		var config := ConfigFile.new()
		config.load(path)
		if config.get_value("display", "quality", null) != 0:
			err = "save_settings() writes the quality as display/quality"
	if err == "":
		settings.set(&"quality", 2)
		settings.call(&"load_settings")
		if settings.get(&"quality") != 0:
			err = "load_settings() reads display/quality back"
	# A saved word keeps the quality as it was; a number out of range is
	# brought into it.
	for case: Array in [["High", 1, 1], [7, 1, 2], [-5, 1, -1]]:
		if err != "":
			break
		var config := ConfigFile.new()
		config.load(path)
		config.set_value("display", "quality", case[0])
		config.save(path)
		settings.set(&"quality", case[1])
		settings.call(&"load_settings")
		if settings.get(&"quality") != case[2]:
			err = "a saved quality of %s loads as %s, not %s" % [var_to_str(case[0]), case[2], settings.get(&"quality")]
	settings.set(&"quality", kept)
	settings.call(&"save_settings")
	return err


# The map applies the quality when it starts and whenever the options are
# applied: MSAA and render scale on the screen, and the window lights. The
# Lit areas the guards go by stay as they are.
func test_s29_the_map_applies_quality() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var screen := get_tree().root
	var kept: Array = [settings.get(&"quality"), screen.msaa_3d, screen.scaling_3d_scale]
	var err := ""
	var constants := (load(MAP_SCRIPT) as GDScript).get_script_constant_map()
	if constants.get("SHADOW_SIZES") != [1024, 2048, 4096]:
		err = "Map's SHADOW_SIZES are 1024, 2048 and 4096: Low, Medium and High"
	settings.set(&"quality", -1)
	screen.msaa_3d = Viewport.MSAA_DISABLED
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	add_child(map)
	map.call(&"show_hour", 22.0)
	if err == "" and screen.msaa_3d != Viewport.MSAA_2X:
		err = "the map applies the quality as it starts: High, with MSAA 2x, until one is picked"
	var lights := map.find_children("*", "AreaLight3D", true, false)
	var areas := get_tree().get_nodes_in_group(&"night_lights")
	for quality in PRESETS.size():
		if err != "":
			break
		var want: Array = PRESETS[quality]
		settings.set(&"quality", quality)
		settings.call(&"apply")
		var level: String = ["Low", "Medium", "High"][quality]
		if screen.msaa_3d != want[0] or screen.scaling_3d_scale != want[1]:
			err = "%s sets the screen's MSAA to %s and Scaling 3D Scale to %s" % [level, want[0], want[1]]
		elif lights.is_empty() or lights.any(func(light: Node) -> bool: return (light as Node3D).visible != want[2]):
			err = "%s turns the windows' AreaLight3Ds %s" % [level, "on" if want[2] else "off"]
		elif areas.any(func(area: Node) -> bool: return not (area as Node3D).is_visible_in_tree()):
			err = "the quality leaves the Lit areas alone: at night they stay, lit or not"
	map.free()
	settings.set(&"quality", kept[0])
	screen.msaa_3d = kept[1]
	screen.scaling_3d_scale = kept[2]
	return err


# The first run's pick, from the GPU's time to draw the title at High.
func test_s29_quality_for() -> Variant:
	var script := load(MAP_SCRIPT) as GDScript
	if not script.has_method(&"quality_for"):
		return "Map has a static quality_for(gpu_time)"
	for case: Array in [[0.4, 2], [1.49, 2], [1.5, 1], [4.99, 1], [5.0, 0], [20.0, 0]]:
		var got: int = script.call(&"quality_for", case[0])
		if got != case[1]:
			return "quality_for(%s) is %s, not %s: High under 1.5 ms, Medium under 5" % [case[0], case[1], got]
	return ""


# The title's backdrop picks the quality the first time the game runs, then
# applies it and saves it, and measures no more once one is picked. Left
# early, it picks nothing. (Headless, the GPU's time is 0: High.)
func test_s29_the_first_run_picks() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var kept: int = settings.get(&"quality")
	var err := ""
	# Headless, the pick is High, as in use already: count the applies.
	var applied: Array[int] = [0]
	var count := func() -> void: applied[0] += 1
	settings.connect(&"applied", count)
	for case: Array in [[-1, 100, 2, "on the first run, the backdrop picks the quality after 90 frames: %s"],
			[0, 100, 0, "once picked, the quality stays: %s"],
			[-1, 10, -1, "left in its first 90 frames, the backdrop picks nothing: %s"]]:
		settings.set(&"quality", case[0])
		var backdrop := (load(BACKDROP_SCENE) as PackedScene).instantiate()
		add_child(backdrop)
		for i: int in case[1]:
			await get_tree().process_frame
		backdrop.free()
		for i in 5:
			await get_tree().process_frame
		if settings.get(&"quality") != case[2]:
			err = case[3] % settings.get(&"quality")
			break
		if applied[0] != (1 if case[0] == -1 and case[1] == 100 else 0):
			err = "the backdrop applies the quality it picks (Settings.apply()), once, and only then"
			break
		applied[0] = 0
	settings.disconnect(&"applied", count)
	if err == "":
		var config := ConfigFile.new()
		config.load(settings.get(&"path"))
		if config.get_value("display", "quality", null) != 2:
			err = "the first run saves the quality it picks"
	settings.set(&"quality", kept)
	settings.call(&"apply")
	return err


# Options > Quality steps from High to Low, Medium and High again, and
# applies each at once, so the game behind the menu shows it.
func test_s29_options_quality() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var kept: int = settings.get(&"quality")
	settings.set(&"quality", -1)
	var applied: Array[int] = [0]
	var count := func() -> void: applied[0] += 1
	settings.connect(&"applied", count)
	var options := (load(OPTIONS_SCENE) as PackedScene).instantiate()
	add_child(options)
	options.call(&"open")
	var button := options.get_node_or_null("Panel/Scroll/Menu/Quality") as Button
	var err := ""
	if button == null or options.get_node("Panel/Scroll/Menu/LargeText").get_index() + 1 != button.get_index():
		err = "Options has a Quality button after Large text"
	elif button.text != "Quality: High":
		err = "with no quality picked yet, the button says Quality: High, not %s" % button.text
	else:
		for want: String in ["Low", "Medium", "High"]:
			button.pressed.emit()
			if button.text != "Quality: " + want or settings.call(&"current_quality") != ["Low", "Medium", "High"].find(want):
				err = "pressing Quality steps to %s (it says %s)" % [want, button.text]
				break
		if err == "" and applied[0] != 3:
			err = "each press of Quality applies the options (Settings.apply()), not %d of 3" % applied[0]
	settings.disconnect(&"applied", count)
	options.free()
	settings.set(&"quality", kept)
	settings.call(&"apply")
	return err


# The AI view's corner names the GPU, then the quality, frames a second and
# the GPU's time a frame, twice a second, 6 pixels from the bottom left.
func test_s29_the_view_shows_the_gpu() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var kept: int = settings.get(&"quality")
	settings.set(&"quality", 1)
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate() as Node3D
	add_child(village)
	await _wait_physics(2)
	var events := get_tree().root.get_node("Events")
	var stats := village.get_node_or_null("AiView/Stats") as Label
	var err := ""
	if stats == null:
		err = "AiView has a Label, Stats"
	else:
		events.emit_signal(&"ai_shown", true)
		for i in 32:
			await get_tree().process_frame
		var want := "%s\nMedium, 60 fps, GPU 0.0 ms" % RenderingServer.get_video_adapter_name()
		var bottom := stats.position.y + stats.size.y
		if stats.text != want:
			err = "the corner says %s, not %s" % [var_to_str(want), var_to_str(stats.text)]
		elif stats.position.x != 6.0 or bottom != 354.0:
			err = "the corner's text sits 6 pixels from the left and the bottom of the layer's 640 x 360 (left %s, bottom %s)" % [stats.position.x, bottom]
		events.emit_signal(&"ai_shown", false)
	_close(village)
	settings.set(&"quality", kept)
	settings.call(&"apply")
	return err


# Helpers ----------------------------------------------------------------------

# Waits until AiStats has worked out a second's numbers.
func _next_window(stats: Node) -> void:
	var elapsed: float = stats.get(&"_elapsed")
	for i in 70:
		await get_tree().physics_frame
		var now: float = stats.get(&"_elapsed")
		if now < elapsed:
			return
		elapsed = now


# The map on its own, as a world to put people in, with a camera looking
# north as the village's does at the start.
func _open_world() -> Node3D:
	var world := (load(MAP_SCENE) as PackedScene).instantiate() as Node3D
	var camera := Camera3D.new()
	camera.position = Vector3(0, 16, 20)
	camera.rotation_degrees.x = -45.0
	world.add_child(camera)
	add_child(world)
	camera.make_current()
	await _wait_physics(2)
	return world


# Makes a villager for a test, with a schedule of [hour, place, activity]
# entries.
func _villager_with(entries: Array) -> Node3D:
	var villager := (load(VILLAGER_SCENE) as PackedScene).instantiate() as Node3D
	var list := Array([], TYPE_OBJECT, &"Resource", load(ENTRY_SCRIPT))
	for entry: Array in entries:
		var made: Resource = (load(ENTRY_SCRIPT) as GDScript).new()
		made.set(&"hour", entry[0])
		made.set(&"place", entry[1])
		made.set(&"activity", entry[2])
		list.append(made)
	var schedule: Resource = (load(SCHEDULE_SCRIPT) as GDScript).new()
	schedule.set(&"entries", list)
	villager.set(&"schedule", schedule)
	return villager


# Adds a place: a marker in the group places.
func _place(world: Node3D, place: StringName, at: Vector3) -> void:
	var marker := Marker3D.new()
	marker.name = place
	marker.position = at
	marker.add_to_group(&"places")
	world.add_child(marker)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()
