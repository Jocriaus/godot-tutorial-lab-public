# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 8): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
const NEW_RUN_SCENE := "res://scenes/new_run.tscn"
const TITLE_SCENE := "res://shell/title.tscn"


# Step 1: create your project ---------------------------------------------

func test_s01_renderer_is_compatibility() -> Variant:
	var method: String = ProjectSettings.get_setting("rendering/renderer/rendering_method", "")
	return "" if method == "gl_compatibility" else "renderer is '%s'" % method


func test_s01_physics_engine_is_jolt() -> Variant:
	var engine: String = ProjectSettings.get_setting("physics/3d/physics_engine", "")
	return "" if engine == "Jolt Physics" else "Physics > 3D > Physics Engine is '%s', expected Jolt Physics" % engine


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


# Left at its default, the editor re-imports a picture it sees on a 3D object
# as VRAM Compressed, which smears pixel art. The default for new imports
# turns that off.
func test_s01_textures_stay_lossless_in_3d() -> Variant:
	var defaults: Variant = ProjectSettings.get_setting("importer_defaults/texture", {})
	if not (defaults is Dictionary) or (defaults as Dictionary).get("detect_3d/compress_to", 1) != 0:
		return "Import Defaults > Texture2D > Detect 3D > Compress To should be Disabled (and saved)"
	return ""


func test_s01_dungeon_scene_is_node3d() -> Variant:
	var scene := load(DUNGEON_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % DUNGEON_SCENE
	var dungeon := scene.instantiate()
	var script := dungeon.get_script() as Script
	var err := ""
	if not (dungeon is Node3D) or dungeon.name != &"Dungeon":
		err = "the scene's root is %s '%s', expected a Node3D named Dungeon" % [dungeon.get_class(), dungeon.name]
	elif script == null or not script.can_instantiate():
		err = "Dungeon has no working script (res://scripts/dungeon.gd)"
	dungeon.free()
	return err


# Step 7 makes the title screen the main scene, so this holds for steps 1 to 6.
func test_s01_s06_main_scene_is_the_dungeon() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != DUNGEON_SCENE:
		return "main scene is '%s', expected %s" % [main, DUNGEON_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/block_floor_a_cellars.tres",
	"res://assets/art/block_wall_ember.tres",
	"res://assets/art/dungeon_props.png",
	"res://assets/art/dungeon_shadows.png",
	"res://assets/art/prop_torch.tres",
	"res://assets/art/mob_blob.tres",
	"res://assets/art/boss_warden.tres",
	"res://assets/art/fx_slash.tres",
	"res://assets/audio/music_dungeon.wav",
	"res://assets/audio/music_boss.wav",
	"res://assets/audio/sfx_swing_1.wav",
	"res://assets/audio/sfx_key.wav",
	"res://assets/audio/sfx_delete.wav",
	"res://assets/audio/sfx_achievement.wav",
	"res://assets/audio/ui_confirm.wav",
	"res://assets/ui/ui_kit.tres",
	"res://assets/ui/title_logo.png",
	"res://assets/ui/prompt_glyphs.png",
	"res://assets/ui/prompt_glyphs_brands.png",
	"res://assets/ui/ui_focus.png",
	"res://assets/ui/hud_icons.png",
	"res://assets/ui/autosave.tres",
	"res://shell/title.tscn",
	"res://shell/pause_menu.tscn",
	"res://shell/keyboard.tscn",
	"res://shell/saving_icon.tscn",
	"res://shell/achievements.gd",
	"res://shell/saves.gd",
]
const AUTOLOADS: Dictionary[String, String] = {
	"Settings": "res://shell/settings.gd",
	"Prompts": "res://shell/prompts.gd",
	"Toast": "res://shell/toast.tscn",
	"Saves": "res://shell/saves.gd",
	"FocusCursor": "res://shell/focus_cursor.tscn",
	"Achievements": "res://shell/achievements.gd",
}
## Each paper doll's SpriteFrames, one per layer item, and its animations.
const DOLLS: Dictionary[String, Array] = {
	"hero": [
		["0bas_body_v01", "0bas_body_v02", "1out_tunc_v01", "1out_tunc_v02", "4har_crop_v01",
			"4har_tail_v01", "5hat_helm_v01", "6tla_swrd_v01"],
		["idle", "walk", "attack_1", "attack_2", "attack_3", "dodge", "hurt", "down"],
	],
	"archer": [
		["0bas_skel_v01", "1out_hood_v01", "6tla_bow_v01"],
		["idle", "walk", "aim", "shoot", "hurt", "fall"],
	],
}
const FACINGS: PackedStringArray = ["down", "up", "right", "left"]
const FLOORS: PackedStringArray = ["cellars", "flooded", "ember"]
const BLOCKS: PackedStringArray = [
	"floor_a", "floor_b", "floor_c", "floor_cracked", "wall", "wall_b", "pillar", "pillar_lo",
	"pillar_hi", "door_frame_l", "door_frame_r", "stairs", "water",
]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# Every item of a doll holds every page: the same animations with the same
# frame counts, so any outfit, hair or tool plays any animation.
func test_s02_doll_sprite_frames() -> Variant:
	for doll: String in DOLLS:
		var counts := {}
		for item: String in DOLLS[doll][0]:
			var path := "res://assets/art/char_%s_%s.tres" % [doll, item]
			var frames := load(path) as SpriteFrames
			if frames == null:
				return "%s is not a SpriteFrames" % path
			for action: String in DOLLS[doll][1]:
				for facing in FACINGS:
					var animation := StringName("%s_%s" % [action, facing])
					if not frames.has_animation(animation):
						return "%s has no %s animation" % [path, animation]
					var count := frames.get_frame_count(animation)
					if counts.has(animation) and counts[animation] != count:
						return "%s's %s has %d frames, the other items %d" % [path, animation, count, counts[animation]]
					counts[animation] = count
	return ""


# A material for every block in every floor's colours, sharp at any distance.
func test_s02_block_materials_are_nearest() -> Variant:
	for floor_name in FLOORS:
		for block in BLOCKS:
			var path := "res://assets/art/block_%s_%s.tres" % [block, floor_name]
			var material := load(path) as StandardMaterial3D
			if material == null:
				return "%s is not a StandardMaterial3D" % path
			if material.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
				return "%s should use Nearest filtering" % path
			if material.albedo_texture == null:
				return "%s has no texture" % path
	return ""


# Every picture imported after step 1's import default: lossless, and kept
# lossless when the editor sees it in 3D.
func test_s02_pictures_import_lossless() -> Variant:
	var pictures := 0
	for folder in ["res://assets/art", "res://assets/ui"]:
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() != "png":
				continue
			var config := ConfigFile.new()
			if config.load("%s/%s.import" % [folder, file]) != OK:
				return "%s/%s has not been imported" % [folder, file]
			# The font's page is read by its .fnt, not imported on its own.
			if config.get_value("remap", "importer", "") == "skip":
				continue
			pictures += 1
			if config.get_value("params", "compress/mode", -1) != 0:
				return "%s's Compress Mode should be Lossless: select it, set it in the Import dock and Reimport" % file
			if config.get_value("params", "detect_3d/compress_to", -1) != 0:
				return "%s was imported before step 1's import default: select the pictures in assets/, set Detect 3D > Compress To to Disabled in the Import dock and Reimport" % file
	return "" if pictures > 0 else "no pictures in assets/art or assets/ui"


func test_s02_music_loops_forward() -> Variant:
	for song: String in ["music_dungeon", "music_boss"]:
		var music := load("res://assets/audio/%s.wav" % song) as AudioStreamWAV
		if music == null:
			return "%s.wav is missing" % song
		if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
			return "%s.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % [song, music.loop_mode]
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_key", "sfx_swing_1", "sfx_roar"]:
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


# The focus hand points at the title's first button, and the Achievements
# button stays hidden while the game has no achievements.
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
	var achievements := title.get_node("Menu/Achievements") as Button
	var list: Array = get_tree().root.get_node("Achievements").get(&"LIST")
	var err := ""
	if not new_game.has_focus():
		err = "New Game should have the focus when the title opens"
	elif hand == null or not hand.visible:
		err = "the focus hand should show beside New Game"
	elif list.is_empty() and achievements.visible:
		err = "the Achievements button should be hidden while Achievements.LIST is empty"
	title.free()
	return err


# Step 3: actions in the Input Map ----------------------------------------

## Each action's keys (physical key codes) and controller buttons.
const BINDINGS: Dictionary[StringName, Array] = {
	&"move_left": [[KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT]],
	&"move_right": [[KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT]],
	&"move_up": [[KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP]],
	&"move_down": [[KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN]],
	&"attack": [[KEY_J, KEY_SPACE], [JOY_BUTTON_X]],
	&"dodge": [[KEY_K, KEY_SHIFT], [JOY_BUTTON_A]],
	&"interact": [[KEY_E], [JOY_BUTTON_B]],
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
	"Move left", "Move right", "Move up", "Move down", "Attack", "Dodge", "Interact", "Pause",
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


# Step 4: blocks and a MeshLibrary ----------------------------------------

const BLOCKS_SCENE := "res://scenes/blocks.tscn"
const LIBRARY := "res://scenes/block_library.tres"


# Each block is a 1 m box with its Cellars material and a 1 m collision box;
# the water's box sits a block higher, as an invisible wall.
func test_s04_blocks_scene() -> Variant:
	var scene := load(BLOCKS_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % BLOCKS_SCENE
	var blocks := scene.instantiate()
	var err := ""
	for block in BLOCKS:
		var mesh_instance := blocks.get_node_or_null(NodePath(block)) as MeshInstance3D
		if mesh_instance == null:
			err = "Blocks has no MeshInstance3D named %s" % block
			break
		var box := mesh_instance.mesh as BoxMesh
		var material := mesh_instance.get_surface_override_material(0)
		var want := "res://assets/art/block_%s_cellars.tres" % block
		var shape_node := mesh_instance.get_node_or_null("StaticBody3D/CollisionShape3D") as CollisionShape3D
		var shape := shape_node.shape as BoxShape3D if shape_node else null
		var lift := 1.0 if block == "water" else 0.0
		if box == null or box.size != Vector3.ONE:
			err = "%s's Mesh should be a BoxMesh of 1 x 1 x 1" % block
		elif material == null or material.resource_path != want:
			err = "%s's Surface Material Override 0 should be %s" % [block, want]
		elif shape == null or shape.size != Vector3.ONE:
			err = "%s needs a StaticBody3D with a CollisionShape3D holding a 1 x 1 x 1 BoxShape3D" % block
		elif not shape_node.position.is_equal_approx(Vector3(0, lift, 0)):
			err = "%s's CollisionShape3D should be at (0, %d, 0), it is at %s" % [block, lift, shape_node.position]
		if err != "":
			break
	blocks.free()
	return err


func test_s04_mesh_library_has_every_block() -> Variant:
	var library := load(LIBRARY) as MeshLibrary
	if library == null:
		return "%s is missing: open blocks.tscn and use Scene > Export As > MeshLibrary" % LIBRARY
	for block in BLOCKS:
		var id := library.find_item_by_name(block)
		if id < 0:
			return "the MeshLibrary has no %s item: export blocks.tscn again" % block
		var mesh := library.get_item_mesh(id)
		var material := mesh.surface_get_material(0) if mesh else null
		if material == null or not material.resource_path.ends_with("block_%s_cellars.tres" % block):
			return "the %s item has no Cellars material: set Surface Material Override 0, then export again" % block
		var shapes := library.get_item_shapes(id)
		if shapes.size() != 2 or not shapes[0] is BoxShape3D:
			return "the %s item has no collision box" % block
		var lift := 1.0 if block == "water" else 0.0
		if not is_equal_approx((shapes[1] as Transform3D).origin.y, lift):
			return "the %s item's collision box should be %d m up" % [block, lift]
		if not library.get_item_mesh_transform(id).is_equal_approx(Transform3D.IDENTITY):
			return "the %s item is moved off its cell's centre: leave Apply MeshInstance Transforms off" % block
	return ""


# Step 5: a room and the HD-2D camera -------------------------------------

const ROOM_SCENE := "res://scenes/room.tscn"
## The first room's size in cells, walls included, and its doorway's column.
const ROOM_SIZE := Vector2i(13, 9)
const DOORWAY_X := 6


func test_s05_room_is_a_gridmap_of_blocks() -> Variant:
	var scene := load(ROOM_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % ROOM_SCENE
	var room := scene.instantiate()
	var grid := room.get_node_or_null("Blocks") as GridMap
	var err := ""
	if not room is Node3D or room.name != &"Room":
		err = "room.tscn's root should be a Node3D named Room"
	elif grid == null:
		err = "Room needs a GridMap child named Blocks"
	elif grid.mesh_library == null or grid.mesh_library.resource_path != LIBRARY:
		err = "Blocks' Mesh Library should be %s" % LIBRARY
	elif grid.cell_size != Vector3.ONE:
		err = "Blocks' Cell > Size should be 1 x 1 x 1 (it is %s): one block a metre" % grid.cell_size
	room.free()
	return err


# Floor on level -1 under every cell; walls three high on the north, two on
# the sides and one on the south, so no wall hides the hero from the camera.
# (Step 22 opens a doorway in the middle of each side, so the side walls are
# measured at z 2.)
func test_s05_room_floor_and_walls() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	var grid := room.get_node("Blocks") as GridMap
	var err := ""
	for x in ROOM_SIZE.x:
		for z in ROOM_SIZE.y:
			if grid.get_cell_item(Vector3i(x, -1, z)) == GridMap.INVALID_CELL_ITEM:
				err = "there is no floor at cell (%d, -1, %d)" % [x, z]
	var heights: Dictionary[String, Array] = {
		"north": [Vector3i(2, 0, 0), 3], "west": [Vector3i(0, 0, 2), 2],
		"east": [Vector3i(ROOM_SIZE.x - 1, 0, 2), 2], "south": [Vector3i(4, 0, ROOM_SIZE.y - 1), 1],
	}
	for side in heights:
		if err != "":
			break
		var cell: Vector3i = heights[side][0]
		var high: int = heights[side][1]
		for y in high + 1:
			var filled := grid.get_cell_item(cell + Vector3i(0, y, 0)) != GridMap.INVALID_CELL_ITEM
			if filled != (y < high):
				err = "the %s wall should be %d block%s high (look at cell %s)" % [
						side, high, "" if high == 1 else "s", cell + Vector3i(0, y, 0)]
				break
	if err == "" and grid.get_cell_item(Vector3i(DOORWAY_X, 0, 0)) != GridMap.INVALID_CELL_ITEM:
		err = "the north doorway at cell (%d, 0, 0) should be open" % DOORWAY_X
	room.free()
	return err


func test_s05_dungeon_holds_room_camera_and_light() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var camera := dungeon.get_node_or_null("Camera") as Camera3D
	var err := ""
	if not dungeon.get_node_or_null("Room") is Node3D:
		err = "Dungeon needs an instance of room.tscn named Room"
	elif camera == null:
		err = "Dungeon needs a Camera3D named Camera"
	elif not dungeon.get_node_or_null("Environment") is WorldEnvironment:
		err = "Dungeon needs a WorldEnvironment named Environment"
	elif not dungeon.get_node_or_null("Moon") is DirectionalLight3D:
		err = "Dungeon needs a DirectionalLight3D named Moon"
	dungeon.free()
	return err


# The HD-2D camera: 30 degrees down, 30 m back from what it looks at, a
# narrow 20 degree lens, never turned.
func test_s05_camera_looks_down_30_degrees() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var camera := dungeon.get_node("Camera") as Camera3D
	var err := ""
	var rotation := camera.rotation_degrees
	if not rotation.is_equal_approx(Vector3(-30, 0, 0)):
		err = "Camera's Rotation should be (-30, 0, 0), it is %s" % rotation
	elif not is_equal_approx(camera.fov, 20.0):
		err = "Camera's Fov should be 20, it is %.1f" % camera.fov
	else:
		# 30 m along the camera's back, from the middle of the room's floor.
		var looks_at := camera.position - camera.transform.basis.z * 30.0
		var middle := Vector3(ROOM_SIZE.x / 2.0, 0, ROOM_SIZE.y / 2.0)
		if looks_at.distance_to(middle) > 0.05:
			err = "Camera should look at the room's middle %s from 30 m: it looks at %s" % [middle, looks_at]
	dungeon.free()
	return err


# The 3D is drawn at the menus' own pixel size and scaled up with Nearest.
func test_s05_3d_drawn_at_the_menus_pixel_size() -> Variant:
	var mode: int = ProjectSettings.get_setting("rendering/scaling_3d/mode", 0)
	if mode != Viewport.SCALING_3D_MODE_NEAREST:
		return "Rendering > Scaling 3D > Mode should be Nearest"
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	add_child(dungeon)
	await get_tree().process_frame
	var factor := get_window().get_stretch_transform().x.x
	var scale := get_viewport().scaling_3d_scale
	var err := ""
	if get_viewport().scaling_3d_mode != Viewport.SCALING_3D_MODE_NEAREST:
		err = "the game's 3D scaling isn't Nearest"
	elif not is_equal_approx(scale * factor, 1.0):
		err = "the 3D scale is %.3f in a window scaled %.0f times: it should be 1/%.0f" % [scale, factor, factor]
	dungeon.queue_free()
	await get_tree().process_frame
	return err


# Step 6: the hero as billboards -------------------------------------------

const HERO_SCENE := "res://scenes/hero.tscn"
## The hero's layers, bottom to top, and the SpriteFrames each shows.
const HERO_LAYERS: Dictionary[String, String] = {
	"Body": "char_hero_0bas_body_v01",
	"Outfit": "char_hero_1out_tunc_v01",
	"Hair": "char_hero_4har_crop_v01",
	"Helm": "char_hero_5hat_helm_v01",
	"Sword": "char_hero_6tla_swrd_v01",
}
## Where the hero starts in the dungeon: on the floor, below the room's middle.
const HERO_START := Vector3(6.5, 0, 5.5)


func test_s06_hero_scene() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var err := _check_hero(hero)
	hero.free()
	return err


func _check_hero(hero: Node) -> String:
	if not (hero is CharacterBody3D) or hero.name != &"Hero":
		return "hero.tscn's root is %s '%s', expected a CharacterBody3D named Hero" % [hero.get_class(), hero.name]
	var body := hero as CharacterBody3D
	if body.collision_layer != 2 or body.collision_mask != 1:
		return "the Hero should be on layer 2 (heroes) only, and collide with layer 1 (world) only"
	var shape := hero.get_node_or_null("Shape") as CollisionShape3D
	if shape == null or not (shape.shape is CapsuleShape3D) or absf(shape.position.y - 0.8) > 0.01:
		return "Hero needs a CollisionShape3D named Shape: a CapsuleShape3D at (0, 0.8, 0)"
	var capsule := shape.shape as CapsuleShape3D
	if not is_equal_approx(capsule.radius, 0.3) or not is_equal_approx(capsule.height, 1.6):
		return "the Hero's capsule should have Radius 0.3 and Height 1.6"
	var shadow := hero.get_node_or_null("Shadow") as Sprite3D
	if shadow == null or shadow.texture == null or shadow.texture.resource_path != "res://assets/art/dungeon_shadows.png" \
			or not shadow.region_enabled or shadow.region_rect != Rect2(64, 48, 64, 48) \
			or absf(shadow.rotation_degrees.x + 90.0) > 0.5:
		return "Hero needs a Sprite3D named Shadow: dungeon_shadows.png, Region (64, 48, 64, 48), turned −90° about X to lie flat"
	if not is_equal_approx(shadow.pixel_size, 0.0625) or shadow.modulate.a > 0.9 \
			or shadow.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		return "the Shadow needs Pixel Size 0.0625, a see-through Modulate (alpha 0.6) and Cast Shadow Off"
	var doll := hero.get_node_or_null("Doll") as Node3D
	if doll == null or doll.get_script() == null or (doll.get_script() as Script).resource_path != "res://scripts/doll.gd":
		return "Hero needs a Node3D named Doll with scripts/doll.gd"
	if absf(doll.scale.y - 1.155) > 0.01 or not is_equal_approx(doll.scale.x, 1.0):
		return "the Doll's Scale should be (1, 1.155, 1), so the camera looking down sees the figure at its true height"
	var last := -1.0
	for layer_name in HERO_LAYERS:
		var layer := doll.get_node_or_null(layer_name) as AnimatedSprite3D
		if layer == null:
			return "Doll needs an AnimatedSprite3D named %s" % layer_name
		var want := "res://assets/art/%s.tres" % HERO_LAYERS[layer_name]
		if layer.sprite_frames == null or layer.sprite_frames.resource_path != want:
			return "%s's Sprite Frames should be %s" % [layer_name, want.get_file()]
		if layer.billboard != BaseMaterial3D.BILLBOARD_FIXED_Y or not is_equal_approx(layer.pixel_size, 0.0625):
			return "%s needs Billboard Y-Billboard and Pixel Size 0.0625 (16 pixels a metre)" % layer_name
		if layer.offset != Vector2(0, 11) or layer.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
			return "%s needs Offset (0, 11), so the feet stand on the floor, and Texture Filter Nearest" % layer_name
		if not layer.shaded or layer.alpha_cut != SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS:
			return "%s needs Shaded on and Alpha Cut Opaque Pre-Pass" % layer_name
		if layer.sorting_offset <= last:
			return "%s's Sorting Offset must be above the layer below it" % layer_name
		if layer.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			return "%s's Cast Shadow should be Off: a flat picture casts a thin, tilted shadow" % layer_name
		last = layer.sorting_offset
	return ""


func test_s06_physics_layer_names() -> Variant:
	for pair: Array in [[1, "world"], [2, "heroes"]]:
		var setting := "layer_names/3d_physics/layer_%d" % pair[0]
		if ProjectSettings.get_setting(setting, "") != pair[1]:
			return "3D physics layer %d must be named %s (Project Settings > Layer Names > 3D Physics)" % pair
	return ""


# The facing row for each way of walking, seen by a camera looking north (−Z)
# and by one turned to look west (−X).
func test_s06_facing_from_the_camera() -> Variant:
	var doll := (load("res://scripts/doll.gd") as GDScript).new() as Node3D
	var north := Basis()
	var west := Basis(Vector3.UP, deg_to_rad(90.0))
	var cases: Array = [
		[Vector3.FORWARD, north, "up"], [Vector3.BACK, north, "down"],
		[Vector3.RIGHT, north, "right"], [Vector3.LEFT, north, "left"],
		[Vector3(1, 0, -1), north, "right"], [Vector3(-1, 0, 1), north, "left"],
		[Vector3.FORWARD, west, "right"], [Vector3.LEFT, west, "up"],
	]
	var err := ""
	for case: Array in cases:
		var got: String = doll.call(&"facing_for", case[0], case[1])
		if got != case[2]:
			err = "heading %s with the camera's basis %s shows %s, expected %s" % [case[0], case[1], got, case[2]]
			break
	doll.free()
	return err


func test_s06_dungeon_has_the_hero() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var hero := dungeon.get_node_or_null("Hero") as Node3D
	var err := ""
	if hero == null or hero.scene_file_path != HERO_SCENE:
		err = "the Dungeon needs an instance of hero.tscn named Hero"
	elif not hero.position.is_equal_approx(HERO_START):
		err = "the Hero should start at %s, on the floor below the room's middle; it is at %s" % [HERO_START, hero.position]
	dungeon.free()
	return err


# Up and right together walk the diagonal at the same speed as one key, and
# the doll shows its side; up alone shows its back; standing still, idle.
func test_s06_hero_walks_eight_ways() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var start := hero.position
	var diagonal := await _hold([&"move_up", &"move_right"], 30, hero)
	var walked := hero.position - start
	start = hero.position
	var up := await _hold([&"move_up"], 30, hero)
	var walked_up := hero.position - start
	await _wait_physics(2)
	await get_tree().process_frame
	var standing := _layer_animations(hero)
	_close(dungeon)
	var expected := 1.5 / sqrt(2.0)
	if absf(walked.x - expected) > 0.1 or absf(walked.z + expected) > 0.1:
		return "half a second up and right moved the hero %s; at 3 m a second on the diagonal it should be about (%.2f, 0, %.2f)" % [walked, expected, -expected]
	if diagonal != _all("walk_right"):
		return "walking up and right, the layers play %s; a diagonal shows the side: walk_right" % [diagonal]
	if absf(walked_up.z + 1.5) > 0.1 or absf(walked_up.x) > 0.05:
		return "half a second up moved the hero %s; it should be about (0, 0, −1.5)" % walked_up
	if up != _all("walk_up"):
		return "walking up, the layers play %s; all five should play walk_up" % [up]
	if standing != _all("idle_up"):
		return "standing after walking up, the layers play %s; all five should play idle_up" % [standing]
	return ""


# The north wall's face is at z 1 and the capsule's radius 0.3, so walking
# up from between the pillars stops the hero at about z 1.3.
func test_s06_walls_stop_the_hero() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	hero.position = Vector3(4.5, 0, 5.5)
	await _wait_physics(10)
	await _hold([&"move_up"], 120)
	var at := hero.position
	_close(dungeon)
	if absf(at.z - 1.3) > 0.05 or absf(at.x - 4.5) > 0.05:
		return "walking into the north wall stopped the hero at %s; it should stop at about (4.5, 0, 1.3)" % at
	if absf(at.y) > 0.05:
		return "the hero should stand on the floor at y 0, not %.2f" % at.y
	return ""


# Opens the dungeon, from step 8 in a fresh run (unless `fresh` is false), so
# a spot another test saved doesn't move the hero.
func _open_dungeon(fresh := true) -> Node3D:
	var saves := get_tree().root.get_node("Saves")
	if fresh and get_tree().root.has_node("Game"):
		saves.call(&"new_run", 1)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _wait_physics(2)
	return dungeon


func _all(animation: String) -> Array[String]:
	var out: Array[String] = []
	for layer in HERO_LAYERS:
		out.append(animation)
	return out


# The animation each of the doll's layers plays, bottom to top.
func _layer_animations(character: Node) -> Array[String]:
	var out: Array[String] = []
	for layer in character.get_node("Doll").get_children():
		if layer is AnimatedSprite3D and (layer as AnimatedSprite3D).sprite_frames != null:
			out.append(String((layer as AnimatedSprite3D).animation))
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


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Step 7: title, pause and the dungeon --------------------------------------

func test_s07_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	var title := scene.instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != DUNGEON_SCENE and game_scene != NEW_RUN_SCENE:
		return "Title's Game Scene is '%s', expected %s (or from step 23 %s)" % [
				game_scene, DUNGEON_SCENE, NEW_RUN_SCENE]
	return ""


# New Game, Slot 1, then Done on the keyboard with no name: the dungeon opens.
func test_s07_new_game_opens_the_dungeon() -> Variant:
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
	# From step 23 the seed comes next: Done again picks one at random.
	if get_tree().current_scene != null and get_tree().current_scene.scene_file_path == NEW_RUN_SCENE:
		await _press(&"text_done")
		await get_tree().create_timer(0.3).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(title):
		_close(title)
	if not asked:
		return "New Game > Slot 1 should open the keyboard to name the save"
	return "" if opened == DUNGEON_SCENE else "Done on the keyboard opened %s, expected %s" % [opened, DUNGEON_SCENE]


func test_s07_dungeon_has_music_pause_and_end() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var music := dungeon.get_node_or_null("Music") as AudioStreamPlayer
	var pause := dungeon.get_node_or_null("PauseMenu") as CanvasLayer
	var end := dungeon.get_node_or_null("EndScreen") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay \
			or music.stream.resource_path != "res://assets/audio/music_dungeon.wav":
		err = "the Dungeon needs a Music player that autoplays music_dungeon.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "the Dungeon needs the shell's pause menu, named PauseMenu"
	elif end == null or end.scene_file_path != "res://shell/end_screen.tscn":
		err = "the Dungeon needs the shell's end screen, named EndScreen"
	dungeon.free()
	return err


# pause stops the hero mid-walk; pause again lets them go on.
func test_s07_pause_stops_the_hero() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	Input.action_press(&"move_left")
	await _wait_physics(5)
	await _press(&"pause")
	var paused := get_tree().paused
	var menu_open := (dungeon.get_node("PauseMenu") as CanvasLayer).visible
	var at := hero.position
	await get_tree().create_timer(0.3).timeout
	var moved_paused := hero.position.distance_to(at)
	await _press(&"pause")
	var resumed := not get_tree().paused
	await _wait_physics(10)
	var moved_after := hero.position.distance_to(at)
	Input.action_release(&"move_left")
	get_tree().paused = false
	_close(dungeon)
	if not paused or not menu_open:
		return "pause should pause the game and open the pause menu"
	if moved_paused > 0.001:
		return "the hero moved %.2f m while paused" % moved_paused
	if not resumed or moved_after < 0.3:
		return "pause again should close the menu and let the hero walk on"
	return ""


# Save in the pause menu puts up the saving icon, spinning the game's own
# ember, and writes the slot.
func test_s07_save_shows_the_spinner() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	var path: String = saves.call(&"slot_path", 1)
	for file in [path, path + ".bak"]:
		DirAccess.remove_absolute(file)
	var dungeon := await _open_dungeon()
	await _press(&"pause")
	(dungeon.get_node("PauseMenu/Dim/Panel/Menu/Save") as Button).pressed.emit()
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
	_close(dungeon)
	for file in [path, path + ".bak"]:
		DirAccess.remove_absolute(file)
	if not shown:
		return "Save should put up the saving icon"
	if not spinning:
		return "the saving icon should spin assets/ui/autosave.tres, the game's own spinner"
	if error != OK or not written:
		return "Save should write slot 1 (got error %s)" % error
	return ""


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


# Step 8: save data for this game -------------------------------------------

const TEST_SAVES := "user://test_saves"


func test_s08_game_autoload_sets_the_save_format() -> Variant:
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
	var expected := {"seed": 0, "floor": 1, "room": [2, 2], "hearts": 6, "coins": 0, "keys": 0,
			"spot": [], "heading": [0.0, 1.0]}
	var defaults: Dictionary = saves.get(&"defaults")
	for key: String in expected:
		if defaults.get(key) != expected[key]:
			return "a new run must start with %s = %s, not %s" % [key, expected[key], defaults.get(key)]
	return ""


# Hearts stay between none and three full; coins and keys never go below none.
func test_s08_hearts_coins_and_keys_stay_in_range() -> Variant:
	var game := _game()
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	game.call(&"add_hearts", -1)
	var half_gone: int = game.call(&"hearts")
	game.call(&"add_hearts", -10)
	var none: int = game.call(&"hearts")
	game.call(&"add_hearts", 99)
	var full: int = game.call(&"hearts")
	game.call(&"add_coins", 5)
	game.call(&"add_coins", -2)
	var coins: int = game.call(&"coins")
	game.call(&"add_keys", 1)
	game.call(&"add_keys", -3)
	var keys: int = game.call(&"keys")
	var got := [half_gone, none, full, coins, keys]
	if got != [5, 0, 6, 3, 0]:
		return "after -1, -10 and +99 half hearts, +5 and -2 coins, +1 and -3 keys: %s; expected [5, 0, 6, 3, 0]" % [got]
	return ""


func test_s08_run_saves_and_loads() -> Variant:
	var game := _game()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 2)
	var fresh := [game.call(&"run_seed"), game.call(&"floor_number"), game.call(&"room"),
			game.call(&"hearts"), game.call(&"has_spot")]
	game.call(&"add_hearts", -3)
	game.call(&"add_coins", 12)
	game.call(&"add_keys", 1)
	game.call(&"set_spot", Vector3(3.5, 0, 6.25), Vector3.LEFT)
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var loaded: bool = saves.call(&"load_run", 2)
	var back := [game.call(&"hearts"), game.call(&"coins"), game.call(&"keys"), game.call(&"spot"),
			game.call(&"heading")]
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if fresh != [0, 1, Vector2i(2, 2), 6, false]:
		return "a new run holds seed, floor, room, hearts, has_spot %s; expected [0, 1, (2, 2), 6, false]" % [fresh]
	if not loaded or back != [3, 12, 1, Vector3(3.5, 0, 6.25), Vector3.LEFT]:
		return "after load: loaded %s, hearts, coins, keys, spot, heading %s" % [loaded, back]
	if back[0] is not int or back[1] is not int:
		return "hearts() and coins() must return ints, even from a loaded save"
	return ""


func test_s08_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"coins": 7, "floor": 2, "room": [1, 3]}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"coins": 9}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var game := _game()
	var got := [game.call(&"coins"), game.call(&"floor_number"), game.call(&"room"), game.call(&"hearts"),
			game.call(&"has_spot")]
	var newer_loads: bool = saves.call(&"load_run", 3)
	if not old_loads or got != [7, 2, Vector2i(1, 3), 6, false]:
		return "a save with only coins, floor and room gave loaded %s and %s; expected true and [7, 2, (1, 3), 6, false]" % [old_loads, got]
	if newer_loads:
		return "a save from version 2 loaded, but this game writes version 1"
	return ""


func test_s08_broken_main_falls_back_to_bak() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	_game().call(&"add_coins", 4)
	saves.call(&"save_run")
	_game().call(&"add_coins", 6)
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path(TEST_SAVES + "/slot_1.json")
	var bak_exists := FileAccess.file_exists(path + ".bak")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var coins: int = _game().call(&"coins")
	if not bak_exists:
		return "the second save didn't keep the first as slot_1.json.bak"
	if not loaded or coins != 4:
		return "with slot_1.json broken, load gave %s with %d coins; expected the .bak (4)" % [loaded, coins]
	return ""


# Continue: the hero starts where the save says, facing the way they faced.
func test_s08_continue_puts_the_hero_back() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_write_json(TEST_SAVES + "/slot_2.json", {"version": 1,
			"state": {"spot": [2.5, 0.0, 6.5], "heading": [-1.0, 0.0]}})
	var loaded: bool = saves.call(&"load_run", 2)
	var dungeon := await _open_dungeon(false)
	await get_tree().process_frame
	var hero := dungeon.get_node("Hero") as Node3D
	var at := hero.position
	var facing: Variant = hero.get_node("Doll").get(&"facing")
	_close(dungeon)
	if not loaded:
		return "the test save didn't load"
	if at.distance_to(Vector3(2.5, 0, 6.5)) > 0.05 or facing != "left":
		return "Continue put the hero at %s facing %s, not at (2.5, 0, 6.5) facing left" % [at, facing]
	return ""


# Pause > Save records where the hero stands and the way they face.
func test_s08_pause_save_records_the_spot() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(10.5, 0, 6.5), Vector3.RIGHT)
	await _wait_physics(5)
	await _press(&"pause")
	(dungeon.get_node("PauseMenu/Dim/Panel/Menu/Save") as Button).pressed.emit()
	# The heading changes once the saving icon is gone, two seconds on.
	var heading_label := dungeon.get_node("PauseMenu/Dim/Panel/Menu/Heading") as Label
	for i in 300:
		if heading_label.text != "Paused":
			break
		await get_tree().process_frame
	var heading := heading_label.text
	get_tree().paused = false
	_close(dungeon)
	var state: Dictionary = _read_json(TEST_SAVES + "/slot_1.json").get("state", {})
	var spot: Array = state.get("spot", [])
	if heading != "Saved":
		return "Pause > Save should say Saved, not %s" % heading
	if spot.size() != 3 or Vector3(spot[0], spot[1], spot[2]).distance_to(Vector3(10.5, 0, 6.5)) > 0.05 \
			or state.get("heading") != [1.0, 0.0]:
		return "the save should hold the hero's spot (10.5, 0, 6.5) and heading [1, 0], not %s and %s" % [
				spot, state.get("heading")]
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
