# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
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


func test_s01_dungeon_scene_is_node2d() -> Variant:
	var scene := load(DUNGEON_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % DUNGEON_SCENE
	var dungeon := scene.instantiate()
	var script := dungeon.get_script() as Script
	var err := ""
	if not (dungeon is Node2D) or dungeon.name != &"Dungeon":
		err = "the scene's root is %s '%s', expected a Node2D named Dungeon" % [dungeon.get_class(), dungeon.name]
	elif script == null or not script.can_instantiate():
		err = "Dungeon has no working script (res://scripts/dungeon.gd)"
	dungeon.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_the_dungeon() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != DUNGEON_SCENE:
		return "main scene is '%s', expected %s" % [main, DUNGEON_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/tiles_ground_dungeon.png",
	"res://assets/art/tiles_walls_dungeon.png",
	"res://assets/art/tiles_ground_cave.png",
	"res://assets/art/tiles_walls_cave.png",
	"res://assets/art/dungeon_props.png",
	"res://assets/art/dungeon_shadows.png",
	"res://assets/art/dungeon_coin.tres",
	"res://assets/art/dungeon_slime.tres",
	"res://assets/art/dungeon_effects.tres",
	"res://assets/art/door_n.tres",
	"res://assets/art/lever.tres",
	"res://assets/art/chest.tres",
	"res://assets/art/big_chest.tres",
	"res://assets/art/torch.tres",
	"res://assets/audio/music_dungeon.wav",
	"res://assets/audio/sfx_coin.wav",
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
## The adventurer's four layers, one SpriteFrames each.
const DOLL_LAYERS: PackedStringArray = ["0bas_body", "1out_tunc", "4har_hair", "6tla_swrd"]
const FACINGS: PackedStringArray = ["down", "up", "right", "left"]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# Each layer's SpriteFrames holds both pages: idle, walk, attack and hurt in
# every facing, the same animations with the same frame counts.
func test_s02_adventurer_sprite_frames() -> Variant:
	var counts := {}
	for layer in DOLL_LAYERS:
		var path := "res://assets/art/char_adventurer_%s_v01.tres" % layer
		var frames := load(path) as SpriteFrames
		if frames == null:
			return "%s is not a SpriteFrames" % path
		for action: String in ["idle", "walk", "attack", "hurt"]:
			for facing in FACINGS:
				var animation := StringName("%s_%s" % [action, facing])
				if not frames.has_animation(animation):
					return "%s has no %s animation" % [path, animation]
				var count := frames.get_frame_count(animation)
				if counts.has(animation) and counts[animation] != count:
					return "%s's %s has %d frames, the other layers %d" % [path, animation, count, counts[animation]]
				counts[animation] = count
	return ""


func test_s02_music_loops_forward() -> Variant:
	var music := load("res://assets/audio/music_dungeon.wav") as AudioStreamWAV
	if music == null:
		return "music_dungeon.wav is missing"
	if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return "music_dungeon.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % music.loop_mode
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_coin", "sfx_swing"]:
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
			or music.stream.resource_path != "res://assets/audio/music_dungeon.wav":
		err = "Title > Music's Stream must be assets/audio/music_dungeon.wav"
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
	&"move_up": [[KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP]],
	&"move_down": [[KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN]],
	&"attack": [[KEY_J, KEY_SPACE], [JOY_BUTTON_X]],
	&"interact": [[KEY_E], [JOY_BUTTON_A]],
	&"pause": [[KEY_ESCAPE], [JOY_BUTTON_START]],
}
## The left stick's axis and direction for each action it drives, and the
## action's deadzone.
const STICK: Dictionary[StringName, Array] = {
	&"move_left": [JOY_AXIS_LEFT_X, -1.0, 0.25],
	&"move_right": [JOY_AXIS_LEFT_X, 1.0, 0.25],
	&"move_up": [JOY_AXIS_LEFT_Y, -1.0, 0.25],
	&"move_down": [JOY_AXIS_LEFT_Y, 1.0, 0.25],
}
## The names Options > Controls shows, in order.
const CONTROL_NAMES: Array[String] = [
	"Move left", "Move right", "Move up", "Move down", "Attack", "Interact", "Pause",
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


# Step 4: the entrance hall ------------------------------------------------

const HALL_SCENE := "res://scenes/rooms/hall.tscn"
const CELL := 16
## A room in cells: 20 across and 14 down.
const ROOM_CELLS := Vector2i(20, 14)
## The hall's north doorway: the arch's columns.
const HALL_ARCH := [9, 10]


func test_s04_hall_is_y_sorted_with_two_layers() -> Variant:
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	var floor_layer := hall.get_node_or_null("Floor") as TileMapLayer
	var walls := hall.get_node_or_null("Walls") as TileMapLayer
	var err := ""
	if not (hall is Node2D) or not (hall as Node2D).y_sort_enabled:
		err = "the hall's root must be a Node2D with Y Sort Enabled on"
	elif floor_layer == null or walls == null:
		err = "the hall needs Floor and Walls, both TileMapLayers"
	elif floor_layer.get_index() > walls.get_index():
		err = "Floor must be above Walls in the Scene dock, so the walls are drawn over it"
	elif floor_layer.tile_set == null or floor_layer.tile_set != walls.tile_set:
		err = "Floor and Walls must use the same TileSet (scenes/dungeon_tiles.tres)"
	elif floor_layer.tile_set.resource_path != "res://scenes/dungeon_tiles.tres":
		err = "the TileSet must be saved as scenes/dungeon_tiles.tres, not kept inside the scene"
	elif floor_layer.tile_set.tile_size != Vector2i(CELL, CELL):
		err = "the TileSet's tile size is %s, expected 16 x 16" % floor_layer.tile_set.tile_size
	elif floor_layer.tile_set.get_physics_layers_count() < 1:
		err = "the TileSet needs a physics layer"
	else:
		err = _check_sources(floor_layer.tile_set, "dungeon")
	hall.free()
	return err


# The TileSet's two sheets: the ground as source 0, the walls as source 1.
func _check_sources(tiles: TileSet, variant: String) -> String:
	var want := ["tiles_ground_" + variant, "tiles_walls_" + variant]
	if tiles.get_source_count() != 2:
		return "the TileSet has %d tile sources, expected %s" % [tiles.get_source_count(), want]
	for id in 2:
		var source := tiles.get_source(id) as TileSetAtlasSource
		if source == null or source.texture == null \
				or source.texture.resource_path.get_file().get_basename() != want[id]:
			return "tile source %d must be %s.png (drag the ground sheet in first)" % [id, want[id]]
	return ""


func test_s04_hall_walls_and_floor() -> Variant:
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	var floor_layer := hall.get_node("Floor") as TileMapLayer
	var walls := hall.get_node("Walls") as TileMapLayer
	var err := ""
	for y in ROOM_CELLS.y:
		for x in ROOM_CELLS.x:
			var cell := Vector2i(x, y)
			var border := x == 0 or x == ROOM_CELLS.x - 1 or y <= 2 or y == ROOM_CELLS.y - 1
			if border and walls.get_cell_source_id(cell) != 1:
				err = "Walls has no wall tile at (%d, %d): the walls go all round, rows 0 to 2 at the top" % [x, y]
			elif not border and floor_layer.get_cell_source_id(cell) != 0:
				err = "Floor has no floor tile at (%d, %d): it fills columns 1 to 18, rows 3 to 12" % [x, y]
			elif not border and walls.get_cell_source_id(cell) != -1:
				err = "Walls has a tile at (%d, %d), on the floor" % [x, y]
			if err != "":
				break
		if err != "":
			break
	if err == "":
		for x: int in HALL_ARCH:
			for y in [1, 2]:
				var data := walls.get_cell_tile_data(Vector2i(x, y))
				if data == null or data.get_collision_polygons_count(0) > 0:
					err = "(%d, %d) must be an arch tile, with no collision: the north doorway" % [x, y]
	hall.free()
	return err


func test_s04_walls_are_solid_and_the_floor_is_not() -> Variant:
	var hall := await _open_room(HALL_SCENE)
	var space := hall.get_world_2d().direct_space_state
	var checks: Dictionary[Vector2, bool] = {
		Vector2(8, 100): true,      # the west wall
		Vector2(312, 100): true,    # the east wall
		Vector2(100, 8): true,      # the top of the north wall
		Vector2(100, 40): true,     # the north wall's face
		Vector2(160, 40): false,    # the arch
		Vector2(160, 216): true,    # the south wall
		Vector2(160, 120): false,   # the floor
		Vector2(24, 56): false,     # the floor's corner, in the wall's shade
	}
	var err := ""
	for at in checks:
		var query := PhysicsPointQueryParameters2D.new()
		query.position = at
		# Only the tiles count: from step 10 a door stands in the arch.
		var solid := false
		for hit in space.intersect_point(query):
			if hit["collider"] is TileMapLayer:
				solid = true
		if solid != checks[at]:
			err = "(%d, %d) in the hall should be %s" % [at.x, at.y, "solid" if checks[at] else "open"]
			break
	hall.queue_free()
	return err


# A room scene in the tree, after the physics has seen it.
func _open_room(path: String) -> Node2D:
	var room := (load(path) as PackedScene).instantiate() as Node2D
	add_child(room)
	await get_tree().physics_frame
	await get_tree().physics_frame
	return room


# Step 5: the adventurer ---------------------------------------------------

const ADVENTURER_SCENE := "res://scenes/adventurer.tscn"
## The doll's layers, bottom to top, and the SpriteFrames each one plays.
const LAYERS: Dictionary[String, String] = {
	"Body": "char_adventurer_0bas_body_v01.tres",
	"Tunic": "char_adventurer_1out_tunc_v01.tres",
	"Hair": "char_adventurer_4har_hair_v01.tres",
	"Sword": "char_adventurer_6tla_swrd_v01.tres",
}


func test_s05_adventurer_scene() -> Variant:
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate()
	var err := ""
	var body := adventurer as CharacterBody2D
	if body == null or adventurer.name != &"Adventurer":
		err = "the scene's root must be a CharacterBody2D named Adventurer"
	elif body.motion_mode != CharacterBody2D.MOTION_MODE_FLOATING:
		err = "the Adventurer's Motion Mode must be Floating: there is no floor seen from above"
	elif body.collision_layer != 2 or body.collision_mask != 1:
		err = "the Adventurer must be on layer 2 (adventurer) only and collide with layer 1 (walls) only"
	elif adventurer.get_node_or_null("Shadow") is not Sprite2D or adventurer.get_child(0).name != &"Shadow":
		err = "Shadow, a Sprite2D, must be the Adventurer's first child, so it is drawn under the doll"
	else:
		err = _check_doll(adventurer)
	if err == "":
		var shape := adventurer.get_node_or_null("Shape") as CollisionShape2D
		var rect := shape.shape as RectangleShape2D if shape != null else null
		if rect == null or rect.size != Vector2(10, 6) or shape.position != Vector2(0, -3):
			err = "Shape must be a 10 x 6 rectangle at (0, -3): a box round the feet"
	adventurer.free()
	return err


func _check_doll(adventurer: Node) -> String:
	var doll := adventurer.get_node_or_null("Doll")
	if doll == null:
		return "the Adventurer needs a Node2D named Doll holding the picture layers"
	var names: Array[String] = []
	for child in doll.get_children():
		names.append(String(child.name))
	if names != LAYERS.keys():
		return "Doll's children are %s, expected %s in that order" % [names, LAYERS.keys()]
	for layer_name: String in LAYERS:
		var layer := doll.get_node(layer_name) as AnimatedSprite2D
		if layer == null:
			return "%s must be an AnimatedSprite2D" % layer_name
		if layer.sprite_frames == null or layer.sprite_frames.resource_path.get_file() != LAYERS[layer_name]:
			return "%s's Sprite Frames must be assets/art/%s" % [layer_name, LAYERS[layer_name]]
		if layer.offset != Vector2(0, -11):
			return "%s's Offset is %s, expected (0, -11): the feet on the origin" % [layer_name, layer.offset]
	return ""


func test_s05_physics_layer_names() -> Variant:
	for pair: Array in [[1, "walls"], [2, "adventurer"]]:
		var setting := "layer_names/2d_physics/layer_%d" % pair[0]
		if ProjectSettings.get_setting(setting, "") != pair[1]:
			return "2D physics layer %d must be named %s (Project Settings > Layer Names > 2D Physics)" % pair
	return ""


func test_s05_adventurer_walks_and_faces() -> Variant:
	var hall := await _open_room(HALL_SCENE)
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate() as CharacterBody2D
	adventurer.position = Vector2(160, 120)
	hall.add_child(adventurer)
	await get_tree().physics_frame
	Input.action_press(&"move_right")
	for i in 30:
		await get_tree().physics_frame
	var moved := adventurer.position.x - 160.0
	var walking := _layer_animations(adventurer)
	Input.action_release(&"move_right")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var standing := _layer_animations(adventurer)
	Input.action_press(&"move_up")
	for i in 10:
		await get_tree().physics_frame
	Input.action_release(&"move_up")
	var facing: Variant = adventurer.get(&"facing")
	hall.queue_free()
	if moved < 30.0 or moved > 40.0:
		return "half a second walking right moved the adventurer %.1f px; at 70 px a second it should be about 35" % moved
	if walking != ["walk_right", "walk_right", "walk_right", "walk_right"]:
		return "walking right, the layers play %s; all four should play walk_right" % [walking]
	if standing != ["idle_right", "idle_right", "idle_right", "idle_right"]:
		return "standing after walking right, the layers play %s; all four should play idle_right" % [standing]
	if facing != "up":
		return "after walking up the adventurer faces %s" % facing
	return ""


func test_s05_walls_stop_the_adventurer() -> Variant:
	var hall := await _open_room(HALL_SCENE)
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate() as CharacterBody2D
	adventurer.position = Vector2(40, 120)
	hall.add_child(adventurer)
	await get_tree().physics_frame
	Input.action_press(&"move_left")
	for i in 60:
		await get_tree().physics_frame
	Input.action_release(&"move_left")
	var x := adventurer.position.x
	Input.action_press(&"move_up")
	for i in 120:
		await get_tree().physics_frame
	Input.action_release(&"move_up")
	var y := adventurer.position.y
	hall.queue_free()
	if absf(x - 21.0) > 1.0:
		return "walking left into the west wall stopped at x = %.1f; the wall's edge is at 16, so the feet stop at 21" % x
	if absf(y - 54.0) > 1.0:
		return "walking up into the north wall stopped at y = %.1f; the wall's face ends at 48, so the feet, 6 px deep, stop at 54" % y
	return ""


func _layer_animations(adventurer: Node) -> Array[String]:
	var out: Array[String] = []
	for layer_name: String in LAYERS:
		out.append(String((adventurer.get_node("Doll/" + layer_name) as AnimatedSprite2D).animation))
	return out


# Step 6 has the Dungeon load its room by code, so the hall is placed in it by
# hand only at step 5.
func test_s05_s05_the_dungeon_holds_the_hall_and_the_adventurer() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node2D
	var err := ""
	if not dungeon.y_sort_enabled:
		err = "the Dungeon needs Y Sort Enabled, so the adventurer is sorted with the room's things"
	elif dungeon.get_node_or_null("Hall") == null or dungeon.get_node_or_null("Adventurer") == null:
		err = "the Dungeon needs the hall and the adventurer: drag both scenes onto it"
	dungeon.free()
	return err


# Step 6: title, pause and the dungeon --------------------------------------

const TEST_SAVES := "user://test_saves"


func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	return ""


func test_s06_title_opens_the_dungeon() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != DUNGEON_SCENE:
		return "Title's Game Scene is '%s', expected %s" % [game_scene, DUNGEON_SCENE]
	return ""


func test_s06_s27_new_game_opens_the_dungeon() -> Variant:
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
	return "" if opened == DUNGEON_SCENE else "New Game > Slot 1 opened %s, expected %s" % [opened, DUNGEON_SCENE]


func test_s06_dungeon_holds_the_game() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var music := dungeon.get_node_or_null("Music") as AudioStreamPlayer
	var pause := dungeon.get_node_or_null("PauseMenu") as CanvasLayer
	var hud := dungeon.get_node_or_null("HUD")
	var end := dungeon.get_node_or_null("EndScreen") as CanvasLayer
	var err := ""
	if dungeon.get_node_or_null("Hall") != null:
		err = "delete the Hall you placed in the Dungeon: the script loads the room now"
	elif dungeon.get_node_or_null("Adventurer") == null:
		err = "the Dungeon needs the Adventurer"
	elif music == null or music.stream == null or music.bus != &"Music" or not music.autoplay \
			or music.stream.resource_path != "res://assets/audio/music_dungeon.wav":
		err = "the Dungeon needs a Music player that autoplays music_dungeon.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "the Dungeon needs the shell's pause menu, named PauseMenu"
	elif hud == null or hud.scene_file_path != "res://scenes/hud.tscn":
		err = "the Dungeon needs the HUD, an instance of scenes/hud.tscn"
	elif end == null or end.scene_file_path != "res://shell/end_screen.tscn":
		err = "the Dungeon needs the shell's end screen, named EndScreen"
	elif end.visible:
		err = "hide the EndScreen (click its eye in the Scene dock)"
	dungeon.free()
	return err


func test_s06_hall_is_a_room_with_a_start() -> Variant:
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	var err := ""
	if not hall.has_method(&"entry_position"):
		err = "the hall's root needs the script scripts/room.gd"
	elif hall.get_node_or_null("Entries/Start") is not Marker2D:
		err = "the hall needs Entries > Start, a Marker2D"
	elif hall.call(&"entry_position", &"Start") != Vector2(160, 184):
		err = "the hall's Start is at %s, expected (160, 184)" % hall.call(&"entry_position", &"Start")
	hall.free()
	return err


func test_s06_dungeon_shows_the_hall_from_the_start() -> Variant:
	var dungeon := await _open_dungeon()
	var room: Node = dungeon.get(&"room")
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var err := ""
	if room == null or room.scene_file_path != HALL_SCENE:
		err = "the Dungeon's room is %s, expected the hall" % (room.scene_file_path if room != null else "nothing")
	elif room.get_parent() != dungeon or room.get_index() != 0:
		err = "the room must be the Dungeon's first child, so it is drawn first"
	elif adventurer.position != Vector2(160, 184):
		err = "the adventurer starts at %s, expected the hall's Start, (160, 184)" % adventurer.position
	_close(dungeon)
	return err


func test_s06_camera_with_the_room_s_limits() -> Variant:
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate()
	var camera := adventurer.get_node_or_null("Camera") as Camera2D
	var err := ""
	if camera == null:
		err = "the Adventurer needs a Camera2D child named Camera"
	elif [camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom] != [0, 0, 320, 224]:
		err = "Camera's limits are %s, expected left 0, top 0, right 320, bottom 224" % [
				[camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom]]
	adventurer.free()
	return err


# At the start, by the south wall, the camera shows the bottom of the room;
# by the north wall, the top.
func test_s06_camera_follows_up_and_down() -> Variant:
	var dungeon := await _open_dungeon()
	var camera := dungeon.get_node("Adventurer/Camera") as Camera2D
	await _wait_physics(2)
	var low := camera.get_screen_center_position()
	await _hold([&"move_up"], 150)
	await _wait_physics(2)
	var high := camera.get_screen_center_position()
	_close(dungeon)
	if absf(low.y - 134.0) > 1.0 or absf(low.x - 160.0) > 1.0:
		return "at the start the view's centre is %s, expected (160, 134): the bottom of the room" % low
	if absf(high.y - 90.0) > 1.0:
		return "by the north wall the view's centre is %s, expected (160, 90): the top of the room" % high
	return ""


func test_s06_hud_hearts_and_coins() -> Variant:
	var hud := (load("res://scenes/hud.tscn") as PackedScene).instantiate()
	var hearts := hud.get_node_or_null("Bar/Hearts") as HBoxContainer
	var count := hud.get_node_or_null("Bar/Coins/Count") as Label
	var bar := hud.get_node_or_null("Bar") as Control
	var err := ""
	if not (hud is CanvasLayer):
		err = "the HUD's root must be a CanvasLayer, so it stays put while the camera moves"
	elif bar == null or bar.theme == null or bar.theme.resource_path != "res://assets/ui/ui_kit.tres":
		err = "HUD > Bar needs the course Theme, assets/ui/ui_kit.tres"
	elif hearts == null or hearts.get_child_count() != 3:
		err = "HUD > Bar > Hearts must hold three hearts"
	elif count == null or count.text != "0":
		err = "HUD > Bar > Coins > Count must be a Label reading 0"
	else:
		for heart in hearts.get_children():
			var texture := (heart as TextureRect).texture as AtlasTexture if heart is TextureRect else null
			if texture == null or texture.region != Rect2(0, 0, 16, 16):
				err = "each heart must show the full heart, region (0, 0, 16, 16) of hud_icons.png"
	hud.free()
	return err


# Pausing stops the adventurer; Resume lets them go on.
func test_s06_pause_stops_the_adventurer() -> Variant:
	var dungeon := await _open_dungeon()
	var adventurer := dungeon.get_node("Adventurer") as CharacterBody2D
	Input.action_press(&"move_up")
	await _wait_physics(10)
	var pause := dungeon.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	var start := adventurer.position
	await _wait_physics(20)
	var moved := adventurer.position.distance_to(start)
	var paused := get_tree().paused and pause.visible
	pause.call(&"close")
	var unpaused := not get_tree().paused
	await _wait_physics(20)
	var walks := adventurer.position.y < start.y - 10.0
	Input.action_release(&"move_up")
	_close(dungeon)
	get_tree().paused = false
	if not paused:
		return "PauseMenu.open() must pause the game and show the menu"
	if moved > 0.001:
		return "the adventurer moved %.3f px while the game was paused" % moved
	if not unpaused or not walks:
		return "after Resume the adventurer must walk on"
	return ""


func test_s06_pause_and_resume_by_action() -> Variant:
	var dungeon := await _open_dungeon()
	var pause := dungeon.get_node("PauseMenu") as CanvasLayer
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
	_close(dungeon)
	get_tree().paused = false
	return err


# The dungeon in the tree, two physics frames later, when its bodies exist.
func _open_dungeon() -> Node2D:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node2D
	add_child(dungeon)
	await _wait_physics(2)
	return dungeon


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


# Step 7: save data for this game -------------------------------------------

func test_s07_game_autoload_sets_the_save_format() -> Variant:
	var setting := _autoload_path("Game")
	if setting != "res://scripts/game.gd":
		return "autoload Game is '%s', expected res://scripts/game.gd" % setting
	var order: Array[String] = []
	for property in ProjectSettings.get_property_list():
		var key: String = property["name"]
		if key.begins_with("autoload/"):
			order.append(key.trim_prefix("autoload/"))
	if order.find("Game") < order.find("Saves"):
		return "Game must come after Saves in the Autoload list, so Saves is there when Game starts"
	var saves := get_tree().root.get_node("Saves")
	if saves.get(&"version") != 1:
		return "Saves.version is %s, expected 1 (Game sets it)" % saves.get(&"version")
	var expected := {"health": 6, "coins": 0, "room": "hall", "entry": "Start"}
	var defaults: Dictionary = saves.get(&"defaults")
	# Step 20 adds the channels; every key from here on stays as it is.
	for key: String in expected:
		if defaults.get(key) != expected[key]:
			return "a new run must hold %s, not %s" % [expected, defaults]
	return ""


func test_s07_health_coins_and_room_save_and_load() -> Variant:
	var game := _game()
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	saves.call(&"new_run", 2)
	game.call(&"set_health", 3)
	game.call(&"add_coins", 5)
	game.call(&"add_coins", 2)
	game.call(&"enter", "hall", &"North")
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var fresh := [game.call(&"health"), game.call(&"coins"), game.call(&"room"), game.call(&"entry")]
	var loaded: bool = saves.call(&"load_run", 2)
	var back := [game.call(&"health"), game.call(&"coins"), game.call(&"room"), game.call(&"entry")]
	game.call(&"set_health", 9)
	var high: int = game.call(&"health")
	game.call(&"set_health", -2)
	var low: int = game.call(&"health")
	_restore_saves(saved)
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if fresh != [6, 0, "hall", &"Start"]:
		return "a new run holds health, coins, room, entry %s; expected [6, 0, hall, Start]" % [fresh]
	if not loaded or back != [3, 7, "hall", &"North"]:
		return "after load: loaded %s, health, coins, room, entry %s; expected true, [3, 7, hall, North]" % [
				loaded, back]
	if back[0] is not int or back[1] is not int or back[3] is not StringName:
		return "health() and coins() must return ints and entry() a StringName, even from a loaded save"
	if high != 6 or low != 0:
		return "set_health(9) gave %d and set_health(-2) gave %d; health stays between 0 and 6" % [high, low]
	return ""


func test_s07_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"coins": 4}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"coins": 9}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var got := [_game().call(&"health"), _game().call(&"coins"), _game().call(&"room"), _game().call(&"entry")]
	var newer_loads: bool = saves.call(&"load_run", 3)
	_restore_saves(saved)
	if not old_loads or got != [6, 4, "hall", &"Start"]:
		return "a save with only coins gave loaded %s and %s; expected true and [6, 4, hall, Start]" % [
				old_loads, got]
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
		return "with slot_1.json broken, load gave %s with health %d; expected the .bak (4)" % [loaded, health]
	return ""


func test_s07_hall_has_a_north_entry() -> Variant:
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	var north: Variant = hall.call(&"entry_position", &"North") \
			if hall.get_node_or_null("Entries/North") is Marker2D else null
	hall.free()
	if north != Vector2(160, 64):
		return "the hall needs Entries > North, a Marker2D at (160, 64), found %s" % north
	return ""


# Continue: the Dungeon opens on the saved room, at the saved entry, and the
# save keeps saying so.
func test_s07_continue_puts_the_adventurer_back() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	_write_json(TEST_SAVES + "/slot_2.json", {"version": 1, "state": {
			"room": "hall", "entry": "North", "health": 3, "coins": 2}})
	var loaded: bool = saves.call(&"load_run", 2)
	var dungeon := await _open_dungeon()
	var at := (dungeon.get_node("Adventurer") as Node2D).position
	var state: Dictionary = (saves.get(&"state") as Dictionary).duplicate()
	_close(dungeon)
	_restore_saves(saved)
	if not loaded:
		return "slot 2 didn't load"
	if at != Vector2(160, 64):
		return "after Continue the adventurer is at %s, expected the hall's North, (160, 64)" % at
	if state.get("room") != "hall" or state.get("entry") != "North":
		return "after the room loads the save says room %s, entry %s; expected hall, North" % [
				state.get("room"), state.get("entry")]
	return ""


func test_s07_pause_save_and_continue() -> Variant:
	var saved := _use_test_saves()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 3)
	var dungeon := await _open_dungeon()
	var pause := dungeon.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	(pause.get_node("Dim/Panel/Menu/Save") as Button).pressed.emit()
	var heading := (pause.get_node("Dim/Panel/Menu/Heading") as Label).text
	_close(dungeon)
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
	if file.get("version") != 1.0 or state.get("room") != "hall" or state.get("entry") != "Start" \
			or state.get("health") != 6.0 or state.get("coins") != 0.0:
		return "slot_3.json holds %s, expected version 1, the hall's Start, health 6 and 0 coins" % file
	if not can_continue:
		return "Continue is still disabled on the title after a save"
	return ""


func _game() -> Node:
	return get_tree().root.get_node("Game")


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
