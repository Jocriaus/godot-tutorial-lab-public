# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const ROOM_SCENE := "res://scenes/room_1.tscn"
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


func test_s01_room_scene_is_node2d() -> Variant:
	var scene := load(ROOM_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % ROOM_SCENE
	var room := scene.instantiate()
	var script := room.get_script() as Script
	var err := ""
	if not (room is Node2D) or room.name != &"Room":
		err = "the scene's root is %s '%s', expected a Node2D named Room" % [room.get_class(), room.name]
	elif script == null or not script.can_instantiate():
		err = "Room has no working script (res://scripts/room.gd)"
	room.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_room() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != ROOM_SCENE:
		return "main scene is '%s', expected %s" % [main, ROOM_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/workshop_ground.png",
	"res://assets/art/workshop_back.png",
	"res://assets/art/workshop_props.png",
	"res://assets/art/workshop_coin.tres",
	"res://assets/art/workshop_flag.tres",
	"res://assets/art/workshop_bell.tres",
	"res://assets/art/workshop_effects.tres",
	"res://assets/art/char_runner_p1_0bas_body_v01.png",
	"res://assets/art/char_runner_1out_wear_v01.tres",
	"res://assets/audio/music_workshop_run.wav",
	"res://assets/audio/ui_confirm.wav",
	"res://assets/ui/ui_kit.tres",
	"res://assets/ui/title_logo.png",
	"res://assets/ui/prompt_glyphs.png",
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
## The runner's animations, from the doll's two pages.
const RUNNER_ANIMATIONS: PackedStringArray = [
	"idle", "walk", "run", "walk_to_run", "run_to_walk", "jump", "fall", "land", "push",
]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# The three ready-made layers each hold every animation. The body's
# SpriteFrames is not in the starter: step 8 builds it by hand.
func test_s02_runner_layers_hold_every_animation() -> Variant:
	for layer: String in ["1out_wear", "4har_hair", "5hat_pcap"]:
		var frames := load("res://assets/art/char_runner_%s_v01.tres" % layer) as SpriteFrames
		if frames == null:
			return "char_runner_%s_v01.tres is not a SpriteFrames" % layer
		for animation in RUNNER_ANIMATIONS:
			if not frames.has_animation(animation):
				return "char_runner_%s_v01.tres has no %s animation" % [layer, animation]
		if frames.get_frame_count(&"walk") != 6 or frames.get_frame_count(&"run") != 6:
			return "walk and run must have 6 frames each in char_runner_%s_v01.tres" % layer
	return ""


func test_s02_music_loops_forward() -> Variant:
	var music := load("res://assets/audio/music_workshop_run.wav") as AudioStreamWAV
	if music == null:
		return "music_workshop_run.wav is missing"
	if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return "music_workshop_run.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % music.loop_mode
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_coin"]:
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
			or music.stream.resource_path != "res://assets/audio/music_workshop_run.wav":
		err = "Title > Music's Stream must be assets/audio/music_workshop_run.wav"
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
	&"run": [[KEY_SHIFT], [JOY_BUTTON_X]],
	&"jump": [[KEY_SPACE], [JOY_BUTTON_A]],
	&"interact": [[KEY_E], [JOY_BUTTON_B]],
	&"pause": [[KEY_ESCAPE], [JOY_BUTTON_START]],
}
## The left stick's axis and direction for each action it drives.
const STICK: Dictionary[StringName, Array] = {
	&"move_left": [JOY_AXIS_LEFT_X, -1.0],
	&"move_right": [JOY_AXIS_LEFT_X, 1.0],
}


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
		if STICK.has(action) and stick != STICK[action]:
			return "%s's stick is %s, expected axis %d at %.0f" % [action, stick, STICK[action][0], STICK[action][1]]
	return ""


func test_s03_move_deadzones() -> Variant:
	for action: StringName in STICK:
		var deadzone := InputMap.action_get_deadzone(action)
		if not is_equal_approx(deadzone, 0.25):
			return "%s's deadzone is %.2f, expected 0.25" % [action, deadzone]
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
	var want: Array[String] = ["Move left", "Move right", "Run", "Jump", "Use", "Pause"]
	for label in want:
		if label not in names:
			return "Options > Controls doesn't list %s (it lists %s)" % [label, names]
	return ""


func _key_names(codes: Array[int]) -> String:
	var names := PackedStringArray()
	for code in codes:
		names.append(OS.get_keycode_string(code))
	return "[%s]" % ", ".join(names)


# Step 4: the first room ---------------------------------------------------

const CELL := 16
## The room in cells: 40 across and 11 down.
const ROOM_CELLS := Vector2i(40, 11)
## The pit in the floor: columns 14 to 16.
const PIT := [14, 15, 16]
## The three ledges: [row, first column, last column].
const LEDGES: Array[Array] = [[6, 8, 10], [5, 20, 23], [7, 27, 29]]


func test_s04_two_layers_share_a_tileset() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	var back := room.get_node_or_null("Back") as TileMapLayer
	var ground := room.get_node_or_null("Ground") as TileMapLayer
	var err := ""
	if back == null or ground == null:
		err = "Room needs Back and Ground, both TileMapLayers"
	elif back.get_index() > ground.get_index():
		err = "Back must be above Ground in the Scene dock, so it is drawn first"
	elif ground.tile_set == null or ground.tile_set != back.tile_set:
		err = "Back and Ground must use the same TileSet (scenes/workshop_tiles.tres)"
	elif ground.tile_set.tile_size != Vector2i(CELL, CELL):
		err = "the TileSet's tile size is %s, expected 16 x 16" % ground.tile_set.tile_size
	elif ground.tile_set.get_source_count() != 2:
		err = "the TileSet has %d tile sources, expected the ground and the back sheets" % ground.tile_set.get_source_count()
	elif ground.tile_set.get_physics_layers_count() != 1:
		err = "the TileSet needs one physics layer"
	room.free()
	return err


func test_s04_floor_walls_and_ceiling() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	var ground := room.get_node("Ground") as TileMapLayer
	var back := room.get_node("Back") as TileMapLayer
	var err := ""
	for x in ROOM_CELLS.x:
		var open := x in PIT
		for y: int in [0, 9, 10]:
			var has := ground.get_cell_source_id(Vector2i(x, y)) != -1
			if y == 0 and not has:
				err = "Ground has no ceiling tile at (%d, 0)" % x
			elif y > 0 and has == open:
				err = "Ground %s a floor tile at (%d, %d); the pit is columns 14 to 16" % [
						"has" if has else "has no", x, y]
		if err != "":
			break
	for y in range(1, 9):
		if err == "" and (ground.get_cell_source_id(Vector2i(0, y)) == -1
				or ground.get_cell_source_id(Vector2i(ROOM_CELLS.x - 1, y)) == -1):
			err = "Ground needs a wall tile at both ends of row %d" % y
	if err == "" and back.get_used_rect() != Rect2i(Vector2i.ZERO, ROOM_CELLS):
		err = "Back covers %s, expected the whole room, 40 by 11 cells from (0, 0)" % back.get_used_rect()
	room.free()
	return err


func test_s04_back_tiles_are_not_solid() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	var back := room.get_node("Back") as TileMapLayer
	var err := ""
	for cell in back.get_used_cells():
		if back.get_cell_tile_data(cell).get_collision_polygons_count(0) > 0:
			err = "the back tile at %s has a collision polygon" % cell
			break
	room.free()
	return err


# A ledge is a thin slab that only stops what comes down onto it.
func test_s04_ledges_are_one_way_slabs() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	var ground := room.get_node("Ground") as TileMapLayer
	var err := ""
	for ledge in LEDGES:
		for x in range(ledge[1], ledge[2] + 1):
			var data := ground.get_cell_tile_data(Vector2i(x, ledge[0]))
			if data == null or data.get_collision_polygons_count(0) != 1:
				err = "the ledge at (%d, %d) needs one collision polygon" % [x, ledge[0]]
			elif not data.is_collision_polygon_one_way(0, 0):
				err = "the ledge tile at (%d, %d) isn't One Way" % [x, ledge[0]]
			else:
				var lowest := -8.0
				for point in data.get_collision_polygon_points(0, 0):
					lowest = maxf(lowest, point.y)
				if lowest > -2.0:
					err = "the ledge's polygon reaches y = %.0f in the tile; it should cover only the board, down to -3" % lowest
			if err != "":
				break
		if err != "":
			break
	room.free()
	return err


func test_s04_floor_is_solid_and_the_pit_is_open() -> Variant:
	var room := await _open_room()
	var space := room.get_world_2d().direct_space_state
	var checks: Dictionary[Vector2, bool] = {
		Vector2(80, 152): true,     # the floor
		Vector2(8, 80): true,       # the left wall
		Vector2(632, 80): true,     # the right wall
		Vector2(300, 8): true,      # the ceiling
		Vector2(144, 98): true,     # a ledge's board
		Vector2(144, 108): false,   # under the ledge
		Vector2(240, 152): false,   # the pit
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
	room.free()
	return err


# The room in the tree, two physics frames later, when its bodies exist.
# Things Part 2 adds that move or get in the way (the lift, the platforms,
# the crate) are taken out, so they can't upset a test about something else.
func _open_room() -> Node2D:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate() as Node2D
	for moving: String in ["Lift", "Platforms", "Crate"]:
		if room.has_node(moving):
			room.get_node(moving).free()
	add_child(room)
	await _wait_physics(2)
	return room


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Step 5: the runner, as a box ---------------------------------------------

const RUNNER_SCENE := "res://scenes/runner.tscn"
const DOLL_LAYERS: PackedStringArray = ["Body", "Wear", "Hair", "Cap"]


func test_s05_runner_scene() -> Variant:
	var scene := load(RUNNER_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % RUNNER_SCENE
	var runner := scene.instantiate()
	var shape := runner.get_node_or_null("Shape") as CollisionShape2D
	var doll := runner.get_node_or_null("Doll") as Node2D
	var err := ""
	if not (runner is CharacterBody2D):
		err = "the runner's root is a %s, expected a CharacterBody2D" % runner.get_class()
	elif shape == null or not (shape.shape is RectangleShape2D):
		err = "Runner > Shape must hold a RectangleShape2D"
	elif (shape.shape as RectangleShape2D).size != Vector2(8, 22) or shape.position != Vector2(0, -11):
		err = "Runner > Shape must be 8 by 22 at (0, -11), so its bottom edge is on the runner's origin"
	elif doll == null:
		err = "Runner needs a Node2D named Doll that holds the layers"
	elif not runner.is_in_group(&"runner"):
		err = "Runner must be in the runner group"
	else:
		for layer in DOLL_LAYERS:
			if doll.get_node_or_null(layer) == null:
				err = "Runner > Doll needs a layer named %s" % layer
				break
	runner.free()
	return err


func test_s05_runner_starts_on_the_floor() -> Variant:
	var room := await _open_room()
	var runner := room.get_node_or_null("Runner") as CharacterBody2D
	if runner == null:
		room.free()
		return "Room needs the runner scene, named Runner"
	var start := runner.position
	await _wait_physics(20)
	var on_floor := runner.is_on_floor()
	var settled := runner.position
	room.free()
	# Two physics frames have run, so the floor may have nudged them a hair.
	if start.distance_to(Vector2(48, 144)) > 0.5:
		return "the runner starts at %s, expected (48, 144)" % start
	if not on_floor or absf(settled.y - 144.0) > 1.0:
		return "after a third of a second the runner is at y %.1f and %s the floor; expected standing at 144" % [
				settled.y, "on" if on_floor else "off"]
	return ""


# Holds actions down for a number of physics frames, then lets them go.
func _hold(actions: Array[StringName], frames: int) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame


# The distance the runner covers along the floor in a second, once at speed.
func _speed_with(actions: Array[StringName]) -> float:
	var room := await _open_room()
	var runner := room.get_node("Runner") as CharacterBody2D
	runner.position = Vector2(300, 144)
	for action in actions:
		Input.action_press(action)
	await _wait_physics(30)
	var from := runner.position.x
	await _wait_physics(60)
	var covered := runner.position.x - from
	for action in actions:
		Input.action_release(action)
	room.free()
	return covered


func test_s05_walks_at_60_and_runs_at_120() -> Variant:
	var walk := await _speed_with([&"move_right"])
	var run := await _speed_with([&"move_right", &"run"])
	var back := await _speed_with([&"move_left"])
	if absf(walk - 60.0) > 3.0:
		return "walking right covers %.1f px a second, expected 60" % walk
	if absf(run - 120.0) > 4.0:
		return "running right covers %.1f px a second, expected 120" % run
	if absf(back + 60.0) > 3.0:
		return "walking left covers %.1f px a second, expected -60" % back
	return ""


func test_s05_faces_the_way_it_moves() -> Variant:
	var room := await _open_room()
	var runner := room.get_node("Runner") as CharacterBody2D
	var doll := runner.get_node("Doll") as Node2D
	runner.position = Vector2(300, 144)
	await _hold([&"move_left"], 6)
	var left := doll.scale.x
	await _hold([&"move_right"], 6)
	var right := doll.scale.x
	room.free()
	if left != -1.0 or right != 1.0:
		return "the doll's X scale is %s after moving left and %s after moving right; expected -1 and 1" % [left, right]
	return ""


# The highest the runner's feet get above where they started.
func _jump_height(runner: CharacterBody2D, hold_frames: int) -> float:
	var floor_y := runner.position.y
	var highest := 0.0
	Input.action_press(&"jump")
	for i in 70:
		if i == hold_frames:
			Input.action_release(&"jump")
		await get_tree().physics_frame
		highest = maxf(highest, floor_y - runner.position.y)
	Input.action_release(&"jump")
	return highest


func test_s05_jump_height_follows_the_button() -> Variant:
	var room := await _open_room()
	var runner := room.get_node("Runner") as CharacterBody2D
	runner.position = Vector2(300, 144)
	await _wait_physics(10)
	var full := await _jump_height(runner, 60)
	await _wait_physics(20)
	var tap := await _jump_height(runner, 3)
	await _wait_physics(20)
	var landed := runner.is_on_floor()
	room.free()
	if absf(full - 52.0) > 5.0:
		return "a held jump rises %.1f px, expected about 52" % full
	if tap > full - 12.0:
		return "a tapped jump rises %.1f px against %.1f for a held one; letting go early should cut it short" % [tap, full]
	if not landed:
		return "the runner didn't land again"
	return ""


# Walking off an edge still allows a jump for a moment; much later it doesn't.
func test_s05_coyote_time() -> Variant:
	var heights: Array[float] = []
	for wait_frames: int in [3, 20]:
		var room := await _open_room()
		var runner := room.get_node("Runner") as CharacterBody2D
		# At the left edge of the pit, which starts at x = 224.
		runner.position = Vector2(222, 144)
		await _wait_physics(4)
		Input.action_press(&"move_right")
		while runner.is_on_floor():
			await get_tree().physics_frame
		await _wait_physics(wait_frames)
		var from := runner.position.y
		Input.action_press(&"jump")
		await _wait_physics(8)
		heights.append(from - runner.position.y)
		Input.action_release(&"jump")
		Input.action_release(&"move_right")
		room.free()
	if heights[0] < 10.0:
		return "a jump 3 frames after walking off the edge rose %.1f px, expected a real jump" % heights[0]
	if heights[1] > 0.0:
		return "a jump a third of a second after walking off the edge still worked (rose %.1f px)" % heights[1]
	return ""


# Jump pressed just before landing happens on landing.
func test_s05_jump_buffer() -> Variant:
	var room := await _open_room()
	var runner := room.get_node("Runner") as CharacterBody2D
	runner.position = Vector2(300, 132)
	runner.velocity = Vector2.ZERO
	var pressed := false
	var jumped := false
	for i in 40:
		await get_tree().physics_frame
		# 12 px up, the fall takes about 11 frames: press near the end of it.
		if not pressed and runner.position.y > 141.0 and not runner.is_on_floor():
			var press := InputEventAction.new()
			press.action = &"jump"
			press.pressed = true
			Input.parse_input_event(press)
			pressed = true
		elif pressed and runner.velocity.y < -100.0:
			jumped = true
	var release := InputEventAction.new()
	release.action = &"jump"
	Input.parse_input_event(release)
	await get_tree().process_frame
	room.free()
	if not pressed:
		return "the test never got to press jump just above the floor"
	if not jumped:
		return "jump pressed just before landing was forgotten: the runner didn't jump on landing"
	return ""


func test_s05_jumps_up_through_a_ledge_and_stands_on_it() -> Variant:
	var room := await _open_room()
	var runner := room.get_node("Runner") as CharacterBody2D
	# Under the first ledge, whose board's top is at y = 96.
	runner.position = Vector2(144, 144)
	await _wait_physics(6)
	Input.action_press(&"jump")
	await _wait_physics(90)
	Input.action_release(&"jump")
	var at := runner.position.y
	var on_floor := runner.is_on_floor()
	room.free()
	if absf(at - 96.0) > 1.0 or not on_floor:
		return "after jumping under the ledge the runner is at y %.1f; expected standing on it at 96" % at
	return ""


func test_s05_walls_stop_the_runner() -> Variant:
	var room := await _open_room()
	var runner := room.get_node("Runner") as CharacterBody2D
	await _hold([&"move_left", &"run"], 60)
	var at := runner.position.x
	room.free()
	if at < 19.0:
		return "the runner ran into the left wall: x is %.1f, and the wall's face is at 16" % at
	return ""


# Step 6: title, pause and a camera --------------------------------

const TEST_SAVES := "user://test_saves"


func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	return ""


func test_s06_title_opens_the_room() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != ROOM_SCENE:
		return "Title's Game Scene is '%s', expected %s" % [game_scene, ROOM_SCENE]
	return ""


func test_s06_new_game_opens_the_room() -> Variant:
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
	return "" if opened == ROOM_SCENE else "New Game > Slot 1 opened %s, expected %s" % [opened, ROOM_SCENE]


func test_s06_room_has_music_and_pause_menu() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	var music := room.get_node_or_null("Music") as AudioStreamPlayer
	var pause := room.get_node_or_null("PauseMenu") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay:
		err = "Room needs a Music player that autoplays music_workshop_run.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "Room needs the shell's pause menu, named PauseMenu"
	room.free()
	return err


# Pausing stops the runner; Resume lets them go on.
func test_s06_pause_stops_the_runner() -> Variant:
	var room := await _open_room()
	var runner := room.get_node("Runner") as CharacterBody2D
	Input.action_press(&"move_right")
	await _wait_physics(10)
	var pause := room.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	var start := runner.position
	await _wait_physics(20)
	var moved := runner.position.distance_to(start)
	var paused := get_tree().paused and pause.visible
	pause.call(&"close")
	var unpaused := not get_tree().paused
	await _wait_physics(20)
	var walks := runner.position.x > start.x + 10.0
	Input.action_release(&"move_right")
	room.free()
	get_tree().paused = false
	if not paused:
		return "PauseMenu.open() must pause the game and show the menu"
	if moved > 0.001:
		return "the runner moved %.3f px while the game was paused" % moved
	if not unpaused or not walks:
		return "after Resume the runner must walk on"
	return ""


func test_s06_pause_and_resume_by_action() -> Variant:
	var room := await _open_room()
	var pause := room.get_node("PauseMenu") as CanvasLayer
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
	room.free()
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
	var want := {"coins": [], "checkpoint": 0, "time": 0.0, "best_time": 0.0}
	if defaults != want:
		return "Saves.defaults is %s, expected %s" % [defaults, want]
	return ""


func test_s07_coins_and_checkpoint_save_and_load() -> Variant:
	var game := _game()
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	saves.call(&"new_run", 2)
	game.call(&"collect", 4)
	game.call(&"collect", 9)
	game.call(&"collect", 4)
	game.call(&"reach", 2)
	game.call(&"reach", 1)
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var fresh: Array = game.call(&"coins")
	var loaded: bool = saves.call(&"load_run", 2)
	var coins: Array = game.call(&"coins")
	var checkpoint: int = game.call(&"checkpoint")
	var has_nine: bool = game.call(&"has_coin", 9)
	_restore_saves(saved)
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if not fresh.is_empty():
		return "a new run starts with coins %s, expected none" % [fresh]
	if not loaded or coins != [4, 9] or checkpoint != 2 or not has_nine:
		return "after load: loaded %s, coins %s, checkpoint %d; expected true, [4, 9], 2" % [loaded, coins, checkpoint]
	return ""


# A save from before a key existed still loads, and the key takes its
# default. A later version's save counts as broken.
func test_s07_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"coins": [2, 7]}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"coins": [1]}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var coins: Array = _game().call(&"coins")
	var checkpoint: int = _game().call(&"checkpoint")
	var newer_loads: bool = saves.call(&"load_run", 3)
	_restore_saves(saved)
	if not old_loads or coins != [2, 7] or checkpoint != 0:
		return "a save without a checkpoint gave loaded %s, coins %s, checkpoint %d; expected true, [2, 7], 0" % [
				old_loads, coins, checkpoint]
	if newer_loads:
		return "a save from version 2 loaded, but this game writes version 1"
	return ""


func test_s07_broken_main_falls_back_to_bak() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	saves.call(&"new_run", 1)
	_game().call(&"collect", 1)
	saves.call(&"save_run")
	_game().call(&"collect", 2)
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path(TEST_SAVES + "/slot_1.json")
	var bak_exists := FileAccess.file_exists(path + ".bak")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var coins: Array = _game().call(&"coins")
	_restore_saves(saved)
	if not bak_exists:
		return "the second save didn't keep the first as slot_1.json.bak"
	if not loaded or coins != [1]:
		return "with slot_1.json broken, load gave %s with coins %s; expected the .bak ([1])" % [loaded, coins]
	return ""


func test_s07_pause_save_and_continue() -> Variant:
	var saved := _use_test_saves()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 3)
	var room := await _open_room()
	var pause := room.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	(pause.get_node("Dim/Panel/Menu/Save") as Button).pressed.emit()
	var heading := (pause.get_node("Dim/Panel/Menu/Heading") as Label).text
	room.free()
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
	if file.get("version") != 1.0 or (file.get("state", {}) as Dictionary).get("checkpoint") != 0.0:
		return "slot_3.json holds %s, expected version 1 and checkpoint 0" % file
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
