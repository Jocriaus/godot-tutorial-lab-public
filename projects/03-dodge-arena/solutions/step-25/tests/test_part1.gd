# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const ARENA_SCENE := "res://scenes/arena.tscn"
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


func test_s01_arena_scene_is_node2d() -> Variant:
	var scene := load(ARENA_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % ARENA_SCENE
	var arena := scene.instantiate()
	var script := arena.get_script() as Script
	var err := ""
	if not (arena is Node2D) or arena.name != &"Arena":
		err = "the scene's root is %s '%s', expected a Node2D named Arena" % [arena.get_class(), arena.name]
	elif script == null or not script.can_instantiate():
		err = "Arena has no working script (res://scripts/arena.gd)"
	arena.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_arena() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != ARENA_SCENE:
		return "main scene is '%s', expected %s" % [main, ARENA_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/arena_ground_day.png",
	"res://assets/art/arena_walls_day.png",
	"res://assets/art/arena_props_day.png",
	"res://assets/art/arena_shadows.png",
	"res://assets/art/arena_turret_red.tres",
	"res://assets/art/arena_effects.tres",
	"res://assets/art/arena_shots.tres",
	"res://assets/art/char_fighter_0bas_body_v01.tres",
	"res://assets/art/char_fighter_6tla_wbat_v01.tres",
	"res://assets/audio/music_arena.wav",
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
## The fighter's animations: the four facings of each, then the two that
## only face down.
const FIGHTER_ANIMATIONS: PackedStringArray = [
	"idle_down", "idle_up", "idle_right", "idle_left",
	"walk_down", "walk_up", "walk_right", "walk_left",
	"swing_down", "swing_up", "swing_right", "swing_left",
	"dodge_down", "dodge_up", "dodge_right", "dodge_left",
	"knocked_out", "cheer",
]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# One SpriteFrames per layer holds every animation from the doll's three pages.
func test_s02_fighter_frames_hold_every_animation() -> Variant:
	for layer: String in ["0bas_body", "1out_gear", "4har_tail", "5hat_band", "6tla_wbat"]:
		var frames := load("res://assets/art/char_fighter_%s_v01.tres" % layer) as SpriteFrames
		if frames == null:
			return "char_fighter_%s_v01.tres is not a SpriteFrames" % layer
		for animation in FIGHTER_ANIMATIONS:
			if not frames.has_animation(animation):
				return "char_fighter_%s_v01.tres has no %s animation" % [layer, animation]
		if frames.get_frame_count(&"walk_down") != 6:
			return "walk_down has %d frames, expected 6" % frames.get_frame_count(&"walk_down")
	return ""


func test_s02_music_loops_forward() -> Variant:
	var music := load("res://assets/audio/music_arena.wav") as AudioStreamWAV
	if music == null:
		return "music_arena.wav is missing"
	if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return "music_arena.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % music.loop_mode
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_shoot"]:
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
			or music.stream.resource_path != "res://assets/audio/music_arena.wav":
		err = "Title > Music's Stream must be assets/audio/music_arena.wav"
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
	&"dodge": [[KEY_SPACE], [JOY_BUTTON_A]],
	&"swing": [[KEY_J], [JOY_BUTTON_X]],
	&"pause": [[KEY_ESCAPE], [JOY_BUTTON_START]],
}
## The left stick's axis and direction for each action it drives.
const STICK: Dictionary[StringName, Array] = {
	&"move_left": [JOY_AXIS_LEFT_X, -1.0],
	&"move_right": [JOY_AXIS_LEFT_X, 1.0],
	&"move_up": [JOY_AXIS_LEFT_Y, -1.0],
	&"move_down": [JOY_AXIS_LEFT_Y, 1.0],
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


# Step 21 adds nothing here: rumble is a setting, not an action.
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
	var want: Array[String] = ["Move left", "Move right", "Move up", "Move down", "Dodge", "Swing", "Pause"]
	for label in want:
		if label not in names:
			return "Options > Controls doesn't list %s (it lists %s)" % [label, names]
	return ""


func _key_names(codes: Array[int]) -> String:
	var names := PackedStringArray()
	for code in codes:
		names.append(OS.get_keycode_string(code))
	return "[%s]" % ", ".join(names)


# Step 4: the arena -------------------------------------------------------

const PILLAR_SCENE := "res://scenes/pillar.tscn"
## The arena in cells: 20 by 10, walls all round.
const ARENA_CELLS := Rect2i(0, 0, 20, 10)
const CELL := 16


func test_s04_floor_and_walls_share_a_tileset() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var floor_layer := arena.get_node_or_null("Field/Floor") as TileMapLayer
	var walls := arena.get_node_or_null("Field/Walls") as TileMapLayer
	var err := ""
	if floor_layer == null or walls == null:
		err = "Arena needs Field > Floor and Field > Walls, both TileMapLayers"
	elif floor_layer.tile_set == null or floor_layer.tile_set != walls.tile_set:
		err = "Floor and Walls must use the same TileSet (scenes/arena_tiles.tres)"
	elif floor_layer.tile_set.tile_size != Vector2i(CELL, CELL):
		err = "the TileSet's tile size is %s, expected 16 x 16" % floor_layer.tile_set.tile_size
	elif floor_layer.tile_set.get_source_count() != 2:
		err = "the TileSet has %d tile sources, expected the ground and the walls sheets" % floor_layer.tile_set.get_source_count()
	elif floor_layer.tile_set.get_physics_layers_count() != 1:
		err = "the TileSet needs one physics layer"
	elif (arena.get_node("Field") as Node2D).position != Vector2(0, 20):
		err = "Field's position is %s, expected (0, 20): the HUD goes above it" % (arena.get_node("Field") as Node2D).position
	arena.free()
	return err


func test_s04_walls_ring_the_arena() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var walls := arena.get_node("Field/Walls") as TileMapLayer
	var floor_layer := arena.get_node("Field/Floor") as TileMapLayer
	var err := ""
	for y in ARENA_CELLS.size.y:
		for x in ARENA_CELLS.size.x:
			var cell := Vector2i(x, y)
			var edge := x == 0 or y == 0 or x == ARENA_CELLS.size.x - 1 or y == ARENA_CELLS.size.y - 1
			# Row 1 is the north wall's face.
			var wall := edge or y == 1
			var data := walls.get_cell_tile_data(cell)
			if wall and data == null:
				err = "Walls has no tile at %s" % cell
			elif wall and data.get_collision_polygons_count(0) == 0:
				err = "the wall tile at %s has no collision polygon: paint Physics Layer 0 on it" % cell
			elif not wall and data != null:
				err = "Walls has a tile at %s, inside the arena" % cell
			elif not wall and floor_layer.get_cell_source_id(cell) == -1:
				err = "Floor has no tile at %s" % cell
			if err != "":
				break
		if err != "":
			break
	if err == "" and floor_layer.get_used_rect() != Rect2i(1, 2, 18, 7):
		err = "Floor covers %s, expected 18 by 7 cells from (1, 2)" % floor_layer.get_used_rect()
	arena.free()
	return err


func test_s04_floor_tiles_are_not_solid() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var floor_layer := arena.get_node("Field/Floor") as TileMapLayer
	var err := ""
	for cell in floor_layer.get_used_cells():
		if floor_layer.get_cell_tile_data(cell).get_collision_polygons_count(0) > 0:
			err = "the floor tile at %s has a collision polygon" % cell
			break
	arena.free()
	return err


func test_s04_pillar_is_a_static_circle() -> Variant:
	var scene := load(PILLAR_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % PILLAR_SCENE
	var pillar := scene.instantiate()
	var shape := pillar.get_node_or_null("Shape") as CollisionShape2D
	var sprite := pillar.get_node_or_null("Sprite") as Sprite2D
	var err := ""
	if not (pillar is StaticBody2D):
		err = "the pillar's root is a %s, expected a StaticBody2D" % pillar.get_class()
	elif shape == null or not (shape.shape is CircleShape2D):
		err = "Pillar > Shape must hold a CircleShape2D"
	elif not is_equal_approx((shape.shape as CircleShape2D).radius, 7.0):
		err = "the pillar's circle has radius %.1f, expected 7" % (shape.shape as CircleShape2D).radius
	elif sprite == null or not sprite.region_enabled or sprite.region_rect != Rect2(144, 96, 48, 48):
		err = "Pillar > Sprite must show region (144, 96, 48, 48) of arena_props_day.png"
	pillar.free()
	return err


func test_s04_two_pillars_in_the_pit() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var actors := arena.get_node_or_null("Field/Actors") as Node2D
	var err := ""
	if actors == null or not actors.y_sort_enabled:
		err = "Arena needs Field > Actors, a Node2D with Y Sort Enabled on"
	else:
		var at: Array[Vector2] = []
		for child in actors.get_children():
			if child.scene_file_path == PILLAR_SCENE:
				at.append((child as Node2D).position)
		if at.size() != 2 or Vector2(120, 104) not in at or Vector2(200, 104) not in at:
			err = "the pillars are at %s, expected (120, 104) and (200, 104)" % [at]
	arena.free()
	return err


# Walls and pillars are solid where they are drawn, and the floor is not.
func test_s04_walls_and_pillars_are_solid() -> Variant:
	var arena := await _open_arena()
	var space := arena.get_world_2d().direct_space_state
	var field := (arena.get_node("Field") as Node2D).position
	var checks: Dictionary[Vector2, bool] = {
		Vector2(8, 80): true,      # the west wall
		Vector2(312, 80): true,    # the east wall
		Vector2(160, 8): true,     # the north wall's cap
		Vector2(160, 24): true,    # the north wall's face
		Vector2(160, 152): true,   # the south wall
		Vector2(120, 100): true,   # a pillar's foot
		Vector2(160, 104): false,  # the pit's middle
		Vector2(40, 100): false,   # the left terrace
		Vector2(160, 40): false,   # the balcony
	}
	var err := ""
	for at in checks:
		var query := PhysicsPointQueryParameters2D.new()
		query.position = field + at
		var solid := not space.intersect_point(query).is_empty()
		if solid != checks[at]:
			err = "the point %s in the field is %s, expected %s" % [
					at, "solid" if solid else "open", "solid" if checks[at] else "open"]
			break
	arena.free()
	return err


# The arena in the tree, two physics frames later, when its bodies exist.
func _open_arena() -> Node2D:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate() as Node2D
	add_child(arena)
	await _wait_physics(2)
	return arena


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Step 5: the fighter -----------------------------------------------------

const FIGHTER_SCENE := "res://scenes/fighter.tscn"
const FIGHTER_LAYERS: Dictionary[String, String] = {
	"Body": "char_fighter_0bas_body_v01.tres",
	"Outfit": "char_fighter_1out_gear_v01.tres",
	"Hair": "char_fighter_4har_tail_v01.tres",
	"Band": "char_fighter_5hat_band_v01.tres",
	"Bat": "char_fighter_6tla_wbat_v01.tres",
}


func test_s05_fighter_scene() -> Variant:
	var scene := load(FIGHTER_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % FIGHTER_SCENE
	var fighter := scene.instantiate()
	var body := fighter as CharacterBody2D
	var shape := fighter.get_node_or_null("Shape") as CollisionShape2D
	var err := ""
	if body == null or body.motion_mode != CharacterBody2D.MOTION_MODE_FLOATING:
		err = "the fighter must be a CharacterBody2D with Motion Mode Floating"
	elif shape == null or not (shape.shape is CapsuleShape2D):
		err = "Fighter > Shape must hold a CapsuleShape2D"
	elif fighter.get_node_or_null("Shadow") as Sprite2D == null:
		err = "Fighter needs a Shadow sprite"
	else:
		var index := -1
		for layer in FIGHTER_LAYERS:
			var sprite := fighter.get_node_or_null(layer) as AnimatedSprite2D
			if sprite == null or sprite.sprite_frames == null \
					or sprite.sprite_frames.resource_path.get_file() != FIGHTER_LAYERS[layer]:
				err = "Fighter > %s must be an AnimatedSprite2D with %s" % [layer, FIGHTER_LAYERS[layer]]
				break
			if sprite.offset != Vector2(0, -12):
				err = "Fighter > %s's Offset is %s, expected (0, -12)" % [layer, sprite.offset]
				break
			if sprite.get_index() < index:
				err = "the fighter's layers must be in the order Body, Outfit, Hair, Band, Bat"
				break
			index = sprite.get_index()
	fighter.free()
	return err


func test_s05_fighter_stands_in_the_pit() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var fighter := arena.get_node_or_null("Field/Actors/Fighter") as Node2D
	var err := ""
	if fighter == null or fighter.scene_file_path != FIGHTER_SCENE:
		err = "Field > Actors needs the fighter scene, named Fighter"
	elif fighter.position != Vector2(160, 120):
		err = "the fighter starts at %s, expected (160, 120)" % fighter.position
	arena.free()
	return err


func test_s05_moves_at_80_px_a_second() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	var start := fighter.position
	await _hold([&"move_right"], 30)
	var moved := fighter.position - start
	arena.free()
	# 30 frames at 60 Hz is half a second: 40 px.
	if absf(moved.x - 40.0) > 3.0 or absf(moved.y) > 0.5:
		return "holding move_right for half a second moved the fighter %s, expected about (40, 0)" % moved
	return ""


func test_s05_diagonal_is_no_faster() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	# On the left terrace, where nothing stands in the way.
	fighter.position = Vector2(24, 44)
	var start := fighter.position
	await _hold([&"move_right", &"move_down"], 30)
	var moved := (fighter.position - start).length()
	arena.free()
	if absf(moved - 40.0) > 3.0:
		return "moving diagonally for half a second covered %.1f px, expected about 40" % moved
	return ""


func test_s05_faces_and_animates() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	var body := fighter.get_node("Body") as AnimatedSprite2D
	var bat := fighter.get_node("Bat") as AnimatedSprite2D
	var err := ""
	var want: Dictionary[StringName, String] = {
		&"move_left": "left", &"move_up": "up", &"move_right": "right", &"move_down": "down",
	}
	for action in want:
		Input.action_press(action)
		await _wait_physics(4)
		var walking := String(body.animation)
		var bat_walking := String(bat.animation)
		Input.action_release(action)
		await _wait_physics(4)
		if walking != "walk_" + want[action] or bat_walking != walking:
			err = "holding %s plays %s (bat: %s), expected walk_%s on every layer" % [
					action, walking, bat_walking, want[action]]
			break
		if String(body.animation) != "idle_" + want[action]:
			err = "after %s the fighter plays %s, expected idle_%s" % [action, body.animation, want[action]]
			break
	arena.free()
	return err


func test_s05_walls_and_pillars_stop_the_fighter() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	# Down from the pit's middle: the south wall's top is at y = 144.
	fighter.position = Vector2(160, 130)
	await _hold([&"move_down"], 40)
	var south := fighter.position.y
	# Left towards the left pillar at (120, 104).
	fighter.position = Vector2(150, 101)
	await _hold([&"move_left"], 40)
	var pillar := fighter.position.x
	arena.free()
	if south > 144.0:
		return "the fighter walked into the south wall: y is %.1f, the wall starts at 144" % south
	if pillar < 127.0:
		return "the fighter walked through the pillar: x is %.1f" % pillar
	return ""


# Holds actions down for a number of physics frames, then lets them go.
func _hold(actions: Array[StringName], frames: int) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame


# Step 6: title and pause around the arena --------------------------------

const TEST_SAVES := "user://test_saves"


func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	return ""


func test_s06_title_opens_the_arena() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != ARENA_SCENE:
		return "Title's Game Scene is '%s', expected %s" % [game_scene, ARENA_SCENE]
	return ""


func test_s06_new_game_opens_the_arena() -> Variant:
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
	return "" if opened == ARENA_SCENE else "New Game > Slot 1 opened %s, expected %s" % [opened, ARENA_SCENE]


func test_s06_arena_has_music_and_pause_menu() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var music := arena.get_node_or_null("Music") as AudioStreamPlayer
	var pause := arena.get_node_or_null("PauseMenu") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay:
		err = "Arena needs a Music player that autoplays music_arena.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "Arena needs the shell's pause menu, named PauseMenu"
	arena.free()
	return err


# Pausing stops the fighter and their walk animation; Resume lets both go on.
func test_s06_pause_stops_the_fighter() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	var body := fighter.get_node("Body") as AnimatedSprite2D
	Input.action_press(&"move_right")
	await _wait_physics(10)
	var pause := arena.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	var start := fighter.position
	var frame := body.frame
	var progress := body.frame_progress
	await _wait_physics(20)
	var moved := fighter.position.distance_to(start)
	var animated := body.frame != frame or not is_equal_approx(body.frame_progress, progress)
	var paused := get_tree().paused and pause.visible
	pause.call(&"close")
	var unpaused := not get_tree().paused
	await _wait_physics(20)
	var walks := fighter.position.x > start.x + 10.0
	Input.action_release(&"move_right")
	arena.free()
	get_tree().paused = false
	if not paused:
		return "PauseMenu.open() must pause the game and show the menu"
	if moved > 0.001 or animated:
		return "the fighter moved %.3f px or kept animating while the game was paused" % moved
	if not unpaused or not walks:
		return "after Resume the fighter must walk on"
	return ""


func test_s06_pause_and_resume_by_action() -> Variant:
	var arena := await _open_arena()
	var pause := arena.get_node("PauseMenu") as CanvasLayer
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
	arena.free()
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

func test_s07_game_autoload_sets_the_save_format() -> Variant:
	var setting := _autoload_path("Game")
	if setting != "res://scripts/game.gd":
		return "autoload Game is '%s', expected res://scripts/game.gd" % setting
	var saves := get_tree().root.get_node("Saves")
	if saves.get(&"version") != 1:
		return "Saves.version is %s, expected 1 (Game sets it)" % saves.get(&"version")
	var defaults: Dictionary = saves.get(&"defaults")
	var want := {"wave": 1, "health": 5, "best_wave": 0, "wins": 0}
	if defaults != want:
		return "Saves.defaults is %s, expected %s" % [defaults, want]
	return ""


func test_s07_wave_clear_save_and_load() -> Variant:
	var game := get_tree().root.get_node("Game")
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	saves.call(&"new_run", 2)
	game.call(&"set_health", 3)
	game.call(&"record_wave", 1)
	game.call(&"record_wave", 2)
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var fresh: int = game.call(&"wave")
	var loaded: bool = saves.call(&"load_run", 2)
	var wave: int = game.call(&"wave")
	var best: int = game.call(&"best_wave")
	var health: int = game.call(&"health")
	_restore_saves(saved)
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if fresh != 1:
		return "a new run starts at wave %d, expected 1" % fresh
	if not loaded or wave != 3 or best != 2 or health != 5:
		return "after load: loaded %s, wave %d, best wave %d, health %d; expected true, 3, 2, 5" % [
				loaded, wave, best, health]
	return ""


func test_s07_health_stays_between_0_and_5() -> Variant:
	var game := get_tree().root.get_node("Game")
	var saved := _use_test_saves()
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	game.call(&"set_health", 9)
	var high: int = game.call(&"health")
	game.call(&"set_health", -2)
	var low: int = game.call(&"health")
	_restore_saves(saved)
	if high != 5 or low != 0:
		return "set_health(9) gave %d and set_health(-2) gave %d, expected 5 and 0" % [high, low]
	return ""


# A save from before a key existed still loads, and the key takes its
# default. A later version's save, or one with no version, counts as broken.
func test_s07_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var saved := _use_test_saves()
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"wave": 4}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"wave": 6}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var wave: int = game.call(&"wave")
	var health: int = game.call(&"health")
	var newer_loads: bool = saves.call(&"load_run", 3)
	_restore_saves(saved)
	if not old_loads or wave != 4 or health != 5:
		return "a save without health gave loaded %s, wave %d, health %d; expected true, 4, 5" % [
				old_loads, wave, health]
	if newer_loads:
		return "a save from version 2 loaded, but this game writes version 1"
	return ""


func test_s07_broken_main_falls_back_to_bak() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var saved := _use_test_saves()
	saves.call(&"new_run", 1)
	game.call(&"record_wave", 1)
	saves.call(&"save_run")
	game.call(&"record_wave", 2)
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path(TEST_SAVES + "/slot_1.json")
	var bak_exists := FileAccess.file_exists(path + ".bak")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var wave: int = game.call(&"wave")
	_restore_saves(saved)
	if not bak_exists:
		return "the second save didn't keep the first as slot_1.json.bak"
	if not loaded or wave != 2:
		return "with slot_1.json broken, load gave %s with wave %d; expected the .bak (wave 2)" % [
				loaded, wave]
	return ""


func test_s07_pause_save_and_continue() -> Variant:
	var saved := _use_test_saves()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 3)
	var arena := await _open_arena()
	var pause := arena.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	(pause.get_node("Dim/Panel/Menu/Save") as Button).pressed.emit()
	var heading := (pause.get_node("Dim/Panel/Menu/Heading") as Label).text
	arena.free()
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
	if file.get("version") != 1.0 or (file.get("state", {}) as Dictionary).get("wave") != 1.0:
		return "slot_3.json holds %s, expected version 1 and wave 1" % file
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
