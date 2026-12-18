# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const LEVEL_SCENE := "res://scenes/forest_1.tscn"
const TITLE_SCENE := "res://shell/title.tscn"


# Step 1: create your project ---------------------------------------------

func test_s01_renderer_is_compatibility() -> Variant:
	var method: String = ProjectSettings.get_setting("rendering/renderer/rendering_method", "")
	return "" if method == "gl_compatibility" else "renderer is '%s'" % method


func test_s01_viewport_320x180_in_1280x720() -> Variant:
	var size := Vector2i(
			ProjectSettings.get_setting("display/window/size/viewport_width", 0),
			ProjectSettings.get_setting("display/window/size/viewport_height", 0))
	var window := Vector2i(
			ProjectSettings.get_setting("display/window/size/window_width_override", 0),
			ProjectSettings.get_setting("display/window/size/window_height_override", 0))
	if size != Vector2i(320, 180) or window != Vector2i(1280, 720):
		return "viewport %s in a %s window, expected 320x180 in 1280x720" % [size, window]
	return ""


func test_s01_stretch_canvas_items_integer() -> Variant:
	var mode: String = ProjectSettings.get_setting("display/window/stretch/mode", "")
	var scale_mode: String = ProjectSettings.get_setting("display/window/stretch/scale_mode", "")
	if mode != "canvas_items" or scale_mode != "integer":
		return "stretch mode '%s', scale mode '%s'" % [mode, scale_mode]
	return ""


func test_s01_texture_filter_nearest() -> Variant:
	var filter: int = ProjectSettings.get_setting(
			"rendering/textures/canvas_textures/default_texture_filter", -1)
	return "" if filter == 0 else "default texture filter is %d, expected 0 (Nearest)" % filter


func test_s01_snaps_2d_to_pixels() -> Variant:
	for setting: String in ["snap_2d_transforms_to_pixel", "snap_2d_vertices_to_pixel"]:
		if not ProjectSettings.get_setting("rendering/2d/snap/" + setting, false):
			return "Rendering > 2D > Snap > %s is off" % setting
	return ""


func test_s01_level_scene_is_node2d() -> Variant:
	var scene := load(LEVEL_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % LEVEL_SCENE
	var level := scene.instantiate()
	var script := level.get_script() as Script
	var err := ""
	if not (level is Node2D) or level.name != &"Level":
		err = "the scene's root is %s '%s', expected a Node2D named Level" % [level.get_class(), level.name]
	elif script == null or not script.can_instantiate():
		err = "Level has no working script (res://scripts/level.gd)"
	level.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_the_forest() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != LEVEL_SCENE:
		return "main scene is '%s', expected %s" % [main, LEVEL_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/forest_ground.png",
	"res://assets/art/forest_back_far.png",
	"res://assets/art/forest_back_near.png",
	"res://assets/art/forest_props.png",
	"res://assets/art/forest_shadows.png",
	"res://assets/art/forest_log.tres",
	"res://assets/art/forest_trap.tres",
	"res://assets/art/forest_gate.tres",
	"res://assets/art/forest_thornback.tres",
	"res://assets/art/forest_dummy.tres",
	"res://assets/art/forest_effects.tres",
	"res://assets/art/char_hero_p1_0bas_body_v01.png",
	"res://assets/art/char_hero_p2_7tlb_shld_v01.png",
	"res://assets/art/char_hero_animations.tres",
	"res://assets/art/char_hermit_p1_2clo_clok_v01.png",
	"res://assets/art/char_hermit_animations.tres",
	"res://assets/audio/music_forest_adventure.wav",
	"res://assets/audio/sfx_swing.wav",
	"res://assets/audio/ui_confirm.wav",
	"res://assets/ui/ui_kit.tres",
	"res://assets/ui/title_logo.png",
	"res://assets/ui/prompt_glyphs.png",
	"res://assets/ui/prompt_glyphs_brands.png",
	"res://assets/ui/hud_icons.png",
	"res://shell/title.tscn",
	"res://shell/pause_menu.tscn",
	"res://shell/saves.gd",
]
const AUTOLOADS: Dictionary[String, String] = {
	"Settings": "res://shell/settings.gd",
	"Prompts": "res://shell/prompts.gd",
	"Toast": "res://shell/toast.tscn",
	"Saves": "res://shell/saves.gd",
}
## The hero's animations, from the doll's two pages, and the hermit's.
const HERO_ANIMATIONS: PackedStringArray = [
	"idle", "run", "jump", "fall", "land", "attack", "hurt", "dash", "stun", "guard", "dead",
]
const HERMIT_ANIMATIONS: PackedStringArray = [
	"sit", "stand_up", "idle", "walk", "talk", "notice", "flee",
]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# The dolls' animation libraries: one Animation per row of the sheets, each
# setting the Doll's page and cell.
func test_s02_animation_libraries() -> Variant:
	for pair: Array in [["hero", HERO_ANIMATIONS], ["hermit", HERMIT_ANIMATIONS]]:
		var path := "res://assets/art/char_%s_animations.tres" % pair[0]
		var library := load(path) as AnimationLibrary
		if library == null:
			return "%s is not an AnimationLibrary" % path
		for animation: String in pair[1]:
			if not library.has_animation(animation):
				return "%s has no %s animation" % [path, animation]
			var tracks := library.get_animation(animation)
			if tracks.find_track(^"Doll:cell", Animation.TYPE_VALUE) < 0:
				return "%s's %s has no Doll:cell track" % [path, animation]
	return ""


func test_s02_music_loops_forward() -> Variant:
	var music := load("res://assets/audio/music_forest_adventure.wav") as AudioStreamWAV
	if music == null:
		return "music_forest_adventure.wav is missing"
	if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return "music_forest_adventure.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % music.loop_mode
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_swing", "sfx_jump"]:
		var stream := load("res://assets/audio/%s.wav" % sound) as AudioStreamWAV
		if stream == null:
			return "%s.wav is missing" % sound
		if stream.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			return "%s.wav loops, but only the music should" % sound
	return ""


func test_s02_shell_autoloads() -> Variant:
	for autoload in AUTOLOADS:
		var setting := _autoload_path(autoload)
		if setting != AUTOLOADS[autoload]:
			return "autoload %s is '%s', expected %s (Project Settings > Globals)" % [
					autoload, setting, AUTOLOADS[autoload]]
		if get_tree().root.get_node_or_null(autoload) == null:
			return "autoload %s isn't running: tick its Enable box" % autoload
	return ""


func test_s02_buses_from_the_shell() -> Variant:
	var layout: String = ProjectSettings.get_setting("audio/buses/default_bus_layout", "")
	if layout != "res://shell/default_bus_layout.tres":
		return "Default Bus Layout is '%s', expected res://shell/default_bus_layout.tres" % layout
	for bus: String in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			return "there is no %s bus" % bus
	return ""


func test_s02_title_has_logo_and_music() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var logo := title.get_node_or_null("Logo") as TextureRect
	var music := title.get_node_or_null("Music") as AudioStreamPlayer
	var err := ""
	if logo == null or logo.texture == null or logo.texture.resource_path != "res://assets/ui/title_logo.png":
		err = "Title > Logo must show assets/ui/title_logo.png"
	elif music == null or music.stream == null \
			or music.stream.resource_path != "res://assets/audio/music_forest_adventure.wav":
		err = "Title > Music's Stream must be assets/audio/music_forest_adventure.wav"
	elif music.bus != &"Music" or not music.autoplay:
		err = "Title > Music must autoplay on the Music bus"
	title.free()
	return err


# While the mouse is in use the menu picks nothing out; the first key press
# after that picks out the first button, and does not press it.
func test_s02_mouse_leaves_the_menu_unfocused() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate() as Control
	add_child(title)
	await get_tree().process_frame
	var new_game := title.get_node("Menu/NewGame") as Button
	var at_start := new_game.has_focus()
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(2, 2)
	motion.global_position = Vector2(2, 2)
	Input.parse_input_event(motion)
	await get_tree().process_frame
	await get_tree().process_frame
	var with_mouse := get_viewport().gui_get_focus_owner()
	var key := InputEventKey.new()
	key.physical_keycode = KEY_DOWN
	key.keycode = KEY_DOWN
	key.pressed = true
	Input.parse_input_event(key)
	await get_tree().process_frame
	await get_tree().process_frame
	var with_keys := new_game.has_focus()
	var picker_open := (title.get_node("SlotPicker") as CanvasItem).visible
	key = InputEventKey.new()
	key.physical_keycode = KEY_DOWN
	key.keycode = KEY_DOWN
	Input.parse_input_event(key)
	await get_tree().process_frame
	title.free()
	if not at_start:
		return "before any input, New Game should have the focus"
	if with_mouse != null:
		return "after the mouse moved, %s still has the focus; nothing should" % with_mouse.name
	if not with_keys or picker_open:
		return "the first key press after the mouse must focus New Game and press nothing (focused %s, slot picker open %s)" % [with_keys, picker_open]
	return ""


# Step 3: actions in the Input Map ----------------------------------------

## Each action's keys (physical key codes) and controller buttons.
const BINDINGS: Dictionary[StringName, Array] = {
	&"move_left": [[KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT]],
	&"move_right": [[KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT]],
	&"down": [[KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN]],
	&"jump": [[KEY_SPACE], [JOY_BUTTON_A]],
	&"attack": [[KEY_J], [JOY_BUTTON_X]],
	&"dash": [[KEY_L, KEY_SHIFT], [JOY_BUTTON_RIGHT_SHOULDER]],
	&"guard": [[KEY_K], [JOY_BUTTON_LEFT_SHOULDER]],
	&"talk": [[KEY_E], [JOY_BUTTON_Y]],
	&"pause": [[KEY_ESCAPE], [JOY_BUTTON_START]],
}
## The left stick's axis and direction for each action it drives, and the
## action's deadzone.
const STICK: Dictionary[StringName, Array] = {
	&"move_left": [JOY_AXIS_LEFT_X, -1.0, 0.25],
	&"move_right": [JOY_AXIS_LEFT_X, 1.0, 0.25],
	&"down": [JOY_AXIS_LEFT_Y, 1.0, 0.5],
}
## The names Options > Controls shows, in order.
const CONTROL_NAMES: Array[String] = [
	"Move left", "Move right", "Down", "Jump", "Attack", "Dash", "Guard", "Talk", "Pause",
]


func test_s03_bindings() -> Variant:
	for action in BINDINGS:
		if not InputMap.has_action(action):
			return "there is no %s action in the Input Map" % action
		var keys: Array[int] = []
		var buttons: Array[int] = []
		var stick: Array = []
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				keys.append((event as InputEventKey).physical_keycode)
			elif event is InputEventJoypadButton:
				buttons.append((event as InputEventJoypadButton).button_index)
			elif event is InputEventJoypadMotion:
				var motion := event as InputEventJoypadMotion
				stick = [motion.axis, motion.axis_value]
		var want: Array = BINDINGS[action]
		keys.sort()
		var want_keys: Array[int] = []
		want_keys.assign(want[0])
		want_keys.sort()
		if keys != want_keys:
			return "%s's keys are %s, expected %s (use Physical Keycode)" % [
					action, _key_names(keys), _key_names(want_keys)]
		if buttons != Array(want[1], TYPE_INT, "", null):
			return "%s's controller buttons are %s, expected %s" % [action, buttons, want[1]]
		if STICK.has(action) and stick != STICK[action].slice(0, 2):
			return "%s's stick is %s, expected axis %d at %.0f" % [action, stick, STICK[action][0], STICK[action][1]]
	return ""


func test_s03_stick_deadzones() -> Variant:
	for action: StringName in STICK:
		var deadzone := InputMap.action_get_deadzone(action)
		if not is_equal_approx(deadzone, STICK[action][2]):
			return "%s's deadzone is %.2f, expected %.2f" % [action, deadzone, STICK[action][2]]
	return ""


func test_s03_actions_are_remappable() -> Variant:
	var settings := get_tree().root.get_node_or_null("Settings")
	if settings == null:
		return "there is no Settings autoload"
	var listed: Array = (settings.get(&"REMAPPABLE") as Dictionary).keys()
	if listed != BINDINGS.keys():
		return "Settings.REMAPPABLE lists %s, expected %s in that order" % [listed, BINDINGS.keys()]
	return ""


func test_s03_controls_list_the_actions() -> Variant:
	var options := (load("res://shell/options.tscn") as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	var grid := options.get_node("Controls/Panel/Scroll/Menu/Grid") as GridContainer
	var names: Array[String] = []
	for child in grid.get_children():
		if child is Label:
			names.append((child as Label).text)
	options.free()
	for label in CONTROL_NAMES:
		if label not in names:
			return "Options > Controls doesn't list %s (it lists %s)" % [label, names]
	return ""


func _key_names(codes: Array[int]) -> String:
	var names := PackedStringArray()
	for code in codes:
		names.append(OS.get_keycode_string(code))
	return "[%s]" % ", ".join(names)


# Step 4: the first forest -------------------------------------------------

const CELL := 16
## The level in cells: 40 across and 11 down.
const LEVEL_CELLS := Vector2i(40, 11)
## The floor's top row, and the pit in it: columns 14 to 16.
const FLOOR_ROW := 8
const PIT := [14, 15, 16]
## The two logs: [row, first column, last column].
const LOGS: Array[Array] = [[5, 7, 9], [4, 31, 33]]


func test_s04_two_layers_share_a_tileset() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var ground := level.get_node_or_null("Ground") as TileMapLayer
	var deco := level.get_node_or_null("Deco") as TileMapLayer
	var err := ""
	if ground == null or deco == null:
		err = "Level needs Ground and Deco, both TileMapLayers"
	elif ground.get_index() > deco.get_index():
		err = "Ground must be above Deco in the Scene dock, so Deco is drawn over it"
	elif ground.tile_set == null or ground.tile_set != deco.tile_set:
		err = "Ground and Deco must use the same TileSet (scenes/forest_tiles.tres)"
	elif ground.tile_set.tile_size != Vector2i(CELL, CELL):
		err = "the TileSet's tile size is %s, expected 16 x 16" % ground.tile_set.tile_size
	elif ground.tile_set.get_source_count() != 1:
		err = "the TileSet has %d tile sources, expected only forest_ground" % ground.tile_set.get_source_count()
	elif ground.tile_set.get_physics_layers_count() < 1:
		err = "the TileSet needs a physics layer"
	level.free()
	return err


# Until step 25 opens both ends for the way in and the way out.
func test_s04_s24_floor_banks_and_pit() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var ground := level.get_node("Ground") as TileMapLayer
	var err := ""
	for x in LEVEL_CELLS.x:
		var open := x in PIT
		for y in range(FLOOR_ROW, LEVEL_CELLS.y):
			var has := ground.get_cell_source_id(Vector2i(x, y)) != -1
			if has == open:
				err = "Ground %s a tile at (%d, %d); the floor is rows 8 to 10 and the pit columns 14 to 16" % [
						"has" if has else "has no", x, y]
				break
		if err != "":
			break
	for y in range(3, FLOOR_ROW):
		if err == "" and (ground.get_cell_source_id(Vector2i(0, y)) == -1
				or ground.get_cell_source_id(Vector2i(LEVEL_CELLS.x - 1, y)) == -1):
			err = "Ground needs a bank at both ends of row %d" % y
	level.free()
	return err


func test_s04_deco_tiles_are_not_solid() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var deco := level.get_node("Deco") as TileMapLayer
	var err := ""
	if deco.get_used_cells().is_empty():
		err = "Deco has no tiles: paint the tufts, the flowers and the thorns"
	for cell in deco.get_used_cells():
		if deco.get_cell_tile_data(cell).get_collision_polygons_count(0) > 0:
			err = "the Deco tile at %s has a collision polygon" % cell
			break
	level.free()
	return err


# A log is a thin slab that only stops what comes down onto it.
func test_s04_logs_are_one_way_slabs() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var ground := level.get_node("Ground") as TileMapLayer
	var err := ""
	for platform in LOGS:
		for x in range(platform[1], platform[2] + 1):
			var data := ground.get_cell_tile_data(Vector2i(x, platform[0]))
			# On the TileSet's first physics layer, or from step 26 on its
			# own, platforms.
			var on := -1
			for p in ground.tile_set.get_physics_layers_count():
				if on < 0 and data != null and data.get_collision_polygons_count(p) > 0:
					on = p
			if on < 0 or data.get_collision_polygons_count(on) != 1:
				err = "the log at (%d, %d) needs one collision polygon" % [x, platform[0]]
			elif not data.is_collision_polygon_one_way(on, 0):
				err = "the log tile at (%d, %d) isn't One Way" % [x, platform[0]]
			else:
				var lowest := -8.0
				for point in data.get_collision_polygon_points(on, 0):
					lowest = maxf(lowest, point.y)
				if lowest > -1.0:
					err = "the log's polygon reaches y = %.0f in the tile; it should cover only the log, down to -2" % lowest
			if err != "":
				break
		if err != "":
			break
	level.free()
	return err


# Until step 25 opens both ends.
func test_s04_s24_floor_is_solid_and_the_pit_is_open() -> Variant:
	var level := await _open_level()
	var space := level.get_world_2d().direct_space_state
	var checks: Dictionary[Vector2, bool] = {
		Vector2(80, 136): true,     # the floor
		Vector2(8, 80): true,       # the left bank
		Vector2(632, 80): true,     # the right bank
		Vector2(400, 104): true,    # the raised bank in the middle
		Vector2(128, 82): true,     # a log
		Vector2(128, 92): false,    # under the log
		Vector2(240, 150): false,   # the pit
		Vector2(80, 100): false,    # open air
	}
	var err := ""
	for at in checks:
		var query := PhysicsPointQueryParameters2D.new()
		query.position = at
		var solid := not space.intersect_point(query).is_empty()
		if solid != checks[at]:
			err = "the point %s is %s, expected %s" % [
					at, "solid" if solid else "open", "solid" if checks[at] else "open"]
			break
	level.free()
	return err


# Things later parts add to forest_1 that act on the hero by themselves.
const LATER_ACTORS: PackedStringArray = ["FallingLog", "ThornTrap", "ThornTrap2",
		"ThornTrap3", "DoubleTrap", "Thornback", "Hermit", "Shrine", "Berries"]


# The level in the tree, two physics frames later, when its bodies exist.
# From step 11 the training dummy swings at whoever comes near, and Part 3
# adds a falling log, thorn traps and a thornback; tests of other things
# take them out first.
func _open_level(keep_dummy := false) -> Node2D:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate() as Node2D
	var dummy := level.get_node_or_null("Dummy")
	if dummy != null and not keep_dummy:
		level.remove_child(dummy)
		dummy.free()
	for later in LATER_ACTORS:
		var node := level.get_node_or_null(later)
		if node != null:
			level.remove_child(node)
			node.free()
	add_child(level)
	_skip_intro(level)
	await _wait_physics(2)
	return level


# From step 25 a level opens with its intro, the hero out of the player's
# hands; tests of other things go straight to Play. The level's Flow enters
# Intro as the level gets ready, so this is in time for the first frame.
func _skip_intro(level: Node) -> void:
	var flow := level.get_node_or_null("Flow")
	if flow != null and flow.get("state") != null and (flow.get("state") as Node).name == &"Intro":
		flow.call("transition_to", &"Play")


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Step 5: the hero, as a box -----------------------------------------------

const HERO_SCENE := "res://scenes/hero.tscn"
const DOLL_LAYERS: PackedStringArray = ["Body", "Tunic", "Hair", "Sword", "Shield"]
## Where the hero starts: on the floor near the left bank.
const START := Vector2(48, 128)


func test_s05_hero_scene() -> Variant:
	var scene := load(HERO_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % HERO_SCENE
	var hero := scene.instantiate()
	var shape := hero.get_node_or_null("Shape") as CollisionShape2D
	var doll := hero.get_node_or_null("Doll") as Node2D
	var err := ""
	if not (hero is CharacterBody2D):
		err = "the hero's root is a %s, expected a CharacterBody2D" % hero.get_class()
	elif shape == null or not (shape.shape is RectangleShape2D):
		err = "Hero > Shape must hold a RectangleShape2D"
	elif (shape.shape as RectangleShape2D).size != Vector2(10, 26) or shape.position != Vector2(0, -13):
		err = "Hero > Shape must be 10 by 26 at (0, -13), so its bottom edge is on the hero's origin"
	elif doll == null:
		err = "Hero needs a Node2D named Doll that holds the layers"
	elif not hero.is_in_group(&"hero"):
		err = "Hero must be in the hero group"
	else:
		for i in DOLL_LAYERS.size():
			var layer := doll.get_node_or_null(DOLL_LAYERS[i]) as Sprite2D
			if layer == null or layer.get_index() != i:
				err = "Hero > Doll's Sprite2D layers must be %s, in that order" % ", ".join(DOLL_LAYERS)
			elif layer.hframes != 8 or layer.vframes != 8 or layer.offset != Vector2(0, -12):
				err = "Hero > Doll > %s needs Hframes 8, Vframes 8 and Offset (0, -12)" % layer.name
			if err != "":
				break
	hero.free()
	return err


func test_s05_hero_starts_on_the_floor() -> Variant:
	var level := await _open_level()
	var hero := level.get_node_or_null("Hero") as CharacterBody2D
	if hero == null:
		level.free()
		return "Level needs the hero scene, named Hero"
	var start := hero.position
	await _wait_physics(20)
	var on_floor := hero.is_on_floor()
	var settled := hero.position
	level.free()
	# Two physics frames have run, so the floor may have nudged them a hair.
	if start.distance_to(START) > 0.5:
		return "the hero starts at %s, expected %s" % [start, START]
	if not on_floor or absf(settled.y - START.y) > 1.0:
		return "after a third of a second the hero is at y %.1f and %s the floor; expected standing at %.0f" % [
				settled.y, "on" if on_floor else "off", START.y]
	return ""


# Holds actions down for a number of physics frames, then lets them go.
func _hold(actions: Array[StringName], frames: int) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame


# The distance the hero covers along the floor in a second, once at speed.
func _speed_with(actions: Array[StringName]) -> float:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	# On the open floor between the left bank and the pit.
	hero.position = Vector2(130 if &"move_right" in actions else 190, 128)
	for action in actions:
		Input.action_press(action)
	await _wait_physics(15)
	var from := hero.position.x
	await _wait_physics(30)
	var covered := (hero.position.x - from) * 2.0
	for action in actions:
		Input.action_release(action)
	level.free()
	return covered


func test_s05_runs_at_90() -> Variant:
	var right := await _speed_with([&"move_right"])
	var left := await _speed_with([&"move_left"])
	if absf(right - 90.0) > 3.0:
		return "running right covers %.1f px a second, expected 90" % right
	if absf(left + 90.0) > 3.0:
		return "running left covers %.1f px a second, expected -90" % left
	return ""


func test_s05_faces_the_way_it_moves() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var doll := hero.get_node("Doll") as Node2D
	hero.position = Vector2(560, 128)
	await _hold([&"move_left"], 6)
	var left := doll.scale.x
	await _hold([&"move_right"], 6)
	var right := doll.scale.x
	level.free()
	if left != -1.0 or right != 1.0:
		return "the doll's X scale is %s after moving left and %s after moving right; expected -1 and 1" % [left, right]
	return ""


# The highest the hero's feet get above where they started.
func _jump_height(hero: CharacterBody2D, hold_frames: int) -> float:
	var floor_y := hero.position.y
	var highest := 0.0
	Input.action_press(&"jump")
	for i in 70:
		if i == hold_frames:
			Input.action_release(&"jump")
		await get_tree().physics_frame
		highest = maxf(highest, floor_y - hero.position.y)
	Input.action_release(&"jump")
	return highest


func test_s05_jump_height_follows_the_button() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(560, 128)
	await _wait_physics(10)
	var full := await _jump_height(hero, 60)
	await _wait_physics(20)
	var tap := await _jump_height(hero, 3)
	await _wait_physics(20)
	var landed := hero.is_on_floor()
	level.free()
	if absf(full - 52.0) > 5.0:
		return "a held jump rises %.1f px, expected about 52" % full
	if tap > full - 12.0:
		return "a tapped jump rises %.1f px against %.1f for a held one; letting go early should cut it short" % [tap, full]
	if not landed:
		return "the hero didn't land again"
	return ""


func test_s05_jumps_up_through_a_log_and_stands_on_it() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	# Under the first log, whose top is at y = 80.
	hero.position = Vector2(136, 128)
	await _wait_physics(6)
	Input.action_press(&"jump")
	await _wait_physics(90)
	Input.action_release(&"jump")
	var at := hero.position.y
	var on_floor := hero.is_on_floor()
	level.free()
	if absf(at - 80.0) > 1.0 or not on_floor:
		return "after jumping under the log the hero is at y %.1f; expected standing on it at 80" % at
	return ""


# Until step 25, where the level's Edges take over.
func test_s05_s24_banks_stop_the_hero() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	await _hold([&"move_left"], 60)
	var at := hero.position.x
	level.free()
	if at < 36.0:
		return "the hero ran into the left bank: x is %.1f, and the bank's face is at 32" % at
	return ""


# Step 6: title, pause, camera and parallax --------------------------------

const TEST_SAVES := "user://test_saves"


func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	return ""


func test_s06_title_opens_the_forest() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != LEVEL_SCENE:
		return "Title's Game Scene is '%s', expected %s" % [game_scene, LEVEL_SCENE]
	return ""


func test_s06_new_game_opens_the_forest() -> Variant:
	var saves := _use_test_saves()
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await get_tree().process_frame
	(title.get_node("Menu/NewGame") as Button).pressed.emit()
	await get_tree().process_frame
	(title.get_node("SlotPicker/Panel/Menu/Slot1") as Button).pressed.emit()
	await get_tree().create_timer(0.6).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(title):
		_close(title)
	_restore_saves(saves)
	return "" if opened == LEVEL_SCENE else "New Game > Slot 1 opened %s, expected %s" % [opened, LEVEL_SCENE]


func test_s06_level_has_music_and_pause_menu() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var music := level.get_node_or_null("Music") as AudioStreamPlayer
	var pause := level.get_node_or_null("PauseMenu") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay \
			or music.stream.resource_path != "res://assets/audio/music_forest_adventure.wav":
		err = "Level needs a Music player that autoplays music_forest_adventure.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "Level needs the shell's pause menu, named PauseMenu"
	level.free()
	return err


func test_s06_camera_follows_with_limits() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var camera := level.get_node_or_null("Hero/Camera") as Camera2D
	var err := ""
	if camera == null:
		err = "the Hero in the level needs a Camera2D child named Camera"
	elif camera.position != Vector2(0, -24):
		err = "Hero > Camera's Position is %s, expected (0, -24)" % camera.position
	elif [camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom] != [0, -4, 640, 176]:
		err = "Hero > Camera's limits are %s, expected left 0, top -4, right 640, bottom 176" % [
				[camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom]]
	level.free()
	return err


# The camera looks ahead the way the hero faces, and turns with them.
func test_s06_camera_looks_ahead() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var camera := hero.get_node("Camera") as Camera2D
	hero.position = Vector2(400, 96)
	await _hold([&"move_right"], 4)
	await get_tree().create_timer(1.5).timeout
	var right := camera.offset.x
	await _hold([&"move_left"], 4)
	await get_tree().create_timer(1.5).timeout
	var left := camera.offset.x
	level.free()
	if right < 20.0 or left > -20.0:
		return "the camera's offset is %.1f facing right and %.1f facing left; expected about 24 and -24" % [right, left]
	return ""


func test_s06_two_parallax_layers_behind() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var ground := level.get_node_or_null("Ground")
	var err := ""
	for pair: Array in [["FarTrees", 0.25, "forest_back_far.png"], ["NearTrees", 0.5, "forest_back_near.png"]]:
		var layer := level.get_node_or_null(pair[0]) as Parallax2D
		var picture := layer.get_node_or_null("Picture") as Sprite2D if layer != null else null
		if layer == null or picture == null or picture.texture == null:
			err = "Level needs a Parallax2D named %s with a Sprite2D named Picture" % pair[0]
		elif not picture.texture.resource_path.ends_with(pair[2]):
			err = "%s > Picture must show %s" % [pair[0], pair[2]]
		elif not is_equal_approx(layer.scroll_scale.x, pair[1]):
			err = "%s's Scroll Scale x is %.2f, expected %.2f" % [pair[0], layer.scroll_scale.x, pair[1]]
		elif layer.repeat_size.x != 320.0:
			err = "%s's Repeat Size x is %.0f, expected 320" % [pair[0], layer.repeat_size.x]
		elif layer.get_index() > ground.get_index():
			err = "%s must be above Ground in the Scene dock, so it is drawn behind" % pair[0]
		if err != "":
			break
	level.free()
	return err


# Pausing stops the hero; Resume lets them go on.
func test_s06_pause_stops_the_hero() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(80, 128)
	Input.action_press(&"move_right")
	await _wait_physics(10)
	var pause := level.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	var start := hero.position
	await _wait_physics(20)
	var moved := hero.position.distance_to(start)
	var paused := get_tree().paused and pause.visible
	pause.call(&"close")
	var unpaused := not get_tree().paused
	await _wait_physics(20)
	var runs := hero.position.x > start.x + 10.0
	Input.action_release(&"move_right")
	level.free()
	get_tree().paused = false
	if not paused:
		return "PauseMenu.open() must pause the game and show the menu"
	if moved > 0.001:
		return "the hero moved %.3f px while the game was paused" % moved
	if not unpaused or not runs:
		return "after Resume the hero must run on"
	return ""


func test_s06_pause_and_resume_by_action() -> Variant:
	var level := await _open_level()
	var pause := level.get_node("PauseMenu") as CanvasLayer
	var err := ""
	for closer: StringName in [&"pause", &"ui_cancel"]:
		await _press(&"pause")
		if not pause.visible or not get_tree().paused:
			err = "pause didn't open the pause menu"
			break
		await _press(closer)
		if pause.visible or get_tree().paused:
			err = "%s didn't close the pause menu" % closer
			break
	level.free()
	get_tree().paused = false
	return err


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


# Points Saves at a test folder, empty, so tests never touch the player's own
# saves. Returns what to put back.
func _use_test_saves() -> Dictionary:
	var saves := get_tree().root.get_node("Saves")
	var saved := {"dir": saves.get(&"save_dir"), "slot": saves.get(&"slot"), "state": saves.get(&"state")}
	saves.set(&"save_dir", TEST_SAVES)
	_clear_test_saves()
	return saved


func _restore_saves(saved: Dictionary) -> void:
	var saves := get_tree().root.get_node("Saves")
	_clear_test_saves()
	saves.set(&"save_dir", saved["dir"])
	saves.set(&"slot", saved["slot"])
	saves.set(&"state", saved["state"])


func _clear_test_saves() -> void:
	var dir := ProjectSettings.globalize_path(TEST_SAVES)
	if not DirAccess.dir_exists_absolute(dir):
		return
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Step 7: save data for this game -----------------------------------------

func _game() -> Node:
	return get_tree().root.get_node("Game")


func test_s07_game_autoload_sets_the_save_format() -> Variant:
	var setting := _autoload_path("Game")
	if setting != "res://scripts/game.gd":
		return "autoload Game is '%s', expected res://scripts/game.gd" % setting
	var saves := get_tree().root.get_node("Saves")
	if saves.get(&"version") != 1:
		return "Saves.version is %s, expected 1 (Game sets it)" % saves.get(&"version")
	var defaults: Dictionary = saves.get(&"defaults")
	for key: String in ["health", "level", "checkpoint"]:
		if not defaults.has(key):
			return "Saves.defaults has no %s (it holds %s)" % [key, defaults]
	if defaults["health"] != 5 or defaults["level"] != 1 or defaults["checkpoint"] != 0:
		return "a new run must start with 5 hearts in level 1 at checkpoint 0, not %s" % defaults
	return ""


func test_s07_health_and_progress_save_and_load() -> Variant:
	var game := _game()
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	saves.call(&"new_run", 2)
	game.call(&"set_health", 2)
	game.call(&"reach", 2, 1)
	game.call(&"reach", 1, 3)
	game.call(&"reach", 2, 0)
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var fresh: int = game.call(&"health")
	var loaded: bool = saves.call(&"load_run", 2)
	var health: int = game.call(&"health")
	var level: int = game.call(&"level")
	var checkpoint: int = game.call(&"checkpoint")
	game.call(&"set_health", 9)
	var capped: int = game.call(&"health")
	_restore_saves(saved)
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if fresh != 5:
		return "a new run starts with %d hearts, expected 5" % fresh
	if not loaded or health != 2 or level != 2 or checkpoint != 1:
		return "after load: loaded %s, %d hearts, level %d, checkpoint %d; expected true, 2, 2, 1" % [
				loaded, health, level, checkpoint]
	if capped != 5:
		return "set_health(9) gave %d hearts; health stops at 5" % capped
	return ""


# A save from before a key existed still loads, and the key takes its
# default. A later version's save counts as broken.
func test_s07_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"level": 3}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"level": 2}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var level: int = _game().call(&"level")
	var health: int = _game().call(&"health")
	var newer_loads: bool = saves.call(&"load_run", 3)
	_restore_saves(saved)
	if not old_loads or level != 3 or health != 5:
		return "a save with only a level gave loaded %s, level %d, %d hearts; expected true, 3, 5" % [
				old_loads, level, health]
	if newer_loads:
		return "a save from version 2 loaded, but this game writes version 1"
	return ""


func test_s07_broken_main_falls_back_to_bak() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	saves.call(&"new_run", 1)
	_game().call(&"set_health", 4)
	saves.call(&"save_run")
	_game().call(&"set_health", 3)
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path(TEST_SAVES + "/slot_1.json")
	var bak_exists := FileAccess.file_exists(path + ".bak")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var health: int = _game().call(&"health")
	_restore_saves(saved)
	if not bak_exists:
		return "the second save didn't keep the first as slot_1.json.bak"
	if not loaded or health != 4:
		return "with slot_1.json broken, load gave %s with %d hearts; expected the .bak (4)" % [loaded, health]
	return ""


func test_s07_pause_save_and_continue() -> Variant:
	var saved := _use_test_saves()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 3)
	var level := await _open_level()
	var pause := level.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	(pause.get_node("Dim/Panel/Menu/Save") as Button).pressed.emit()
	var heading := (pause.get_node("Dim/Panel/Menu/Heading") as Label).text
	level.free()
	get_tree().paused = false
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	add_child(title)
	await get_tree().process_frame
	var can_continue := not (title.get_node("Menu/Continue") as Button).disabled
	title.free()
	var file := _read_json(TEST_SAVES + "/slot_3.json")
	_restore_saves(saved)
	if heading != "Saved":
		return "the pause menu says '%s' after Save, expected Saved" % heading
	var state: Dictionary = file.get("state", {})
	if file.get("version") != 1.0 or state.get("level") != 1.0 or state.get("health") != 5.0:
		return "slot_3.json holds %s, expected version 1, level 1 and 5 hearts" % file
	if not can_continue:
		return "Continue is still disabled on the title after a save"
	return ""


func _read_json(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text) if text != "" else null
	return data if data is Dictionary else {}


func _write_json(path: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()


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
