# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const FARM_SCENE := "res://scenes/farm.tscn"
## From step 18 the title opens this, which asks for the seed.
const NEW_WEEK_SCENE := "res://scenes/new_week.tscn"
const TITLE_SCENE := "res://shell/title.tscn"
const OUTSIDE_SCENE := "res://scenes/maps/outside.tscn"
const TILES := "res://scenes/farm_tiles.tres"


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


func test_s01_pixels_stay_sharp() -> Variant:
	var filter: int = ProjectSettings.get_setting(
			"rendering/textures/canvas_textures/default_texture_filter", -1)
	if filter != 0:
		return "default texture filter is %d, expected 0 (Nearest)" % filter
	for setting: String in ["rendering/2d/snap/snap_2d_transforms_to_pixel",
			"rendering/2d/snap/snap_2d_vertices_to_pixel"]:
		if not ProjectSettings.get_setting(setting, false):
			return "%s should be on" % setting
	return ""


func test_s01_farm_scene_is_node2d() -> Variant:
	var scene := load(FARM_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % FARM_SCENE
	var farm := scene.instantiate()
	var script := farm.get_script() as Script
	var err := ""
	if not (farm is Node2D) or farm.name != &"Farm":
		err = "the scene's root is %s '%s', expected a Node2D named Farm" % [farm.get_class(), farm.name]
	elif script == null or not script.can_instantiate():
		err = "Farm has no working script (res://scripts/farm.gd)"
	farm.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_the_farm() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != FARM_SCENE:
		return "main scene is '%s', expected %s" % [main, FARM_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/tiles_ground_summer.png",
	"res://assets/art/tiles_walls_winter.png",
	"res://assets/art/tiles_trees_autumn.png",
	"res://assets/art/places.png",
	"res://assets/art/items.png",
	"res://assets/art/hen.tres",
	"res://assets/art/crops.png",
	"res://assets/art/day_gradient.png",
	"res://assets/audio/music_farm.wav",
	"res://assets/audio/sfx_till.wav",
	"res://assets/audio/sfx_key.wav",
	"res://assets/audio/sfx_delete.wav",
	"res://assets/audio/ui_confirm.wav",
	"res://assets/ui/ui_kit.tres",
	"res://assets/ui/title_logo.png",
	"res://assets/ui/prompt_glyphs.png",
	"res://assets/ui/prompt_glyphs_brands.png",
	"res://assets/ui/ui_focus.png",
	"res://assets/ui/hud_icons.png",
	"res://shell/title.tscn",
	"res://shell/pause_menu.tscn",
	"res://shell/keyboard.tscn",
	"res://shell/saves.gd",
]
const AUTOLOADS: Dictionary[String, String] = {
	"Settings": "res://shell/settings.gd",
	"Prompts": "res://shell/prompts.gd",
	"Toast": "res://shell/toast.tscn",
	"Saves": "res://shell/saves.gd",
	"FocusCursor": "res://shell/focus_cursor.tscn",
}
## The farmer's paper-doll items, one SpriteFrames each across three pages.
const DOLL_ITEMS: PackedStringArray = [
	"0bas_body", "1out_smck", "4har_shag", "5hat_strw", "6tla_till", "6tla_wcan", "6tla_seed",
]
const ACTIONS: PackedStringArray = ["idle", "walk", "tilling", "watering", "seeding", "pickup"]
const FACINGS: PackedStringArray = ["down", "up", "right", "left"]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# Every item's SpriteFrames holds all three pages: the same 24 animations with
# the same frame counts, so any layer plays any animation.
func test_s02_doll_sprite_frames() -> Variant:
	var counts := {}
	for item in DOLL_ITEMS:
		var path := "res://assets/art/char_farm_%s_v01.tres" % item
		var frames := load(path) as SpriteFrames
		if frames == null:
			return "%s is not a SpriteFrames" % path
		for action in ACTIONS:
			for facing in FACINGS:
				var animation := StringName("%s_%s" % [action, facing])
				if not frames.has_animation(animation):
					return "%s has no %s animation" % [path, animation]
				var count := frames.get_frame_count(animation)
				if counts.has(animation) and counts[animation] != count:
					return "%s's %s has %d frames, the other items %d" % [path, animation, count, counts[animation]]
				counts[animation] = count
	return ""


func test_s02_music_loops_forward() -> Variant:
	for song: String in ["music_farm", "sfx_rain"]:
		var stream := load("res://assets/audio/%s.wav" % song) as AudioStreamWAV
		if stream == null:
			return "%s.wav is missing" % song
		if stream.loop_mode != AudioStreamWAV.LOOP_FORWARD:
			return "%s.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % [
					song, stream.loop_mode]
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_key", "sfx_till", "sfx_bell"]:
		var stream := load("res://assets/audio/%s.wav" % sound) as AudioStreamWAV
		if stream == null:
			return "%s.wav is missing" % sound
		if stream.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			return "%s.wav loops, but only the music and the rain should" % sound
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
			or music.stream.resource_path != "res://assets/audio/music_farm.wav":
		err = "Title > Music's Stream must be assets/audio/music_farm.wav"
	elif music.bus != &"Music" or not music.autoplay:
		err = "Title > Music must autoplay on the Music bus"
	title.free()
	return err


# The focus hand points at the title's first button.
func test_s02_focus_hand_on_the_title() -> Variant:
	var cursor := get_tree().root.get_node_or_null("FocusCursor") as CanvasLayer
	if cursor == null:
		return "the FocusCursor autoload isn't running"
	var title := (load(TITLE_SCENE) as PackedScene).instantiate() as Control
	add_child(title)
	for i in 10:
		await get_tree().process_frame
	var hand := cursor.get_node_or_null("Hand") as CanvasItem
	var new_game := title.get_node("Menu/NewGame") as Button
	var err := ""
	if not new_game.has_focus():
		err = "New Game should have the focus when the title opens"
	elif hand == null or not hand.visible:
		err = "the focus hand should show beside New Game"
	title.free()
	return err


# Step 3: actions in the Input Map ----------------------------------------

## Each action's keys (physical key codes) and controller buttons.
const BINDINGS: Dictionary[StringName, Array] = {
	&"move_left": [[KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT]],
	&"move_right": [[KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT]],
	&"move_up": [[KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP]],
	&"move_down": [[KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN]],
	&"use_tool": [[KEY_J, KEY_SPACE], [JOY_BUTTON_X]],
	&"interact": [[KEY_E], [JOY_BUTTON_A]],
	&"next_tool": [[KEY_R], [JOY_BUTTON_RIGHT_SHOULDER]],
	&"previous_tool": [[KEY_Q], [JOY_BUTTON_LEFT_SHOULDER]],
	&"sprint": [[KEY_SHIFT], [JOY_BUTTON_B]],
	&"keen_eye": [[KEY_F], [JOY_BUTTON_Y]],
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
	"Move left", "Move right", "Move up", "Move down", "Use tool", "Interact", "Next tool",
	"Previous tool", "Sprint", "Keen Eye", "Pause",
]
## The shell keyboard's own actions: fixed, so not in Options > Controls.
const TYPING: Dictionary[StringName, Array] = {
	&"text_delete": [[KEY_BACKSPACE], [JOY_BUTTON_LEFT_SHOULDER]],
	&"text_space": [[KEY_SPACE], [JOY_BUTTON_RIGHT_SHOULDER]],
	&"text_done": [[KEY_ENTER, KEY_KP_ENTER], [JOY_BUTTON_START]],
}


func test_s03_bindings() -> Variant:
	for action in BINDINGS:
		var err := _check_binding(action, BINDINGS[action])
		if err != "":
			return err
		var stick: Array = []
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion:
				var motion := event as InputEventJoypadMotion
				stick = [motion.axis, motion.axis_value]
		if STICK.has(action) and stick != STICK[action].slice(0, 2):
			return "%s's stick is %s, expected axis %d at %.0f" % [action, stick, STICK[action][0], STICK[action][1]]
	return ""


func test_s03_typing_actions() -> Variant:
	for action in TYPING:
		var err := _check_binding(action, TYPING[action])
		if err != "":
			return err
	return ""


func test_s03_stick_deadzones() -> Variant:
	for action: StringName in STICK:
		var deadzone := InputMap.action_get_deadzone(action)
		if not is_equal_approx(deadzone, STICK[action][2]):
			return "%s's deadzone is %.2f, expected %.2f" % [action, deadzone, STICK[action][2]]
	return ""


# Later steps add their own actions to the end of the list.
func test_s03_actions_are_remappable() -> Variant:
	var settings := get_tree().root.get_node_or_null("Settings")
	if settings == null:
		return "there is no Settings autoload"
	var listed: Array = (settings.get(&"REMAPPABLE") as Dictionary).keys()
	if listed.slice(0, BINDINGS.size()) != BINDINGS.keys():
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
	for control in CONTROL_NAMES:
		if control not in names:
			return "Options > Controls doesn't list %s (it lists %s)" % [control, names]
	return ""


# "" if the action has exactly these keys (physical key codes) and controller
# buttons, else what is wrong.
func _check_binding(action: StringName, want: Array) -> String:
	if not InputMap.has_action(action):
		return "there is no %s action in the Input Map" % action
	var keys: Array[int] = []
	var buttons: Array[int] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			keys.append((event as InputEventKey).physical_keycode)
		elif event is InputEventJoypadButton:
			buttons.append((event as InputEventJoypadButton).button_index)
	keys.sort()
	var want_keys: Array[int] = []
	want_keys.assign(want[0])
	want_keys.sort()
	if keys != want_keys:
		return "%s's keys are %s, expected %s (use Physical Keycode)" % [
				action, _key_names(keys), _key_names(want_keys)]
	if buttons != Array(want[1], TYPE_INT, "", null):
		return "%s's controller buttons are %s, expected %s" % [action, buttons, want[1]]
	return ""


func _key_names(codes: Array[int]) -> String:
	var names := PackedStringArray()
	for code in codes:
		names.append(OS.get_keycode_string(code))
	return "[%s]" % ", ".join(names)


# Step 4: the farm ---------------------------------------------------------

## The place scenes, by file, and where step 4 puts each on the outside map.
const PLACES: Dictionary[String, Vector2] = {
	"forecast_board": Vector2(32, 128), "farmhouse": Vector2(176, 128), "hen_house": Vector2(320, 128),
	"well": Vector2(32, 304), "field": Vector2(176, 304), "pond": Vector2(464, 304),
	"stall": Vector2(32, 528), "church": Vector2(160, 528), "neighbour_house": Vector2(336, 528),
}


func test_s04_tileset_sources_and_layers() -> Variant:
	var tiles := load(TILES) as TileSet
	if tiles == null:
		return "%s is missing: save the TileSet there (Save As... on the Tile Set property)" % TILES
	if tiles.tile_size != Vector2i(16, 16):
		return "the TileSet's tiles are %s, expected 16 x 16" % tiles.tile_size
	var sheets := ["tiles_ground_summer.png", "tiles_walls_summer.png", "tiles_trees_summer.png"]
	for id in sheets.size():
		var source := tiles.get_source(id) as TileSetAtlasSource if tiles.has_source(id) else null
		if source == null or source.texture == null or source.texture.resource_path.get_file() != sheets[id]:
			return "the TileSet's source %d should be %s" % [id, sheets[id]]
	var trees := tiles.get_source(2) as TileSetAtlasSource
	if trees.texture_region_size != Vector2i(32, 48) or trees.get_tiles_count() != 7:
		return "the trees source needs Texture Region Size 32 x 48, giving 7 tiles"
	if tiles.get_physics_layers_count() < 1:
		return "the TileSet needs a physics layer"
	if tiles.get_custom_data_layer_by_name("tillable") != 0 \
			or tiles.get_custom_data_layer_type(0) != TYPE_BOOL:
		return "the TileSet needs a custom data layer named tillable, of type bool"
	if tiles.get_terrain_sets_count() < 1 or tiles.get_terrain_set_mode(0) != TileSet.TERRAIN_MODE_MATCH_SIDES:
		return "the TileSet needs a terrain set in Match Sides mode"
	if tiles.get_terrains_count(0) < 2 or tiles.get_terrain_name(0, 0) != "path" \
			or tiles.get_terrain_name(0, 1) != "fence":
		return "terrain set 0 needs the terrains path and fence, in that order"
	return ""


# Water, fences and trees are solid; grass and paths are not; only the field
# earth can be tilled.
func test_s04_tile_collisions_and_data() -> Variant:
	var tiles := load(TILES) as TileSet
	var cases: Array = [
		[0, Vector2i(0, 4), false, "grass"], [0, Vector2i(5, 1), false, "a path"],
		[0, Vector2i(7, 4), true, "water"], [0, Vector2i(3, 5), true, "a stream bank"],
		[1, Vector2i(2, 2), true, "a fence"], [1, Vector2i(5, 0), false, "the bridge"],
		[2, Vector2i(0, 0), true, "the oak"], [2, Vector2i(6, 0), true, "the log"],
	]
	for case: Array in cases:
		var data := (tiles.get_source(case[0]) as TileSetAtlasSource).get_tile_data(case[1], 0)
		if data == null:
			return "%s's tile %s is missing from source %d" % [case[3], case[1], case[0]]
		var solid := data.get_collision_polygons_count(0) > 0
		if solid != case[2]:
			return "%s (%s) %s have a collision shape" % [case[3], case[1], "should" if case[2] else "shouldn't"]
	var ground := tiles.get_source(0) as TileSetAtlasSource
	for x in 12:
		if not ground.has_tile(Vector2i(x, 4)):
			continue
		var data := ground.get_tile_data(Vector2i(x, 4), 0)
		var tillable: bool = data.get_custom_data("tillable")
		if tillable != (x == 5 or x == 6):
			return "tile (%d, 4) has tillable %s; only the field earth, (5, 4) and (6, 4), is" % [x, tillable]
	var oak := (tiles.get_source(2) as TileSetAtlasSource).get_tile_data(Vector2i(0, 0), 0)
	if oak.texture_origin != Vector2i(0, 13) or oak.y_sort_origin != 7:
		return "the trees need Texture Origin (0, 13) and Y Sort Origin 7"
	return ""


# A path tile joins its neighbours on the sides its terrain bits name.
func test_s04_path_and_fence_terrains() -> Variant:
	var tiles := load(TILES) as TileSet
	var sides := [TileSet.CELL_NEIGHBOR_TOP_SIDE, TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
			TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, TileSet.CELL_NEIGHBOR_LEFT_SIDE]
	for spec: Array in [[0, 0, "path"], [1, 1, "fence"]]:
		var source := tiles.get_source(spec[0]) as TileSetAtlasSource
		for mask in 16:
			var data := source.get_tile_data(Vector2i(mask % 4, mask >> 2), 0)
			if data.terrain_set != 0 or data.terrain != spec[1]:
				return "%s tile (%d, %d) should be terrain %s" % [spec[2], mask % 4, mask >> 2, spec[2]]
			for bit in 4:
				var want: int = spec[1] if mask & (1 << bit) else -1
				if data.get_terrain_peering_bit(sides[bit]) != want:
					return "%s tile (%d, %d): its %s side should be %s" % [spec[2], mask % 4, mask >> 2,
							["top", "right", "bottom", "left"][bit], spec[2] if want >= 0 else "empty"]
	return ""


func test_s04_outside_layers() -> Variant:
	var scene := load(OUTSIDE_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % OUTSIDE_SCENE
	var outside := scene.instantiate() as Node2D
	var err := ""
	if not outside.y_sort_enabled:
		err = "Outside needs Y Sort Enabled"
	for spec: Array in [["Ground", -3, false], ["Water", -3, false], ["Fences", 0, true], ["Decor", 0, true]]:
		var layer := outside.get_node_or_null(NodePath(spec[0])) as TileMapLayer
		if err != "":
			break
		if layer == null or layer.tile_set == null or layer.tile_set.resource_path != TILES:
			err = "Outside needs a TileMapLayer %s using %s" % [spec[0], TILES]
		elif layer.z_index != spec[1] or layer.y_sort_enabled != spec[2]:
			err = "%s needs Z Index %d and Y Sort Enabled %s" % [spec[0], spec[1], "on" if spec[2] else "off"]
	if err == "":
		var ground := outside.get_node("Ground") as TileMapLayer
		if ground.get_used_rect() != Rect2i(0, 0, 64, 48):
			err = "the Ground layer should cover 64 x 48 cells from (0, 0), not %s" % ground.get_used_rect()
		elif ground.get_cell_atlas_coords(Vector2i(2, 16)) == Vector2i(0, 4):
			err = "the lane along row 16 is missing"
		elif (outside.get_node("Water") as TileMapLayer).get_cell_source_id(Vector2i(40, 16)) != 1:
			err = "the bridge (from the walls sheet) should cross the stream at (40, 16)"
		elif (outside.get_node("Fences") as TileMapLayer).get_cell_source_id(Vector2i(37, 16)) != -1 \
				or (outside.get_node("Fences") as TileMapLayer).get_cell_source_id(Vector2i(37, 15)) != 1:
			err = "the east fence should run down column 37 with a gate at (37, 16)"
	outside.free()
	return err


func test_s04_places_on_their_lots() -> Variant:
	var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	var err := ""
	var places := outside.get_node_or_null("Places") as Node2D
	if places == null or not places.y_sort_enabled:
		err = "Outside needs a Places node with Y Sort Enabled"
	else:
		for file: String in PLACES:
			var found: Node2D = null
			for child in places.get_children():
				if child.scene_file_path == "res://scenes/places/%s.tscn" % file:
					found = child
			if found == null:
				err = "Places needs an instance of scenes/places/%s.tscn" % file
			elif not found.position.is_equal_approx(PLACES[file]):
				err = "%s should be at %s, not %s" % [found.name, PLACES[file], found.position]
			if err != "":
				break
	outside.free()
	return err


func test_s04_buildings_stand_on_their_foot() -> Variant:
	for file: String in ["farmhouse", "church", "neighbour_house", "hen_house"]:
		var place := (load("res://scenes/places/%s.tscn" % file) as PackedScene).instantiate() as Node2D
		var picture := place.get_node_or_null("Picture") as Sprite2D
		var walls := place.get_node_or_null("Walls/Shape") as CollisionShape2D
		var err := ""
		if not place.y_sort_enabled:
			err = "%s needs Y Sort Enabled" % place.name
		elif picture == null or picture.centered or not picture.region_enabled:
			err = "%s needs a Picture: a Sprite2D with Centered off and a Region" % place.name
		elif picture.position.y + picture.offset.y != -32:
			err = "%s's Picture should start 32 pixels above the lot (position + offset = -32)" % place.name
		elif walls == null or not (walls.shape is RectangleShape2D):
			err = "%s needs Walls (a StaticBody2D) with a rectangle Shape" % place.name
		place.free()
		if err != "":
			return err
	return ""


func test_s04_the_field_can_be_tilled() -> Variant:
	var field := (load("res://scenes/places/field.tscn") as PackedScene).instantiate()
	var earth := field.get_node_or_null("Earth") as TileMapLayer
	var err := ""
	if earth == null or earth.z_index != -2:
		err = "Field needs a TileMapLayer Earth with Z Index -2"
	elif earth.get_used_rect() != Rect2i(0, 0, 8, 6):
		err = "the field's Earth should be 8 x 6 cells, not %s" % earth.get_used_rect()
	else:
		for cell in earth.get_used_cells():
			if not earth.get_cell_tile_data(cell).get_custom_data("tillable"):
				err = "every cell of the field should be tillable earth; %s isn't" % cell
				break
	field.free()
	return err


func test_s04_map_has_edges() -> Variant:
	var outside := (load(OUTSIDE_SCENE) as PackedScene).instantiate()
	var edges := outside.get_node_or_null("Edges") as StaticBody2D
	var count := 0
	if edges != null:
		for shape in edges.get_children():
			if shape is CollisionShape2D and (shape as CollisionShape2D).shape is WorldBoundaryShape2D:
				count += 1
	outside.free()
	return "" if count == 4 else "Outside needs Edges, a StaticBody2D with four WorldBoundaryShape2D shapes"


# Step 5: the farmer -------------------------------------------------------

const FARMER_SCENE := "res://scenes/farmer.tscn"
const FARMER_LAYERS: Dictionary[String, String] = {
	"Body": "0bas_body", "Smock": "1out_smck", "Hair": "4har_shag", "Hat": "5hat_strw", "Tool": "6tla_till",
}


func test_s05_farmer_scene() -> Variant:
	var scene := load(FARMER_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % FARMER_SCENE
	var farmer := scene.instantiate()
	var err := _check_farmer(farmer)
	farmer.free()
	return err


func _check_farmer(farmer: Node) -> String:
	if not (farmer is CharacterBody2D):
		return "the farmer's root should be a CharacterBody2D"
	var body := farmer as CharacterBody2D
	if body.motion_mode != CharacterBody2D.MOTION_MODE_FLOATING:
		return "the farmer's Motion Mode should be Floating (seen from above, there is no floor)"
	if body.collision_layer != 2 or body.collision_mask != 1:
		return "the farmer should be on collision layer 2 (farmer) and mask layer 1 (world)"
	var layers: Array[String] = []
	for layer in farmer.get_node("Doll").get_children():
		layers.append(String(layer.name))
	if layers != FARMER_LAYERS.keys():
		return "Doll's layers are %s, expected %s, bottom to top" % [layers, FARMER_LAYERS.keys()]
	for layer_name: String in FARMER_LAYERS:
		var layer := farmer.get_node("Doll/" + layer_name) as AnimatedSprite2D
		var want := "res://assets/art/char_farm_%s_v01.tres" % FARMER_LAYERS[layer_name]
		if layer.sprite_frames == null or layer.sprite_frames.resource_path != want:
			return "%s's Sprite Frames should be %s" % [layer_name, want]
		if layer.offset != Vector2(0, -11):
			return "%s's Offset should be (0, -11), so the feet stand on the farmer's position" % layer_name
	var shape := farmer.get_node_or_null("Shape") as CollisionShape2D
	if shape == null or not (shape.shape is RectangleShape2D) or (shape.shape as RectangleShape2D).size != Vector2(10, 6):
		return "the farmer needs a Shape: a 10 x 6 rectangle at the feet"
	var camera := farmer.get_node_or_null("Camera") as Camera2D
	if camera == null or not camera.position_smoothing_enabled:
		return "the farmer needs a Camera2D named Camera with Position Smoothing on"
	return ""


func test_s05_physics_layer_names() -> Variant:
	for spec: Array in [[1, "world"], [2, "farmer"]]:
		var layer_name: String = ProjectSettings.get_setting("layer_names/2d_physics/layer_%d" % spec[0], "")
		if layer_name != spec[1]:
			return "2D physics layer %d is named '%s', expected %s" % [spec[0], layer_name, spec[1]]
	return ""


func test_s05_farmer_walks_and_faces() -> Variant:
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.position = Vector2(100, 415)
	await _wait_physics(2)
	for spec: Array in [[&"move_right", "right", Vector2.RIGHT], [&"move_left", "left", Vector2.LEFT],
			[&"move_up", "up", Vector2.UP], [&"move_down", "down", Vector2.DOWN]]:
		var start := farmer.position
		var playing := await _hold([spec[0]], 20, farmer)
		var moved := farmer.position - start
		if moved.dot(spec[2]) < 10.0:
			_close(farm)
			return "holding %s moved the farmer %s" % [spec[0], moved]
		if playing.count("walk_" + spec[1]) != 5:
			_close(farm)
			return "walking %s, the layers played %s; all five should play walk_%s" % [spec[1], playing, spec[1]]
	await _wait_physics(2)
	var idle := _layer_animations(farmer)
	_close(farm)
	if idle.count("idle_down") != 5:
		return "standing still after walking down, the layers played %s; expected idle_down" % [idle]
	return ""


# The fence round the farm stops the farmer; the camera stays inside the map.
func test_s05_fences_stop_the_farmer() -> Variant:
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.position = Vector2(40, 100)
	await _wait_physics(2)
	await _hold([&"move_left"], 60)
	var x := farmer.position.x
	var camera := farmer.get_node("Camera") as Camera2D
	var limits := Rect2i(camera.limit_left, camera.limit_top, camera.limit_right - camera.limit_left,
			camera.limit_bottom - camera.limit_top)
	_close(farm)
	if x < 30.0:
		return "walking left into the fence on column 1 took the farmer to x %.0f; it should stop them near x 37" % x
	if limits != Rect2i(0, 0, 1024, 768):
		return "the camera's limits should be the map, 0, 0, 1024 and 768, not %s" % limits
	return ""


func _open_farm() -> Node2D:
	var farm := (load(FARM_SCENE) as PackedScene).instantiate() as Node2D
	add_child(farm)
	await _wait_physics(2)
	return farm


# The animation each of the doll's layers plays, bottom to top.
func _layer_animations(character: Node) -> Array[String]:
	var out: Array[String] = []
	for layer in character.get_node("Doll").get_children():
		if layer is AnimatedSprite2D:
			out.append(String((layer as AnimatedSprite2D).animation))
	return out


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Holds actions down for a number of physics frames, then lets them go.
# Returns the animations a character's doll layers played just before.
func _hold(actions: Array[StringName], frames: int, character: Node = null) -> Array[String]:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	await get_tree().process_frame
	var playing: Array[String] = []
	if character != null:
		playing = _layer_animations(character)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame
	return playing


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


# Step 6: title, pause and the farm -----------------------------------------

func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	var title := scene.instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != FARM_SCENE and game_scene != NEW_WEEK_SCENE:
		return "Title's Game Scene is '%s', expected %s (or from step 18 %s)" % [
				game_scene, FARM_SCENE, NEW_WEEK_SCENE]
	return ""


# New Game, Slot 1, then Done on the keyboard with no name: the farm opens.
func test_s06_new_game_opens_the_farm() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await get_tree().process_frame
	(title.get_node("Menu/NewGame") as Button).pressed.emit()
	await get_tree().process_frame
	(title.get_node("SlotPicker/Panel/Menu/Slot1") as Button).pressed.emit()
	await get_tree().create_timer(0.3).timeout
	var asked := (title.get_node("SlotPicker/Keyboard") as CanvasItem).visible
	await _press(&"text_done")
	await get_tree().create_timer(0.6).timeout
	# From step 18 the seed comes next: Done again picks one at random.
	if get_tree().current_scene != null and get_tree().current_scene.scene_file_path == NEW_WEEK_SCENE:
		await _press(&"text_done")
		await get_tree().create_timer(0.3).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(title):
		_close(title)
	if not asked:
		return "New Game > Slot 1 should open the keyboard to name the save"
	return "" if opened == FARM_SCENE else "Done on the keyboard opened %s, expected %s" % [opened, FARM_SCENE]


func test_s06_farm_has_music_pause_and_end() -> Variant:
	var farm := (load(FARM_SCENE) as PackedScene).instantiate()
	var music := farm.get_node_or_null("Music") as AudioStreamPlayer
	var pause := farm.get_node_or_null("PauseMenu") as CanvasLayer
	var end := farm.get_node_or_null("EndScreen") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay \
			or music.stream.resource_path != "res://assets/audio/music_farm.wav":
		err = "the Farm needs a Music player that autoplays music_farm.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "the Farm needs the shell's pause menu, named PauseMenu"
	elif end == null or end.scene_file_path != "res://shell/end_screen.tscn":
		err = "the Farm needs the shell's end screen, named EndScreen"
	farm.free()
	return err


# pause stops the farmer mid-walk; pause again lets them go on.
func test_s06_pause_stops_the_farmer() -> Variant:
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.position = Vector2(100, 380)
	await _wait_physics(5)
	Input.action_press(&"move_right")
	await _wait_physics(5)
	await _press(&"pause")
	var paused := get_tree().paused
	var menu_open := (farm.get_node("PauseMenu") as CanvasLayer).visible
	var at := farmer.position
	await get_tree().create_timer(0.3).timeout
	var moved_paused := farmer.position.distance_to(at)
	await _press(&"pause")
	var resumed := not get_tree().paused
	await _wait_physics(10)
	var moved_after := farmer.position.distance_to(at)
	Input.action_release(&"move_right")
	get_tree().paused = false
	_close(farm)
	if not paused or not menu_open:
		return "pause should pause the game and open the pause menu"
	if moved_paused > 0.001:
		return "the farmer moved %.1f pixels while paused" % moved_paused
	if not resumed or moved_after < 5.0:
		return "pause again should close the menu and let the farmer walk on"
	return ""


# Step 7: save data for this game -------------------------------------------

const TEST_SAVES := "user://test_saves"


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
	var expected := {"day": 1, "minute": 360, "seed": 0,
			"items": {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2},
			"map": "outside", "spot": [], "facing": "down"}
	var defaults: Dictionary = saves.get(&"defaults")
	for key: String in expected:
		if defaults.get(key) != expected[key]:
			return "a new week must start with %s = %s, not %s" % [key, expected[key], defaults.get(key)]
	return ""


func test_s07_clock_text() -> Variant:
	var game := _game()
	for case: Array in [[360.0, "06:00"], [390.0, "06:30"], [1079.99, "17:59"], [1440.0, "24:00"],
			[425.5, "07:05"]]:
		var text: String = game.call(&"clock_text", case[0])
		if text != case[1]:
			return "clock_text(%s) gave %s, expected %s" % [case[0], text, case[1]]
	return ""


func test_s07_items_add_and_run_out() -> Variant:
	var game := _game()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	game.call(&"add_item", "egg", 2)
	game.call(&"add_item", "seeds_turnip", -6)
	game.call(&"add_item", "seeds_bean", -1)
	var got := [game.call(&"count", "egg"), game.call(&"count", "seeds_turnip"),
			game.call(&"count", "seeds_bean"), game.call(&"count", "pumpkin")]
	var items: Dictionary = (saves.get(&"state") as Dictionary)["items"]
	var defaults: Dictionary = saves.get(&"defaults")
	if got != [2, 0, 3, 0]:
		return "after +2 eggs, -6 turnip seeds, -1 bean seeds: eggs, turnip seeds, bean seeds, pumpkins %s; expected [2, 0, 3, 0]" % [got]
	if items.has("seeds_turnip"):
		return "an item run out should leave the list"
	if (defaults["items"] as Dictionary).get("seeds_turnip") != 6:
		return "add_item changed the defaults: copy the list before changing it"
	return ""


func test_s07_day_minute_items_and_spot_save_and_load() -> Variant:
	var game := _game()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 2)
	var fresh := [game.call(&"day"), game.call(&"minute"), game.call(&"run_seed"), game.call(&"has_spot")]
	game.call(&"set_minute", 840.0)
	game.call(&"add_item", "egg", 1)
	game.call(&"set_spot", Vector2(120, 340), "left")
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var loaded: bool = saves.call(&"load_run", 2)
	var back := [game.call(&"minute"), game.call(&"count", "egg"), game.call(&"spot"), game.call(&"facing"),
			game.call(&"map")]
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if fresh != [1, 360.0, 0, false]:
		return "a new week holds day, minute, seed, has_spot %s; expected [1, 360, 0, false]" % [fresh]
	if not loaded or back != [840.0, 1, Vector2(120, 340), "left", "outside"]:
		return "after load: loaded %s, minute, eggs, spot, facing, map %s" % [loaded, back]
	if back[1] is not int:
		return "count() must return an int, even from a loaded save"
	return ""


func test_s07_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"day": 3}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"day": 5}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var game := _game()
	var got := [game.call(&"day"), game.call(&"minute"), game.call(&"count", "seeds_bean"), game.call(&"has_spot")]
	var newer_loads: bool = saves.call(&"load_run", 3)
	if not old_loads or got != [3, 360.0, 4, false]:
		return "a save with only day gave loaded %s and %s; expected true and [3, 360, 4, false]" % [old_loads, got]
	if newer_loads:
		return "a save from version 2 loaded, but this game writes version 1"
	return ""


func test_s07_broken_main_falls_back_to_bak() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	_game().call(&"set_minute", 600.0)
	saves.call(&"save_run")
	_game().call(&"set_minute", 660.0)
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path(TEST_SAVES + "/slot_1.json")
	var bak_exists := FileAccess.file_exists(path + ".bak")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var minute: float = _game().call(&"minute")
	if not bak_exists:
		return "the second save didn't keep the first as slot_1.json.bak"
	if not loaded or minute != 600.0:
		return "with slot_1.json broken, load gave %s at minute %s; expected the .bak (600)" % [loaded, minute]
	return ""


# Continue: the farmer starts where the save says, facing the way they faced.
func test_s07_continue_puts_the_farmer_back() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_write_json(TEST_SAVES + "/slot_2.json", {"version": 1,
			"state": {"spot": [120.0, 340.0], "facing": "left", "minute": 600.0}})
	var loaded: bool = saves.call(&"load_run", 2)
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	var at := farmer.global_position
	var facing: Variant = farmer.get(&"facing")
	var camera := (farmer.get_node("Camera") as Camera2D).get_screen_center_position()
	_close(farm)
	if not loaded:
		return "the test save didn't load"
	if at.distance_to(Vector2(120, 340)) > 0.5 or facing != "left":
		return "Continue put the farmer at %s facing %s, not at (120, 340) facing left" % [at, facing]
	if camera.distance_to(Vector2(160, 340)) > 1.0:
		return "the camera should jump to the farmer at once (centred at (160, 340) by the map's left edge), not glide: it is at %s" % camera
	return ""


# Pause > Save records where the farmer stands.
func test_s07_pause_save_records_the_spot() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.position = Vector2(150, 380)
	farmer.set(&"facing", "up")
	await _wait_physics(5)
	await _press(&"pause")
	var save := farm.get_node("PauseMenu/Dim/Panel/Menu/Save") as Button
	save.pressed.emit()
	# From step 33 the save puts its icon up first, and the heading changes
	# once the icon is gone, two seconds on.
	var heading_label := farm.get_node("PauseMenu/Dim/Panel/Menu/Heading") as Label
	for i in 300:
		if heading_label.text != "Paused":
			break
		await get_tree().process_frame
	var heading := heading_label.text
	get_tree().paused = false
	_close(farm)
	var file := _read_json(TEST_SAVES + "/slot_1.json")
	var state: Dictionary = file.get("state", {})
	if heading != "Saved":
		return "Pause > Save should say Saved, not %s" % heading
	if state.get("spot") != [150.0, 380.0] or state.get("facing") != "up" or state.get("map") != "outside":
		return "saving at (150, 380) facing up wrote map %s, spot %s, facing %s" % [
				state.get("map"), state.get("spot"), state.get("facing")]
	return ""


func _game() -> Node:
	return get_tree().root.get_node("Game")


func _read_json(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text)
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
