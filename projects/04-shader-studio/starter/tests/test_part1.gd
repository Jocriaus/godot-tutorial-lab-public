# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const GARDEN_SCENE := "res://scenes/garden.tscn"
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


func test_s01_garden_scene_is_node2d() -> Variant:
	var scene := load(GARDEN_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % GARDEN_SCENE
	var garden := scene.instantiate()
	var script := garden.get_script() as Script
	var err := ""
	if not (garden is Node2D) or garden.name != &"Garden":
		err = "the scene's root is %s '%s', expected a Node2D named Garden" % [garden.get_class(), garden.name]
	elif script == null or not script.can_instantiate():
		err = "Garden has no working script (res://scripts/garden.gd)"
	garden.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_garden() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != GARDEN_SCENE:
		return "main scene is '%s', expected %s" % [main, GARDEN_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/garden_ground.png",
	"res://assets/art/garden_walls.png",
	"res://assets/art/garden_water.png",
	"res://assets/art/garden_props.png",
	"res://assets/art/garden_shadows.png",
	"res://assets/art/garden_spirit_wisp.tres",
	"res://assets/art/garden_spirit_mask.tres",
	"res://assets/art/garden_spirit_ghost.tres",
	"res://assets/art/garden_effects.tres",
	"res://assets/art/char_bearer_0bas_body_v01.tres",
	"res://assets/art/char_bearer_6tla_lant_v01.tres",
	"res://assets/audio/music_garden.wav",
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
## The bearer's animations: the four facings of each, then the two that
## only face down.
const BEARER_ANIMATIONS: PackedStringArray = [
	"idle_down", "idle_up", "idle_right", "idle_left",
	"walk_down", "walk_up", "walk_right", "walk_left",
	"zap_down", "zap_up", "zap_right", "zap_left",
	"lantern_out", "cheer",
]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# One SpriteFrames per layer holds every animation from the doll's three pages.
func test_s02_bearer_frames_hold_every_animation() -> Variant:
	for layer: String in ["0bas_body", "1out_robe", "4har_hair", "5hat_shat", "6tla_lant"]:
		var frames := load("res://assets/art/char_bearer_%s_v01.tres" % layer) as SpriteFrames
		if frames == null:
			return "char_bearer_%s_v01.tres is not a SpriteFrames" % layer
		for animation in BEARER_ANIMATIONS:
			if not frames.has_animation(animation):
				return "char_bearer_%s_v01.tres has no %s animation" % [layer, animation]
		if frames.get_frame_count(&"walk_down") != 6:
			return "walk_down has %d frames, expected 6" % frames.get_frame_count(&"walk_down")
	return ""


func test_s02_music_loops_forward() -> Variant:
	var music := load("res://assets/audio/music_garden.wav") as AudioStreamWAV
	if music == null:
		return "music_garden.wav is missing"
	if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return "music_garden.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % music.loop_mode
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_zap"]:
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
			or music.stream.resource_path != "res://assets/audio/music_garden.wav":
		err = "Title > Music's Stream must be assets/audio/music_garden.wav"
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
	&"zap": [[KEY_J], [JOY_BUTTON_X]],
	&"next_target": [[KEY_K], [JOY_BUTTON_RIGHT_SHOULDER]],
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
	var want: Array[String] = ["Move left", "Move right", "Move up", "Move down", "Zap", "Next target", "Pause"]
	for label in want:
		if label not in names:
			return "Options > Controls doesn't list %s (it lists %s)" % [label, names]
	return ""


func _key_names(codes: Array[int]) -> String:
	var names := PackedStringArray()
	for code in codes:
		names.append(OS.get_keycode_string(code))
	return "[%s]" % ", ".join(names)


# Step 4: the garden -------------------------------------------------------

const PROP_SCENE := "res://scenes/prop.tscn"
## The garden in cells: 20 by 10, hedges all round.
const GARDEN_CELLS := Rect2i(0, 0, 20, 10)
const CELL := 16
## The pond's water: two blocks of cells with the bridge's row between them.
const WATER_BLOCKS: Array[Rect2i] = [Rect2i(3, 3, 5, 2), Rect2i(3, 6, 5, 2)]
## The props that stand in the garden: name -> [kind, position].
const PROPS: Dictionary[String, Array] = {
	"LanternNorth": [1, Vector2(216, 60)],
	"LanternSouth": [1, Vector2(264, 124)],
	"OfferingBox": [2, Vector2(136, 44)],
	"BellPost": [3, Vector2(184, 44)],
}


func test_s04_three_layers_share_a_tileset() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var water := garden.get_node_or_null("Field/Water") as TileMapLayer
	var floor_layer := garden.get_node_or_null("Field/Floor") as TileMapLayer
	var walls := garden.get_node_or_null("Field/Walls") as TileMapLayer
	var err := ""
	if water == null or floor_layer == null or walls == null:
		err = "Garden needs Field > Water, Floor and Walls, all TileMapLayers"
	elif water.get_index() > floor_layer.get_index() or floor_layer.get_index() > walls.get_index():
		err = "Field's layers must be in the order Water, Floor, Walls: the water is drawn first"
	elif floor_layer.tile_set == null or floor_layer.tile_set != walls.tile_set \
			or water.tile_set != walls.tile_set:
		err = "Water, Floor and Walls must use the same TileSet (scenes/garden_tiles.tres)"
	elif floor_layer.tile_set.tile_size != Vector2i(CELL, CELL):
		err = "the TileSet's tile size is %s, expected 16 x 16" % floor_layer.tile_set.tile_size
	elif floor_layer.tile_set.get_source_count() != 3:
		err = "the TileSet has %d tile sources, expected the ground, walls and water sheets" % floor_layer.tile_set.get_source_count()
	elif floor_layer.tile_set.get_physics_layers_count() != 1:
		err = "the TileSet needs one physics layer"
	elif (garden.get_node("Field") as Node2D).position != Vector2(0, 20):
		err = "Field's position is %s, expected (0, 20): the HUD goes above it" % (garden.get_node("Field") as Node2D).position
	garden.free()
	return err


func test_s04_hedges_ring_the_garden() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var walls := garden.get_node("Field/Walls") as TileMapLayer
	var floor_layer := garden.get_node("Field/Floor") as TileMapLayer
	var err := ""
	for y in GARDEN_CELLS.size.y:
		for x in GARDEN_CELLS.size.x:
			var cell := Vector2i(x, y)
			var edge := x == 0 or y == 0 or x == GARDEN_CELLS.size.x - 1 or y == GARDEN_CELLS.size.y - 1
			# Row 1 is the north hedge's face, with the shrine's front in it.
			var wall := edge or y == 1
			var data := walls.get_cell_tile_data(cell)
			if wall and data == null:
				err = "Walls has no tile at %s" % cell
			elif wall and data.get_collision_polygons_count(0) == 0:
				err = "the wall tile at %s has no collision polygon: paint Physics Layer 0 on it" % cell
			elif not wall and data != null:
				err = "Walls has a tile at %s, inside the garden" % cell
			if err != "":
				break
		if err != "":
			break
	if err == "" and floor_layer.get_used_rect() != Rect2i(1, 2, 18, 7):
		err = "Floor covers %s, expected 18 by 7 cells from (1, 2)" % floor_layer.get_used_rect()
	garden.free()
	return err


# The pond's middle has water and no floor; everywhere else has floor.
func test_s04_pond_is_solid_water_under_the_floor() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var water := garden.get_node("Field/Water") as TileMapLayer
	var floor_layer := garden.get_node("Field/Floor") as TileMapLayer
	var err := ""
	for y in range(2, 9):
		for x in range(1, 19):
			var cell := Vector2i(x, y)
			var wet := false
			for block in WATER_BLOCKS:
				wet = wet or block.has_point(cell)
			var data := water.get_cell_tile_data(cell)
			# The pond's middle: the water cells that aren't under its bank.
			var middle := wet and x >= 4 and x <= 6 and (y == 4 or y == 6)
			if wet and data == null:
				err = "Water has no tile at %s" % cell
			elif wet and data.get_collision_polygons_count(0) == 0:
				err = "the water tile has no collision polygon: paint Physics Layer 0 on it"
			elif not wet and data != null:
				err = "Water has a tile at %s, outside the pond" % cell
			elif middle and floor_layer.get_cell_source_id(cell) != -1:
				err = "Floor has a tile at %s, over the pond's middle" % cell
			elif not middle and floor_layer.get_cell_source_id(cell) == -1:
				err = "Floor has no tile at %s" % cell
			if err != "":
				break
		if err != "":
			break
	garden.free()
	return err


func test_s04_floor_tiles_are_not_solid() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var floor_layer := garden.get_node("Field/Floor") as TileMapLayer
	var err := ""
	for cell in floor_layer.get_used_cells():
		if floor_layer.get_cell_tile_data(cell).get_collision_polygons_count(0) > 0:
			err = "the floor tile at %s has a collision polygon" % cell
			break
	garden.free()
	return err


func test_s04_prop_scene_shows_its_kind() -> Variant:
	var scene := load(PROP_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % PROP_SCENE
	var prop := scene.instantiate()
	add_child(prop)
	var shape := prop.get_node_or_null("Shape") as CollisionShape2D
	var sprite := prop.get_node_or_null("Sprite") as Sprite2D
	var err := ""
	if not (prop is StaticBody2D):
		err = "the prop's root is a %s, expected a StaticBody2D" % prop.get_class()
	elif shape == null or not (shape.shape is CircleShape2D):
		err = "Prop > Shape must hold a CircleShape2D"
	elif not is_equal_approx((shape.shape as CircleShape2D).radius, 6.0):
		err = "the prop's circle has radius %.1f, expected 6" % (shape.shape as CircleShape2D).radius
	elif sprite == null or not sprite.region_enabled or sprite.offset != Vector2(0, -16):
		err = "Prop > Sprite needs Region on and Offset (0, -16)"
	else:
		for kind: int in [1, 2, 3]:
			prop.set(&"kind", kind)
			if sprite.region_rect != Rect2(kind * 48, 0, 48, 48):
				err = "with Kind %d the sprite shows region %s, expected (%d, 0, 48, 48)" % [
						kind, sprite.region_rect, kind * 48]
				break
	prop.free()
	return err


func test_s04_props_stand_in_the_garden() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var actors := garden.get_node_or_null("Field/Actors") as Node2D
	var err := ""
	if actors == null or not actors.y_sort_enabled:
		err = "Garden needs Field > Actors, a Node2D with Y Sort Enabled on"
	else:
		for prop_name in PROPS:
			var prop := actors.get_node_or_null(prop_name) as Node2D
			if prop == null or prop.scene_file_path != PROP_SCENE:
				err = "Actors needs %s, an instance of prop.tscn" % prop_name
			elif int(prop.get(&"kind")) != PROPS[prop_name][0] or prop.position != PROPS[prop_name][1]:
				err = "%s has Kind %s at %s, expected Kind %s at %s" % [prop_name,
						prop.get(&"kind"), prop.position, PROPS[prop_name][0], PROPS[prop_name][1]]
			if err != "":
				break
		var gate := actors.get_node_or_null("Gate") as Sprite2D
		if err == "" and (gate == null or gate.region_rect != Rect2(192, 0, 48, 48)
				or gate.position != Vector2(160, 142)):
			err = "Actors needs Gate, a Sprite2D showing region (192, 0, 48, 48) at (160, 142)"
	garden.free()
	return err


# Hedges, water and props are solid where they are drawn; moss, the path and
# the bridge are not.
func test_s04_hedges_water_and_props_are_solid() -> Variant:
	var garden := await _open_garden()
	var space := garden.get_world_2d().direct_space_state
	var field := (garden.get_node("Field") as Node2D).position
	var checks: Dictionary[Vector2, bool] = {
		Vector2(8, 80): true,      # the west hedge
		Vector2(312, 80): true,    # the east hedge
		Vector2(160, 8): true,     # the shrine's eave
		Vector2(160, 24): true,    # the shrine's front
		Vector2(160, 152): true,   # the south hedge
		Vector2(88, 72): true,     # the pond's middle
		Vector2(56, 56): true,     # the pond's bank
		Vector2(216, 58): true,    # a stone lantern's foot
		Vector2(88, 88): false,    # the bridge
		Vector2(160, 104): false,  # the path
		Vector2(24, 88): false,    # the moss west of the pond
		Vector2(160, 136): false,  # under the gate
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
	garden.free()
	return err


# The garden in the tree, two physics frames later, when its bodies exist.
func _open_garden() -> Node2D:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate() as Node2D
	add_child(garden)
	await _wait_physics(2)
	return garden


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Step 5: the bearer -----------------------------------------------------

const BEARER_SCENE := "res://scenes/bearer.tscn"
const BEARER_LAYERS: Dictionary[String, String] = {
	"Body": "char_bearer_0bas_body_v01.tres",
	"Robe": "char_bearer_1out_robe_v01.tres",
	"Hair": "char_bearer_4har_hair_v01.tres",
	"Hat": "char_bearer_5hat_shat_v01.tres",
	"Lantern": "char_bearer_6tla_lant_v01.tres",
}


func test_s05_bearer_scene() -> Variant:
	var scene := load(BEARER_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % BEARER_SCENE
	var bearer := scene.instantiate()
	var body := bearer as CharacterBody2D
	var shape := bearer.get_node_or_null("Shape") as CollisionShape2D
	var err := ""
	if body == null or body.motion_mode != CharacterBody2D.MOTION_MODE_FLOATING:
		err = "the bearer must be a CharacterBody2D with Motion Mode Floating"
	elif shape == null or not (shape.shape is CapsuleShape2D):
		err = "Bearer > Shape must hold a CapsuleShape2D"
	elif bearer.get_node_or_null("Shadow") as Sprite2D == null:
		err = "Bearer needs a Shadow sprite"
	else:
		var index := -1
		for layer in BEARER_LAYERS:
			var sprite := bearer.get_node_or_null(layer) as AnimatedSprite2D
			if sprite == null or sprite.sprite_frames == null \
					or sprite.sprite_frames.resource_path.get_file() != BEARER_LAYERS[layer]:
				err = "Bearer > %s must be an AnimatedSprite2D with %s" % [layer, BEARER_LAYERS[layer]]
				break
			if sprite.offset != Vector2(0, -12):
				err = "Bearer > %s's Offset is %s, expected (0, -12)" % [layer, sprite.offset]
				break
			if sprite.get_index() < index:
				err = "the bearer's layers must be in the order Body, Robe, Hair, Hat, Lantern"
				break
			index = sprite.get_index()
	bearer.free()
	return err


func test_s05_bearer_stands_on_the_path() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var bearer := garden.get_node_or_null("Field/Actors/Bearer") as Node2D
	var err := ""
	if bearer == null or bearer.scene_file_path != BEARER_SCENE:
		err = "Field > Actors needs the bearer scene, named Bearer"
	elif bearer.position != Vector2(160, 120):
		err = "the bearer starts at %s, expected (160, 120)" % bearer.position
	garden.free()
	return err


func test_s05_moves_at_70_px_a_second() -> Variant:
	var garden := await _open_garden()
	var bearer := garden.get_node("Field/Actors/Bearer") as CharacterBody2D
	var start := bearer.position
	await _hold([&"move_right"], 30)
	var moved := bearer.position - start
	garden.free()
	# 30 frames at 60 Hz is half a second: 35 px.
	if absf(moved.x - 35.0) > 3.0 or absf(moved.y) > 0.5:
		return "holding move_right for half a second moved the bearer %s, expected about (35, 0)" % moved
	return ""


func test_s05_diagonal_is_no_faster() -> Variant:
	var garden := await _open_garden()
	var bearer := garden.get_node("Field/Actors/Bearer") as CharacterBody2D
	# On the moss east of the path, where nothing stands in the way.
	bearer.position = Vector2(200, 80)
	var start := bearer.position
	await _hold([&"move_right", &"move_down"], 30)
	var moved := (bearer.position - start).length()
	garden.free()
	if absf(moved - 35.0) > 3.0:
		return "moving diagonally for half a second covered %.1f px, expected about 35" % moved
	return ""


func test_s05_faces_and_animates() -> Variant:
	var garden := await _open_garden()
	var bearer := garden.get_node("Field/Actors/Bearer") as CharacterBody2D
	var body := bearer.get_node("Body") as AnimatedSprite2D
	var lantern := bearer.get_node("Lantern") as AnimatedSprite2D
	var err := ""
	var want: Dictionary[StringName, String] = {
		&"move_left": "left", &"move_up": "up", &"move_right": "right", &"move_down": "down",
	}
	for action in want:
		Input.action_press(action)
		await _wait_physics(4)
		var walking := String(body.animation)
		var lantern_walking := String(lantern.animation)
		Input.action_release(action)
		await _wait_physics(4)
		if walking != "walk_" + want[action] or lantern_walking != walking:
			err = "holding %s plays %s (lantern: %s), expected walk_%s on every layer" % [
					action, walking, lantern_walking, want[action]]
			break
		if String(body.animation) != "idle_" + want[action]:
			err = "after %s the bearer plays %s, expected idle_%s" % [action, body.animation, want[action]]
			break
	garden.free()
	return err


func test_s05_hedges_props_and_water_stop_the_bearer() -> Variant:
	var garden := await _open_garden()
	var bearer := garden.get_node("Field/Actors/Bearer") as CharacterBody2D
	# Down the path: the south hedge's top is at y = 144.
	bearer.position = Vector2(160, 130)
	await _hold([&"move_down"], 40)
	var south := bearer.position.y
	# Left, straight at the foot of the stone lantern at (216, 60).
	bearer.position = Vector2(240, 60)
	await _hold([&"move_left"], 50)
	var lantern := bearer.position.x
	# Left towards the pond, whose east bank ends at x = 128.
	bearer.position = Vector2(142, 72)
	await _hold([&"move_left"], 40)
	var pond := bearer.position.x
	# Left along the bridge, which crosses the pond on row 5.
	bearer.position = Vector2(142, 88)
	await _hold([&"move_left"], 40)
	var bridge := bearer.position.x
	garden.free()
	if south > 144.0:
		return "the bearer walked into the south hedge: y is %.1f, the hedge starts at 144" % south
	if lantern < 222.0:
		return "the bearer walked through the stone lantern: x is %.1f" % lantern
	if pond < 130.0:
		return "the bearer walked into the pond: x is %.1f, the water starts at 128" % pond
	if bridge > 100.0:
		return "the bearer didn't cross the bridge: x is %.1f after walking left from 142" % bridge
	return ""


# Holds actions down for a number of physics frames, then lets them go.
func _hold(actions: Array[StringName], frames: int) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame


# Step 6: title and pause around the garden --------------------------------

const TEST_SAVES := "user://test_saves"


func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	return ""


func test_s06_title_opens_the_garden() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != GARDEN_SCENE:
		return "Title's Game Scene is '%s', expected %s" % [game_scene, GARDEN_SCENE]
	return ""


func test_s06_new_game_opens_the_garden() -> Variant:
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
	return "" if opened == GARDEN_SCENE else "New Game > Slot 1 opened %s, expected %s" % [opened, GARDEN_SCENE]


func test_s06_garden_has_music_and_pause_menu() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var music := garden.get_node_or_null("Music") as AudioStreamPlayer
	var pause := garden.get_node_or_null("PauseMenu") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay:
		err = "Garden needs a Music player that autoplays music_garden.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "Garden needs the shell's pause menu, named PauseMenu"
	garden.free()
	return err


# Pausing stops the bearer and their walk animation; Resume lets both go on.
func test_s06_pause_stops_the_bearer() -> Variant:
	var garden := await _open_garden()
	var bearer := garden.get_node("Field/Actors/Bearer") as CharacterBody2D
	var body := bearer.get_node("Body") as AnimatedSprite2D
	Input.action_press(&"move_right")
	await _wait_physics(10)
	var pause := garden.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	var start := bearer.position
	var frame := body.frame
	var progress := body.frame_progress
	await _wait_physics(20)
	var moved := bearer.position.distance_to(start)
	var animated := body.frame != frame or not is_equal_approx(body.frame_progress, progress)
	var paused := get_tree().paused and pause.visible
	pause.call(&"close")
	var unpaused := not get_tree().paused
	await _wait_physics(20)
	var walks := bearer.position.x > start.x + 10.0
	Input.action_release(&"move_right")
	garden.free()
	get_tree().paused = false
	if not paused:
		return "PauseMenu.open() must pause the game and show the menu"
	if moved > 0.001 or animated:
		return "the bearer moved %.3f px or kept animating while the game was paused" % moved
	if not unpaused or not walks:
		return "after Resume the bearer must walk on"
	return ""


func test_s06_pause_and_resume_by_action() -> Variant:
	var garden := await _open_garden()
	var pause := garden.get_node("PauseMenu") as CanvasLayer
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
	garden.free()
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
	var want := {"collected": [], "light": 5, "time": 0.0, "best_time": 0.0}
	if defaults != want:
		return "Saves.defaults is %s, expected %s" % [defaults, want]
	return ""


func test_s07_collect_save_and_load() -> Variant:
	var game := get_tree().root.get_node("Game")
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	saves.call(&"new_run", 2)
	game.call(&"set_light", 3)
	game.call(&"collect", 4)
	game.call(&"collect", 9)
	game.call(&"collect", 4)
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var fresh: Array = game.call(&"collected")
	var loaded: bool = saves.call(&"load_run", 2)
	var collected: Array = game.call(&"collected")
	var light: int = game.call(&"light")
	var has_nine: bool = game.call(&"is_collected", 9)
	var has_five: bool = game.call(&"is_collected", 5)
	_restore_saves(saved)
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if not fresh.is_empty():
		return "a new hunt starts with %s collected, expected none" % [fresh]
	if not loaded or collected != [4, 9] or light != 3:
		return "after load: loaded %s, collected %s, light %d; expected true, [4, 9], 3" % [
				loaded, collected, light]
	if not has_nine or has_five:
		return "is_collected(9) is %s and is_collected(5) is %s, expected true and false" % [has_nine, has_five]
	return ""


func test_s07_light_stays_between_0_and_5() -> Variant:
	var game := get_tree().root.get_node("Game")
	var saved := _use_test_saves()
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	game.call(&"set_light", 9)
	var high: int = game.call(&"light")
	game.call(&"set_light", -2)
	var low: int = game.call(&"light")
	_restore_saves(saved)
	if high != 5 or low != 0:
		return "set_light(9) gave %d and set_light(-2) gave %d, expected 5 and 0" % [high, low]
	return ""


# A save from before a key existed still loads, and the key takes its
# default. A later version's save, or one with no version, counts as broken.
func test_s07_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var saved := _use_test_saves()
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"collected": [2, 7]}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"collected": [1]}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var collected: Array = game.call(&"collected")
	var light: int = game.call(&"light")
	var newer_loads: bool = saves.call(&"load_run", 3)
	_restore_saves(saved)
	if not old_loads or collected != [2, 7] or light != 5:
		return "a save without light gave loaded %s, collected %s, light %d; expected true, [2, 7], 5" % [
				old_loads, collected, light]
	if newer_loads:
		return "a save from version 2 loaded, but this game writes version 1"
	return ""


func test_s07_broken_main_falls_back_to_bak() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var saved := _use_test_saves()
	saves.call(&"new_run", 1)
	game.call(&"collect", 1)
	saves.call(&"save_run")
	game.call(&"collect", 2)
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path(TEST_SAVES + "/slot_1.json")
	var bak_exists := FileAccess.file_exists(path + ".bak")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var collected: Array = game.call(&"collected")
	_restore_saves(saved)
	if not bak_exists:
		return "the second save didn't keep the first as slot_1.json.bak"
	if not loaded or collected != [1]:
		return "with slot_1.json broken, load gave %s with %s collected; expected the .bak ([1])" % [
				loaded, collected]
	return ""


func test_s07_pause_save_and_continue() -> Variant:
	var saved := _use_test_saves()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 3)
	var garden := await _open_garden()
	var pause := garden.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	(pause.get_node("Dim/Panel/Menu/Save") as Button).pressed.emit()
	var heading := (pause.get_node("Dim/Panel/Menu/Heading") as Label).text
	garden.free()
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
	if file.get("version") != 1.0 or (file.get("state", {}) as Dictionary).get("light") != 5.0:
		return "slot_3.json holds %s, expected version 1 and light 5" % file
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
