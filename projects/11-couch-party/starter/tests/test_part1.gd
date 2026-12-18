# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const PARK_SCENE := "res://scenes/park.tscn"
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


func test_s01_park_scene_is_node2d() -> Variant:
	var scene := load(PARK_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % PARK_SCENE
	var park := scene.instantiate()
	var script := park.get_script() as Script
	var err := ""
	if not (park is Node2D) or park.name != &"Park":
		err = "the scene's root is %s '%s', expected a Node2D named Park" % [park.get_class(), park.name]
	elif script == null or not script.can_instantiate():
		err = "Park has no working script (res://scripts/park.gd)"
	park.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_the_park() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != PARK_SCENE:
		return "main scene is '%s', expected %s" % [main, PARK_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/tiles_park.png",
	"res://assets/art/tiles_lake.png",
	"res://assets/art/party_props.png",
	"res://assets/art/props_small.png",
	"res://assets/art/party_shadows.png",
	"res://assets/art/party_effects.tres",
	"res://assets/art/coin.tres",
	"res://assets/audio/music_board.wav",
	"res://assets/audio/music_minigame.wav",
	"res://assets/audio/sfx_join.wav",
	"res://assets/audio/sfx_key.wav",
	"res://assets/audio/sfx_delete.wav",
	"res://assets/audio/sfx_achievement.wav",
	"res://assets/audio/ui_confirm.wav",
	"res://assets/ui/ui_kit.tres",
	"res://assets/ui/title_logo.png",
	"res://assets/ui/prompt_glyphs.png",
	"res://assets/ui/prompt_glyphs_brands.png",
	"res://assets/ui/ui_focus.png",
	"res://assets/ui/autosave.tres",
	"res://assets/ui/hud_icons.png",
	"res://shell/title.tscn",
	"res://shell/pause_menu.tscn",
	"res://shell/keyboard.tscn",
	"res://shell/saves.gd",
	"res://shell/user_folder.gd",
]
const AUTOLOADS: Dictionary[String, String] = {
	"Settings": "res://shell/settings.gd",
	"Prompts": "res://shell/prompts.gd",
	"Toast": "res://shell/toast.tscn",
	"Saves": "res://shell/saves.gd",
	"FocusCursor": "res://shell/focus_cursor.tscn",
	"Achievements": "res://shell/achievements.gd",
}
## The guests' paper-doll items, one SpriteFrames each across four pages:
## the bodies (a person in two skins, and the four animals), the animals'
## tails, the party outfit, the two hair styles and the party hat.
const DOLL_ITEMS: PackedStringArray = [
	"0bas_human_v01", "0bas_human_v02", "0bas_fox_v01", "0bas_bear_v01", "0bas_rabbit_v01",
	"0bas_cat_v01", "2clo_fox_v01", "2clo_bear_v01", "2clo_rabbit_v01", "2clo_cat_v01",
	"1out_party_v01", "4har_bob_v01", "4har_curl_v01", "5hat_party_v01",
]
## The animations every item has: four facings of these...
const FOUR_WAYS: PackedStringArray = ["idle", "walk", "shove", "hit", "carry"]
## ...and these, in the one facing each is drawn in.
const ONE_WAY: PackedStringArray = [
	"fall_down", "climb_down", "cheer_down", "slump_down", "stunned_down", "pump_down",
	"pull_right", "pull_left", "throw_down", "wave_down",
]
const FACINGS: PackedStringArray = ["down", "up", "right", "left"]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# Every item's SpriteFrames holds all four pages: the same 30 animations
# with the same frame counts, so any layer plays any animation.
func test_s02_doll_sprite_frames() -> Variant:
	var names: Array[StringName] = []
	for action in FOUR_WAYS:
		for facing in FACINGS:
			names.append(StringName("%s_%s" % [action, facing]))
	for animation in ONE_WAY:
		names.append(StringName(animation))
	var counts := {}
	for item in DOLL_ITEMS:
		var path := "res://assets/art/char_guest_%s.tres" % item
		var frames := load(path) as SpriteFrames
		if frames == null:
			return "%s is not a SpriteFrames" % path
		for animation in names:
			if not frames.has_animation(animation):
				return "%s has no %s animation" % [path, animation]
			var count := frames.get_frame_count(animation)
			if counts.has(animation) and counts[animation] != count:
				return "%s's %s has %d frames, the other items %d" % [path, animation, count, counts[animation]]
			counts[animation] = count
	return ""


func test_s02_music_loops_forward() -> Variant:
	for song: String in ["music_board", "music_minigame", "music_winner"]:
		var music := load("res://assets/audio/%s.wav" % song) as AudioStreamWAV
		if music == null:
			return "%s.wav is missing" % song
		if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
			return "%s.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % [song, music.loop_mode]
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_key", "sfx_join", "sfx_coin", "sfx_bell"]:
		var stream := load("res://assets/audio/%s.wav" % sound) as AudioStreamWAV
		if stream == null:
			return "%s.wav is missing" % sound
		if stream.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			return "%s.wav loops, but only the music should" % sound
	return ""


func test_s02_shell_autoloads() -> Variant:
	for autoload in AUTOLOADS:
		var path := _autoload_path(autoload)
		if path != AUTOLOADS[autoload]:
			return "autoload %s is '%s', expected %s (Project Settings > Globals)" % [
					autoload, path, AUTOLOADS[autoload]]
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


# One of the title's buttons. Step 20 moves the menu into a ScrollContainer,
# Scroll; the steps before have it at the top of the scene.
func _title_button(title: Node, button: String) -> Variant:
	var found := title.get_node_or_null("Scroll/Menu/" + button)
	return found if found != null else title.get_node("Menu/" + button)


func test_s02_title_has_logo_and_music() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var logo := title.get_node_or_null("Logo") as TextureRect
	var music := title.get_node_or_null("Music") as AudioStreamPlayer
	var err := ""
	if logo == null or logo.texture == null or logo.texture.resource_path != "res://assets/ui/title_logo.png":
		err = "Title > Logo must show assets/ui/title_logo.png"
	elif music == null or music.stream == null \
			or music.stream.resource_path != "res://assets/audio/music_board.wav":
		err = "Title > Music's Stream must be assets/audio/music_board.wav"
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
	var new_game := _title_button(title, "NewGame") as Button
	var err := ""
	if not new_game.has_focus():
		err = "New Game should have the focus when the title opens"
	elif hand == null or not hand.visible:
		err = "the focus hand should show beside New Game"
	title.free()
	return err


# Step 3: actions in the Input Map ----------------------------------------

## Each action's keys (physical key codes) and controller buttons: key set A
## (WASD, F, Escape) and a controller. Step 9 adds key set B's own actions.
const BINDINGS: Dictionary[StringName, Array] = {
	&"move_left": [[KEY_A], [JOY_BUTTON_DPAD_LEFT]],
	&"move_right": [[KEY_D], [JOY_BUTTON_DPAD_RIGHT]],
	&"move_up": [[KEY_W], [JOY_BUTTON_DPAD_UP]],
	&"move_down": [[KEY_S], [JOY_BUTTON_DPAD_DOWN]],
	&"action": [[KEY_F], [JOY_BUTTON_A]],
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
	"Move left", "Move right", "Move up", "Move down", "Action", "Pause",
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


# Step 4: the park --------------------------------------------------------

const TILES := "res://scenes/park_tiles.tres"
const PLACES: Dictionary[String, Array] = {
	"res://scenes/prize_stall.tscn": [Vector2(120, 264)],
	"res://scenes/tree.tscn": [Vector2(120, 136), Vector2(200, 272), Vector2(456, 136), Vector2(520, 272)],
}


func test_s04_tileset_sources_and_layers() -> Variant:
	var tiles := load(TILES) as TileSet
	if tiles == null:
		return "%s is missing: save the TileSet there (Save As... on the Tile Set property)" % TILES
	if tiles.tile_size != Vector2i(16, 16):
		return "the TileSet's tiles are %s, expected 16 x 16" % tiles.tile_size
	var sheets := ["tiles_park.png", "tiles_lake.png"]
	for id in sheets.size():
		var source := tiles.get_source(id) as TileSetAtlasSource if tiles.has_source(id) else null
		if source == null or source.texture == null or source.texture.resource_path.get_file() != sheets[id]:
			return "the TileSet's source %d should be %s" % [id, sheets[id]]
	if (tiles.get_source(0) as TileSetAtlasSource).get_tiles_count() != 40:
		return "the park atlas should have 40 tiles, one in each of its 8 x 5 cells"
	if tiles.get_physics_layers_count() < 1:
		return "the TileSet needs a physics layer"
	if tiles.get_terrain_sets_count() < 1 or tiles.get_terrain_set_mode(0) != TileSet.TERRAIN_MODE_MATCH_SIDES:
		return "the TileSet needs a terrain set in Match Sides mode"
	if tiles.get_terrains_count(0) < 2 or tiles.get_terrain_name(0, 0) != "path" \
			or tiles.get_terrain_name(0, 1) != "hedge":
		return "terrain set 0 needs the terrains path and hedge, in that order"
	return ""


# The water is one tile that plays the strip's four frames.
func test_s04_water_is_animated() -> Variant:
	# The TileSet is kept in a variable: a source whose TileSet is freed no
	# longer knows its layers.
	var tiles := load(TILES) as TileSet
	var lake := tiles.get_source(1) as TileSetAtlasSource
	var water := Vector2i(0, 0)
	if not lake.has_tile(water):
		return "the lake atlas needs the water tile at (0, 0)"
	if lake.get_tile_animation_columns(water) != 4 or lake.get_tile_animation_frames_count(water) != 4:
		return "the water tile needs Animation Columns 4 and four Frames, not %d and %d" % [
				lake.get_tile_animation_columns(water), lake.get_tile_animation_frames_count(water)]
	for frame in 4:
		if not is_equal_approx(lake.get_tile_animation_frame_duration(water, frame), 0.25):
			return "the water's frame %d lasts %s s; each should last 0.25 s" % [
					frame, lake.get_tile_animation_frame_duration(water, frame)]
	return ""


# Hedges are solid; grass, paths and the board's spaces are not.
func test_s04_only_hedges_are_solid() -> Variant:
	var tiles := load(TILES) as TileSet
	var park := tiles.get_source(0) as TileSetAtlasSource
	for row in 5:
		for column in 8:
			var solid := park.get_tile_data(Vector2i(column, row), 0).get_collision_polygons_count(0) > 0
			var hedge := row < 4 and column >= 4
			if solid != hedge:
				return "tile (%d, %d) %s have a collision shape: only the hedges, columns 4 to 7 of rows 0 to 3, do" % [
						column, row, "should" if hedge else "shouldn't"]
	return ""


# A path or hedge tile joins its neighbours on the sides its terrain bits name.
func test_s04_path_and_hedge_terrains() -> Variant:
	var tiles := load(TILES) as TileSet
	var park := tiles.get_source(0) as TileSetAtlasSource
	var sides := [TileSet.CELL_NEIGHBOR_TOP_SIDE, TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
			TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, TileSet.CELL_NEIGHBOR_LEFT_SIDE]
	for spec: Array in [[0, 0, "path"], [4, 1, "hedge"]]:
		for mask in 16:
			var coords := Vector2i(spec[0] + mask % 4, mask >> 2)
			var data := park.get_tile_data(coords, 0)
			if data.terrain_set != 0 or data.terrain != spec[1]:
				return "tile %s should be terrain %s" % [coords, spec[2]]
			for bit in 4:
				var want: int = spec[1] if mask & (1 << bit) else -1
				if data.get_terrain_peering_bit(sides[bit]) != want:
					return "%s tile %s: its %s side should be %s" % [spec[2], coords,
							["top", "right", "bottom", "left"][bit], spec[2] if want >= 0 else "empty"]
	return ""


func test_s04_park_layers() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate() as Node2D
	var err := ""
	if not park.y_sort_enabled:
		err = "Park needs Y Sort Enabled"
	for spec: Array in [["Ground", -3, false], ["Water", -3, false], ["Hedges", 0, true]]:
		var layer := park.get_node_or_null(NodePath(spec[0])) as TileMapLayer
		if err != "":
			break
		if layer == null or layer.tile_set == null or layer.tile_set.resource_path != TILES:
			err = "Park needs a TileMapLayer %s using %s" % [spec[0], TILES]
		elif layer.z_index != spec[1] or layer.y_sort_enabled != spec[2]:
			err = "%s needs Z Index %d and Y Sort Enabled %s" % [spec[0], spec[1], "on" if spec[2] else "off"]
	if err == "":
		var ground := park.get_node("Ground") as TileMapLayer
		var water := park.get_node("Water") as TileMapLayer
		var hedges := park.get_node("Hedges") as TileMapLayer
		if ground.get_used_rect() != Rect2i(0, 0, 40, 23):
			err = "the Ground layer should cover 40 x 23 cells from (0, 0), not %s" % ground.get_used_rect()
		# The ring's corner joins east and south (2 + 4 = 6: column 2, row 1);
		# its top runs east and west (2 + 8 = 10: column 2, row 2).
		elif ground.get_cell_atlas_coords(Vector2i(4, 4)) != Vector2i(2, 1) \
				or ground.get_cell_atlas_coords(Vector2i(20, 4)) != Vector2i(2, 2):
			err = "the path should run round the ring from (4, 4) to (35, 18), joined at its corners"
		elif water.get_used_rect() != Rect2i(16, 8, 8, 6) or water.get_used_cells().size() != 48:
			err = "the pond should fill the 8 x 6 cells from (16, 8) to (23, 13), not %s" % water.get_used_rect()
		elif hedges.get_used_rect() != Rect2i(0, 0, 40, 23) or hedges.get_used_cells().size() != 122:
			err = "the hedges should run all round the park's edge, and nowhere else"
	park.free()
	return err


# In the running park: the hedges, the stall and the tree trunks block; the
# path, the grass and the pond don't (step 17 makes the pond a place to fall in).
func test_s04_collisions_in_the_park() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate() as Node2D
	add_child(park)
	await _wait_physics(2)
	var space := park.get_world_2d().direct_space_state
	var err := ""
	var cases: Array = [
		[Vector2(8, 100), true, "the west hedge"], [Vector2(320, 360), true, "the south hedge"],
		[Vector2(120, 260), true, "the Prize Stall's counter"], [Vector2(456, 134), true, "a tree's trunk"],
		[Vector2(72, 200), false, "the path"], [Vector2(40, 40), false, "the grass"],
		[Vector2(320, 176), false, "the pond"], [Vector2(456, 110), false, "a tree's leaves"],
	]
	for case: Array in cases:
		var query := PhysicsPointQueryParameters2D.new()
		query.position = case[0]
		var solid := not space.intersect_point(query).is_empty()
		if solid != case[1]:
			err = "%s, at %s, %s be solid" % [case[2], case[0], "should" if case[1] else "shouldn't"]
			break
	park.free()
	return err


func test_s04_places_in_the_park() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate()
	var places := park.get_node_or_null("Places") as Node2D
	var err := ""
	if places == null or not places.y_sort_enabled:
		err = "Park needs a Node2D Places with Y Sort Enabled"
	else:
		for path: String in PLACES:
			var found: Array[Vector2] = []
			for child in places.get_children():
				if child.scene_file_path == path:
					found.append((child as Node2D).position)
			for at: Vector2 in PLACES[path]:
				if not found.has(at):
					err = "Places needs an instance of %s at %s" % [path.get_file(), at]
					break
			if err != "":
				break
	park.free()
	return err


# A prop's position is its foot: the picture is lifted by its offset, and its
# body is a rectangle round the foot.
func test_s04_props_stand_on_their_foot() -> Variant:
	for spec: Array in [["prize_stall", Rect2(0, 0, 64, 64), false], ["tree", Rect2(64, 0, 64, 64), true]]:
		var prop := (load("res://scenes/%s.tscn" % spec[0]) as PackedScene).instantiate() as Node2D
		var picture := prop.get_node_or_null("Picture") as Sprite2D
		var shape := prop.get_node_or_null("Body/Shape") as CollisionShape2D
		var shadow := prop.get_node_or_null("Shadow") as Sprite2D
		var err := ""
		if prop == null:
			err = "scenes/%s.tscn's root should be a Node2D" % spec[0]
		elif picture == null or picture.texture == null or picture.texture.resource_path.get_file() != "props_big.png" \
				or not picture.region_enabled or picture.region_rect != spec[1]:
			err = "%s needs a Picture: a Sprite2D of props_big.png with Region %s" % [prop.name, spec[1]]
		elif picture.offset != Vector2(0, -29):
			err = "%s's Picture needs Offset (0, -29), so its foot is at the scene's origin" % prop.name
		elif shape == null or not (shape.shape is RectangleShape2D) or not (prop.get_node("Body") is StaticBody2D):
			err = "%s needs a StaticBody2D Body with a CollisionShape2D Shape, a rectangle" % prop.name
		elif spec[2] and (shadow == null or shadow.z_index != -1 or shadow.region_rect != Rect2(128, 0, 32, 16)):
			err = "%s needs a Shadow: shadow_big from party_shadows.png, Z Index -1" % prop.name
		prop.free()
		if err != "":
			return err
	return ""


# Step 5: one guest --------------------------------------------------------

const GUEST_SCENE := "res://scenes/guest.tscn"
const GUEST_LAYERS: Dictionary[String, String] = {
	"Body": "0bas_human", "Outfit": "1out_party", "Hair": "4har_bob", "Hat": "5hat_party",
}


func test_s05_guest_scene() -> Variant:
	var scene := load(GUEST_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % GUEST_SCENE
	var guest := scene.instantiate()
	var err := _check_guest(guest)
	guest.free()
	return err


func _check_guest(guest: Node) -> String:
	if not (guest is CharacterBody2D):
		return "the guest's root should be a CharacterBody2D"
	var body := guest as CharacterBody2D
	if body.motion_mode != CharacterBody2D.MOTION_MODE_FLOATING:
		return "the guest's Motion Mode should be Floating (seen from above, there is no floor)"
	if body.collision_layer != 2 or body.collision_mask & 1 == 0:
		return "the guest should be on collision layer 2 (guests) with layer 1 (world) in its mask"
	var shadow := guest.get_node_or_null("Shadow") as Sprite2D
	if shadow == null or shadow.region_rect != Rect2(0, 0, 32, 16) or shadow.z_index != -1:
		return "the guest needs a Shadow: shadow_guest from party_shadows.png, Region (0, 0, 32, 16), Z Index -1"
	var doll := guest.get_node_or_null("Doll")
	if doll == null:
		return "the guest needs a Node2D named Doll holding its layers"
	for layer_name: String in GUEST_LAYERS:
		var layer := doll.get_node_or_null(layer_name) as AnimatedSprite2D
		var want := "res://assets/art/char_guest_%s_v01.tres" % GUEST_LAYERS[layer_name]
		if layer == null or layer.sprite_frames == null or layer.sprite_frames.resource_path != want:
			return "Doll needs an AnimatedSprite2D %s with Sprite Frames %s" % [layer_name, want]
		if layer.offset != Vector2(0, -11):
			return "%s's Offset should be (0, -11), so the feet stand on the guest's position" % layer_name
	var order: Array[String] = []
	for layer in doll.get_children():
		if GUEST_LAYERS.has(String(layer.name)):
			order.append(String(layer.name))
	if order != GUEST_LAYERS.keys():
		return "Doll's layers are %s, bottom to top; expected %s in that order" % [order, GUEST_LAYERS.keys()]
	var shape := guest.get_node_or_null("Shape") as CollisionShape2D
	if shape == null or not (shape.shape is RectangleShape2D) or (shape.shape as RectangleShape2D).size != Vector2(10, 6):
		return "the guest needs a Shape: a 10 x 6 rectangle at the feet"
	return ""


func test_s05_physics_layer_names() -> Variant:
	for spec: Array in [[1, "world"], [2, "guests"]]:
		var layer_name: String = ProjectSettings.get_setting("layer_names/2d_physics/layer_%d" % spec[0], "")
		if layer_name != spec[1]:
			return "2D physics layer %d is named '%s', expected %s" % [spec[0], layer_name, spec[1]]
	return ""


# Until step 10, the guest is placed in the park by hand; from step 10 the
# park makes one for each seat (test_s10_park_makes_a_guest_per_seat).
func test_s05_s09_guest_in_the_park() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate()
	var guests := park.get_node_or_null("Guests") as Node2D
	var err := ""
	if guests == null or not guests.y_sort_enabled:
		err = "Park needs a Node2D Guests with Y Sort Enabled, so the guests sort with the trees"
	else:
		var found := false
		for child in guests.get_children():
			found = found or child.scene_file_path == GUEST_SCENE
		if not found:
			err = "Guests needs an instance of %s" % GUEST_SCENE
	park.free()
	return err


# Step 16 makes the camera follow the guests; until then it shows the whole
# park at half size.
func test_s05_s15_camera_shows_the_park() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate()
	var camera := park.get_node_or_null("Camera") as Camera2D
	var err := ""
	if camera == null:
		err = "Park needs a Camera2D named Camera"
	elif camera.position != Vector2(320, 184) or camera.zoom != Vector2(0.5, 0.5):
		err = "the Camera should be at (320, 184), the park's middle, with Zoom (0.5, 0.5)"
	park.free()
	return err


func test_s05_guest_walks_and_faces() -> Variant:
	var park := await _open_playground()
	var guest := _test_guest(park, Vector2(320, 64))
	await _wait_physics(2)
	for spec: Array in [[&"move_right", "right", Vector2.RIGHT], [&"move_left", "left", Vector2.LEFT],
			[&"move_down", "down", Vector2.DOWN], [&"move_up", "up", Vector2.UP]]:
		var start := guest.position
		var playing := await _hold([spec[0]], 20, guest)
		var moved := guest.position - start
		if moved.dot(spec[2]) < 10.0:
			_close(park)
			return "holding %s moved the guest %s" % [spec[0], moved]
		if playing.count("walk_" + spec[1]) != playing.size() or playing.size() < 4:
			_close(park)
			return "walking %s, the layers played %s; all of them should play walk_%s" % [spec[1], playing, spec[1]]
	await _wait_physics(2)
	var idle := _layer_animations(guest)
	_close(park)
	if idle.count("idle_up") != idle.size():
		return "standing still after walking up, the layers played %s; expected idle_up" % [idle]
	return ""


# Going diagonally is no faster than going straight.
func test_s05_diagonal_is_not_faster() -> Variant:
	var park := await _open_playground()
	var guest := _test_guest(park, Vector2(160, 64))
	await _wait_physics(2)
	var start := guest.position
	await _hold([&"move_right"], 30)
	var straight := guest.position.distance_to(start)
	start = guest.position
	await _hold([&"move_right", &"move_down"], 30)
	var diagonal := guest.position.distance_to(start)
	_close(park)
	if diagonal > straight + 1.0:
		return "the guest went %.1f px diagonally but %.1f px straight in the same time" % [diagonal, straight]
	return ""


# The hedge round the park stops the guest, and so does a tree's trunk.
func test_s05_hedges_stop_the_guest() -> Variant:
	var park := await _open_playground()
	var guest := _test_guest(park, Vector2(40, 100))
	await _wait_physics(2)
	await _hold([&"move_left"], 60)
	var x := guest.position.x
	guest.position = Vector2(456, 160)
	await _wait_physics(2)
	await _hold([&"move_up"], 60)
	var y := guest.position.y
	_close(park)
	if x < 18.0:
		return "walking left into the hedge took the guest to x %.0f; the hedge should stop them at about x 21" % x
	if y < 136.0:
		return "walking up into a tree's trunk took the guest to y %.0f; the trunk should stop them below y 136" % y
	return ""


func _open_park() -> Node2D:
	var park := (load(PARK_SCENE) as PackedScene).instantiate() as Node2D
	add_child(park)
	await _wait_physics(2)
	return park


# The park as a place to try guests of the test's own in. From step 34 the
# park is the party board, with its Die: its script plays the turns with
# guests it makes for the seats, and would walk them round the board after a
# test took them away. So from then on the park is opened without its
# script, and is only its ground, hedges, camera and menus.
func _open_playground() -> Node2D:
	var park := (load(PARK_SCENE) as PackedScene).instantiate() as Node2D
	if park.has_node("Die"):
		park.set_script(null)
	add_child(park)
	await _wait_physics(2)
	return park


# The park's guests are replaced by one guest of our own, at `at`, so the
# test knows where it starts whatever later steps put in the park.
func _test_guest(park: Node, at: Vector2) -> Node2D:
	var guests := park.get_node("Guests")
	for child in guests.get_children():
		guests.remove_child(child)
		child.queue_free()
	var guest := (load(GUEST_SCENE) as PackedScene).instantiate() as Node2D
	guest.position = at
	guests.add_child(guest)
	return guest


# The animation each of the doll's layers plays, bottom to top.
func _layer_animations(character: Node) -> Array[String]:
	var out: Array[String] = []
	for layer in character.get_node("Doll").get_children():
		# From step 11 a layer with nothing to wear, such as a person's
		# tail, plays nothing.
		if layer is AnimatedSprite2D and (layer as AnimatedSprite2D).sprite_frames != null:
			out.append(String((layer as AnimatedSprite2D).animation))
	return out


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


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Step 6: title, pause and the park ------------------------------------------

# Step 10 puts the join screen between New Game and the park.
const JOIN_SCENE := "res://scenes/join.tscn"


func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	var title := scene.instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != PARK_SCENE and game_scene != JOIN_SCENE:
		return "Title's Game Scene is '%s', expected %s (or from step 10 %s)" % [game_scene, PARK_SCENE, JOIN_SCENE]
	return ""


# New Game, Slot 1, then Done on the keyboard with no name: the game opens.
func test_s06_new_game_opens_the_park() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await get_tree().process_frame
	(_title_button(title, "NewGame") as Button).pressed.emit()
	await get_tree().process_frame
	(title.get_node("SlotPicker/Panel/Menu/Slot1") as Button).pressed.emit()
	await get_tree().create_timer(0.3).timeout
	var asked := (title.get_node("SlotPicker/Keyboard") as CanvasItem).visible
	await _press(&"text_done")
	await get_tree().create_timer(0.6).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(title):
		_close(title)
	if not asked:
		return "New Game > Slot 1 should open the keyboard to name the save"
	if opened != PARK_SCENE and opened != JOIN_SCENE:
		return "Done on the keyboard opened %s, expected %s" % [opened, PARK_SCENE]
	return ""


func test_s06_park_has_music_pause_and_end() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate()
	var music := park.get_node_or_null("Music") as AudioStreamPlayer
	var pause := park.get_node_or_null("PauseMenu") as CanvasLayer
	var end := park.get_node_or_null("EndScreen") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay \
			or music.stream.resource_path != "res://assets/audio/music_board.wav":
		err = "the Park needs a Music player that autoplays music_board.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "the Park needs the shell's pause menu, named PauseMenu"
	elif end == null or end.scene_file_path != "res://shell/end_screen.tscn":
		err = "the Park needs the shell's end screen, named EndScreen"
	park.free()
	return err


# pause stops the guest mid-walk; pause again lets them go on.
func test_s06_pause_stops_the_guest() -> Variant:
	var park := await _open_playground()
	var guest := _test_guest(park, Vector2(320, 64))
	await _wait_physics(2)
	Input.action_press(&"move_left")
	await _wait_physics(5)
	await _press(&"pause")
	var paused := get_tree().paused
	var menu_open := (park.get_node("PauseMenu") as CanvasLayer).visible
	var at := guest.position
	await get_tree().create_timer(0.3).timeout
	var moved_paused := guest.position.distance_to(at)
	await _press(&"pause")
	var resumed := not get_tree().paused
	await _wait_physics(10)
	var moved_after := guest.position.distance_to(at)
	Input.action_release(&"move_left")
	get_tree().paused = false
	_close(park)
	if not paused or not menu_open:
		return "pause should pause the game and open the pause menu"
	if moved_paused > 0.001:
		return "the guest moved %.2f px while paused" % moved_paused
	if not resumed or moved_after < 5.0:
		return "pause again should close the menu and let the guest walk on"
	return ""


# Save in the pause menu puts up the saving icon, spinning the game's own
# spinner, and writes the slot.
func test_s06_save_shows_the_spinner() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	var path: String = saves.call(&"slot_path", 1)
	for file in [path, path + ".bak"]:
		DirAccess.remove_absolute(file)
	var park := await _open_park()
	await _press(&"pause")
	(park.get_node("PauseMenu/Dim/Panel/Menu/Save") as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var icon := saves.get_node_or_null("SavingIcon") as CanvasLayer
	var spin := icon.get_node_or_null("Panel/Row/Spinner/Spin") as AnimatedSprite2D if icon else null
	var shown := icon != null and icon.visible
	var spinning := spin != null and spin.is_playing() and spin.sprite_frames != null \
			and spin.sprite_frames.resource_path == "res://assets/ui/autosave.tres"
	# autosaved carries one value, the error, which the await gives back.
	var error: Variant = await Signal(saves, &"autosaved")
	var written := FileAccess.file_exists(path)
	get_tree().paused = false
	_close(park)
	# Back at the title, Continue can be chosen: slot 1 has a save.
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	add_child(title)
	await get_tree().process_frame
	var can_continue := not (_title_button(title, "Continue") as Button).disabled
	_close(title)
	for file in [path, path + ".bak"]:
		DirAccess.remove_absolute(file)
	if not shown:
		return "Save should put up the saving icon"
	if not spinning:
		return "the saving icon should spin assets/ui/autosave.tres, the game's own spinner"
	if error != OK or not written:
		return "Save should write slot 1 (got error %s)" % error
	if not can_continue:
		return "after a save, the title's Continue should be enabled"
	return ""


# Step 40 lists the game's achievements; until then the list is empty and
# the title hides its Achievements button.
func test_s06_s39_no_achievements_yet() -> Variant:
	var list: Array = get_tree().root.get_node("Achievements").get(&"LIST")
	if not list.is_empty():
		return "Achievements.LIST should be empty until step 40, not %d long" % list.size()
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	add_child(title)
	await get_tree().process_frame
	var shown := (_title_button(title, "Achievements") as Button).visible
	_close(title)
	return "" if not shown else "the title should hide Achievements while the list is empty"


# Step 7: save data for this game -----------------------------------------

# Party and Records are autoloads after the shell's own, and Achievements
# stays the last.
func test_s07_party_and_records_autoloads() -> Variant:
	var names: Array[String] = []
	for setting in ProjectSettings.get_property_list():
		var key: String = setting["name"]
		if key.begins_with("autoload/"):
			names.append(key.trim_prefix("autoload/"))
	for wanted: String in ["Party", "Records"]:
		var path := _autoload_path(wanted)
		if path != "res://scripts/%s.gd" % wanted.to_lower():
			return "%s should be an autoload of res://scripts/%s.gd, not '%s'" % [
					wanted, wanted.to_lower(), path]
		if names.find(wanted) < names.find("Saves"):
			return "%s should come after Saves in the autoload list" % wanted
	if names.back() != "Achievements":
		return "Achievements should be the last autoload, not %s" % names.back()
	return ""


# A new party: version 1, turn 1, seed 0 and four CPU seats in colours 0 to
# 3, with no character, coins or trophies, on the start space.
func test_s07_new_party() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var party := get_tree().root.get_node("Party")
	saves.call(&"new_run", 1)
	if saves.get(&"version") != 1:
		return "the save format's version should be 1, not %s" % saves.get(&"version")
	if party.call(&"turn") != 1 or party.call(&"party_seed") != 0:
		return "a new party should be on turn 1 with seed 0"
	var seats: Array = (saves.get(&"state") as Dictionary).get("seats", [])
	if party.get(&"SEATS") != 4 or seats.size() != 4:
		return "a party should have 4 seats, not %d" % seats.size()
	for n in 4:
		if not party.call(&"is_cpu", n) or party.call(&"colour", n) != n \
				or party.call(&"character", n) != "" or party.call(&"coins", n) != 0 \
				or party.call(&"trophies", n) != 0 or party.call(&"space", n) != 0:
			return "seat %d should start a CPU in colour %d, with nothing won, on space 0" % [n, n]
	return ""


func test_s07_coins_and_trophies_never_below_none() -> Variant:
	var party := get_tree().root.get_node("Party")
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	party.call(&"add_coins", 2, 5)
	party.call(&"add_trophies", 2, 1)
	var after_adding: Array = [party.call(&"coins", 2), party.call(&"trophies", 2)]
	party.call(&"add_coins", 2, -9)
	party.call(&"add_trophies", 2, -3)
	var after_taking: Array = [party.call(&"coins", 2), party.call(&"trophies", 2)]
	if after_adding != [5, 1]:
		return "adding 5 coins and a trophy to seat 2 gave %s" % [after_adding]
	if after_taking != [0, 0]:
		return "taking more than seat 2 has should leave none, not %s" % [after_taking]
	if party.call(&"coins", 1) != 0:
		return "seat 2's coins went to seat 1 too"
	return ""


# A save holds the version and every seat; loading it brings the coins and
# trophies back as whole numbers, and a new party in the slot starts afresh.
func test_s07_save_and_load_keep_the_party() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var party := get_tree().root.get_node("Party")
	saves.call(&"new_run", 2)
	party.call(&"add_coins", 1, 7)
	party.call(&"add_trophies", 3, 2)
	if saves.call(&"save_run") != OK:
		return "slot 2 could not be saved"
	var json: Variant = JSON.parse_string(FileAccess.get_file_as_string(saves.call(&"slot_path", 2)))
	saves.call(&"new_run", 2)
	var fresh: int = party.call(&"coins", 1)
	if not saves.call(&"load_run", 2):
		return "slot 2 did not load"
	var coins: Variant = party.call(&"coins", 1)
	var trophies: Variant = party.call(&"trophies", 3)
	if json is not Dictionary or json.get("version") != 1.0 \
			or (json.get("state", {}) as Dictionary).get("seats", []).size() != 4:
		return "slot_2.json should hold \"version\": 1 and four seats"
	if fresh != 0:
		return "a new party should start with no coins, not %d" % fresh
	if coins is not int or coins != 7 or trophies is not int or trophies != 2:
		return "after loading, seat 1 should have 7 coins and seat 3 2 trophies, not %s and %s" % [coins, trophies]
	return ""


# The records live in records.cfg, not in a slot: New Game and a saved-over
# slot leave them, and they read back from the file.
func test_s07_records_apart_from_the_slots() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var records := get_tree().root.get_node("Records")
	var script := load("res://scripts/records.gd") as Script
	var fresh: Node = script.new()
	var default_path: Variant = fresh.get(&"path")
	fresh.free()
	if default_path != "user://records.cfg":
		return "the records should be kept in user://records.cfg, not %s" % default_path
	var firsts: Array = [records.call(&"offer", &"coin_grab", 12), records.call(&"offer", &"coin_grab", 10),
			records.call(&"offer", &"coin_grab", 15)]
	records.call(&"add_party_won")
	saves.call(&"new_run", 1)
	saves.call(&"save_run")
	var file: String = records.get(&"path")
	var in_slot := FileAccess.get_file_as_string(saves.call(&"slot_path", 1)).contains("coin_grab")
	records.call(&"reset")
	records.call(&"load_file")
	if firsts != [true, false, true]:
		return "offer() of 12, 10 then 15 should give true, false, true, not %s" % [firsts]
	if not FileAccess.file_exists(file) or in_slot:
		return "the records should be in their own file, not in the slot"
	if records.call(&"best", &"coin_grab") != 15 or records.call(&"parties_won") != 1:
		return "records.cfg should give back a best of 15 and 1 party won"
	if records.call(&"best", &"quick_draw") != 0:
		return "a minigame with no record should have a best of 0"
	return ""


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


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
