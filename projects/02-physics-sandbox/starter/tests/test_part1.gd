# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const PLAY_SCENE := "res://scenes/play.tscn"
const TITLE_SCENE := "res://shell/title.tscn"


# Step 1: create your project ---------------------------------------------

func test_s01_renderer_is_compatibility() -> Variant:
	var method: String = ProjectSettings.get_setting("rendering/renderer/rendering_method", "")
	return "" if method == "gl_compatibility" else "renderer is '%s'" % method


# The 3D brief: the engine is named, never left on DEFAULT.
func test_s01_physics_engine_is_jolt() -> Variant:
	var engine: String = ProjectSettings.get_setting("physics/3d/physics_engine", "DEFAULT")
	return "" if engine == "Jolt Physics" else "3D physics engine is '%s', expected Jolt Physics" % engine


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


func test_s01_play_scene_is_node3d() -> Variant:
	var scene := load(PLAY_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % PLAY_SCENE
	var play := scene.instantiate()
	var script := play.get_script() as Script
	var err := ""
	if not (play is Node3D) or play.name != &"Play":
		err = "the scene's root is %s '%s', expected a Node3D named Play" % [play.get_class(), play.name]
	elif script == null or not script.can_instantiate():
		err = "Play has no working script (res://scripts/play.gd)"
	play.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_play() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != PLAY_SCENE:
		return "main scene is '%s', expected %s" % [main, PLAY_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/tex_crate.png",
	"res://assets/art/tex_crate.tres",
	"res://assets/art/tex_grass.tres",
	"res://assets/art/tex_brick.tres",
	"res://assets/art/tex_ball_stone.tres",
	"res://assets/audio/music_workshop.wav",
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


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# The starter's materials are what step 4 makes by hand: the texture, Nearest
# filtering, and triplanar mapping at one texture per metre.
func test_s02_materials_nearest_triplanar() -> Variant:
	var material := load("res://assets/art/tex_grass.tres") as StandardMaterial3D
	if material == null:
		return "tex_grass.tres is not a StandardMaterial3D"
	if material.albedo_texture == null or material.albedo_texture.resource_path != "res://assets/art/tex_grass.png":
		return "tex_grass.tres's albedo texture is not tex_grass.png"
	if material.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
		return "tex_grass.tres's texture filter is %d, expected Nearest" % material.texture_filter
	if not material.uv1_triplanar or material.uv1_scale != Vector3.ONE:
		return "tex_grass.tres must be triplanar at scale 1"
	return ""


func test_s02_music_loops_forward() -> Variant:
	var music := load("res://assets/audio/music_workshop.wav") as AudioStreamWAV
	if music == null:
		return "music_workshop.wav is missing"
	if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return "music_workshop.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % music.loop_mode
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_launch"]:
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
			or music.stream.resource_path != "res://assets/audio/music_workshop.wav":
		err = "Title > Music's Stream must be assets/audio/music_workshop.wav"
	elif music.bus != &"Music" or not music.autoplay:
		err = "Title > Music must autoplay on the Music bus"
	title.free()
	return err


# Step 3: actions in the Input Map ----------------------------------------

## Each action's keys (physical key codes) and controller buttons.
const BINDINGS: Dictionary[StringName, Array] = {
	&"move_left": [[KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT]],
	&"move_right": [[KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT]],
	&"aim_up": [[KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP]],
	&"aim_down": [[KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN]],
	&"fire": [[KEY_SPACE], [JOY_BUTTON_A]],
	&"next_ammo": [[KEY_E], [JOY_BUTTON_Y]],
	&"camera": [[KEY_C], [JOY_BUTTON_X]],
	&"pause": [[KEY_ESCAPE], [JOY_BUTTON_START]],
}
## The left stick's axis and direction for each action it drives.
const STICK: Dictionary[StringName, Array] = {
	&"move_left": [JOY_AXIS_LEFT_X, -1.0],
	&"move_right": [JOY_AXIS_LEFT_X, 1.0],
	&"aim_up": [JOY_AXIS_LEFT_Y, -1.0],
	&"aim_down": [JOY_AXIS_LEFT_Y, 1.0],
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


func test_s03_move_and_aim_deadzones() -> Variant:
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
	var want: Array[String] = ["Cart left", "Cart right", "Aim up", "Aim down", "Fire", "Next ball", "Camera", "Pause"]
	for label in want:
		if label not in names:
			return "Options > Controls doesn't list %s (it lists %s)" % [label, names]
	return ""


func _key_names(codes: Array[int]) -> String:
	var names := PackedStringArray()
	for code in codes:
		names.append(OS.get_keycode_string(code))
	return "[%s]" % ", ".join(names)


# Step 4: the workshop yard -----------------------------------------------

const YARD_SCENE := "res://scenes/yard.tscn"
const CRATE_SCENE := "res://scenes/crate.tscn"


func test_s04_yard_has_sky_sun_and_ground() -> Variant:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate()
	var environment := yard.find_children("*", "WorldEnvironment", false, false)
	var suns := yard.find_children("*", "DirectionalLight3D", false, false)
	var ground := yard.get_node_or_null("Ground") as StaticBody3D
	var err := ""
	if environment.is_empty() or (environment[0] as WorldEnvironment).environment == null \
			or (environment[0] as WorldEnvironment).environment.sky == null:
		err = "the yard needs a WorldEnvironment with a sky"
	elif suns.is_empty() or not (suns[0] as DirectionalLight3D).shadow_enabled:
		err = "the yard needs a DirectionalLight3D with Shadow on"
	elif ground == null or ground.find_children("*", "CollisionShape3D").is_empty():
		err = "the yard needs a StaticBody3D named Ground with a CollisionShape3D"
	elif not is_equal_approx(_top_of(ground), 0.0):
		err = "the ground's top is at y = %.2f, expected 0" % _top_of(ground)
	yard.free()
	return err


func test_s04_crate_is_a_1m_rigid_body() -> Variant:
	var crate := (load(CRATE_SCENE) as PackedScene).instantiate()
	var shapes := crate.find_children("*", "CollisionShape3D")
	var err := ""
	if not (crate is RigidBody3D):
		err = "the crate's root is a %s, expected a RigidBody3D" % crate.get_class()
	elif shapes.is_empty() or not ((shapes[0] as CollisionShape3D).shape is BoxShape3D):
		err = "the crate needs a CollisionShape3D with a BoxShape3D"
	elif ((shapes[0] as CollisionShape3D).shape as BoxShape3D).size != Vector3.ONE:
		err = "the crate's box is %s, expected 1 m each way" % ((shapes[0] as CollisionShape3D).shape as BoxShape3D).size
	crate.free()
	return err


# The material the learner makes by hand: the crate texture, Nearest, and
# triplanar with an offset of 0.5, so each face shows the texture once.
func test_s04_crate_material_by_hand() -> Variant:
	var crate := (load(CRATE_SCENE) as PackedScene).instantiate()
	var meshes := crate.find_children("*", "MeshInstance3D")
	var material: StandardMaterial3D = null
	if not meshes.is_empty():
		var mesh := meshes[0] as MeshInstance3D
		material = mesh.material_override as StandardMaterial3D
		if material == null and mesh.mesh != null:
			material = mesh.mesh.surface_get_material(0) as StandardMaterial3D
	crate.free()
	if material == null:
		return "the crate's MeshInstance3D has no StandardMaterial3D (Geometry > Material Override)"
	if material.albedo_texture == null or material.albedo_texture.resource_path != "res://assets/art/tex_crate.png":
		return "the crate material's Albedo > Texture must be tex_crate.png"
	if material.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
		return "the crate material's Sampling > Filter must be Nearest"
	if not material.uv1_triplanar or not material.uv1_offset.is_equal_approx(Vector3(0.5, 0.5, 0.5)):
		return "the crate material needs UV1 > Triplanar on and Offset 0.5, 0.5, 0.5"
	return ""


# Dropped from 4 m, the crate lands, settles with its middle 0.5 m up, and
# goes to sleep.
func test_s04_crate_drops_and_sleeps() -> Variant:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var crate := (load(CRATE_SCENE) as PackedScene).instantiate() as RigidBody3D
	crate.position = Vector3(0, 4, -4)
	yard.add_child(crate)
	add_child(yard)
	for i in 180:
		await get_tree().physics_frame
		if crate.sleeping:
			break
	var y := crate.global_position.y
	var asleep := crate.sleeping
	yard.free()
	if y < 0.45 or y > 0.55:
		return "the crate came to rest at y = %.2f, expected 0.45 to 0.55" % y
	if not asleep:
		return "the crate isn't asleep after 180 physics frames (3 s)"
	return ""


# The world height of the top of a static body's first box shape.
func _top_of(body: StaticBody3D) -> float:
	var shape := body.find_children("*", "CollisionShape3D")[0] as CollisionShape3D
	var box := shape.shape as BoxShape3D
	return body.position.y + shape.position.y + box.size.y / 2.0


# Step 5: the catapult cart -----------------------------------------------

const CART_SCENE := "res://scenes/cart.tscn"


func test_s05_cart_scene() -> Variant:
	var cart := (load(CART_SCENE) as PackedScene).instantiate()
	var err := ""
	if not (cart is CharacterBody3D):
		err = "the cart's root is a %s, expected a CharacterBody3D" % cart.get_class()
	elif cart.get_node_or_null("Arm") is not Node3D:
		err = "the cart needs a Node3D named Arm"
	elif cart.find_children("*", "CollisionShape3D").is_empty():
		err = "the cart needs a CollisionShape3D"
	elif cart.get("angle") == null:
		err = "the cart has no working script with an angle (res://scripts/cart.gd)"
	cart.free()
	return err


func test_s05_move_right_rolls_the_cart() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as CharacterBody3D
	await _hold(&"move_right", 30)
	var x := cart.position.x
	var drift := Vector2(cart.position.y, cart.position.z)
	yard.free()
	if x < 1.0:
		return "after half a second of move_right the cart is at x = %.2f, expected over 1" % x
	if drift.length() > 0.01:
		return "the cart left the rail: y %.2f, z %.2f" % [drift.x, drift.y]
	return ""


func test_s05_end_post_stops_the_cart() -> Variant:
	var yard := await _yard_with_cart(Vector3(-5, 0, 0))
	var cart := yard.get_node("Cart") as CharacterBody3D
	await _hold(&"move_left", 90)
	var x := cart.position.x
	yard.free()
	if x < -7.0 or x > -6.0:
		return "pushed into the left post, the cart stopped at x = %.2f, expected -7 to -6" % x
	return ""


# A CharacterBody3D stops at a RigidBody3D in its way and doesn't push it,
# until step 15 adds the code that does.
func test_s05_s14_crate_stops_the_cart() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as CharacterBody3D
	var crate := (load(CRATE_SCENE) as PackedScene).instantiate() as RigidBody3D
	crate.position = Vector3(3, 0.5, 0)
	yard.add_child(crate)
	await _hold(&"move_right", 90)
	var x := cart.position.x
	var moved := crate.position.distance_to(Vector3(3, 0.5, 0))
	yard.free()
	if x > 2.0:
		return "the cart went through the crate (x = %.2f)" % x
	if moved > 0.05:
		return "the cart pushed the crate %.2f m; a CharacterBody3D shouldn't push yet" % moved
	return ""


func test_s05_aim_tilts_the_arm_within_limits() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as CharacterBody3D
	var arm := cart.get_node("Arm") as Node3D
	await _hold(&"aim_up", 120)
	var high := arm.rotation_degrees.x
	await _hold(&"aim_down", 180)
	var low := arm.rotation_degrees.x
	yard.free()
	if not is_equal_approx(high, 70.0):
		return "holding aim_up tilted the arm to %.1f degrees, expected it to stop at 70" % high
	if not is_equal_approx(low, 20.0):
		return "holding aim_down tilted the arm to %.1f degrees, expected it to stop at 20" % low
	return ""


func test_s05_camera_rides_behind_the_cart() -> Variant:
	var play := (load(PLAY_SCENE) as PackedScene).instantiate() as Node3D
	add_child(play)
	await get_tree().process_frame
	var cart := play.find_child("Cart", true, false) as Node3D
	var camera := get_viewport().get_camera_3d()
	var err := ""
	if cart == null or camera == null:
		err = "the play scene needs the Cart and a current Camera3D"
	else:
		await _hold(&"move_right", 60)
		await _wait_physics(60)
		# Step 8 moves the camera a little to the side; it still keeps its offset.
		var gap := camera.global_position - cart.global_position
		var offset: Variant = camera.get(&"offset")
		if not (offset is Vector3) or gap.distance_to(offset) > 0.2 or gap.z < 3.0 or gap.y < 1.0:
			err = "the camera is %s from the cart; it should end up behind and above it, at its offset" % gap
	play.free()
	return err


# The yard with a cart at a position, in the tree, a frame later.
func _yard_with_cart(at: Vector3) -> Node3D:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var cart := (load(CART_SCENE) as PackedScene).instantiate() as Node3D
	cart.position = at
	yard.add_child(cart)
	add_child(yard)
	await get_tree().physics_frame
	return yard


# Holds an action down for a number of physics frames, then lets it go.
func _hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _wait_physics(frames)
	Input.action_release(action)
	await get_tree().physics_frame


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Step 6: title and pause around the yard ---------------------------------

const TEST_SAVES := "user://test_saves"


func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	return ""


# Step 16 puts the level select between the title and the play scene.
func test_s06_s15_title_opens_play_over_the_yard() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	var cameras := title.find_children("*", "Camera3D", true, false)
	var background := title.get_node_or_null("Background") as CanvasItem
	var err := ""
	if game_scene != PLAY_SCENE:
		err = "Title's Game Scene is '%s', expected %s" % [game_scene, PLAY_SCENE]
	elif cameras.is_empty():
		err = "the title needs the backdrop: the yard and a Camera3D"
	elif background != null and background.visible:
		err = "Title > Background still hides the yard: delete it"
	title.free()
	return err


func test_s06_backdrop_turns() -> Variant:
	var backdrop := (load("res://scenes/backdrop.tscn") as PackedScene).instantiate() as Node3D
	add_child(backdrop)
	var camera := backdrop.find_children("*", "Camera3D", true, false)[0] as Camera3D
	var before := camera.global_position
	for i in 30:
		await get_tree().process_frame
	var after := camera.global_position
	backdrop.free()
	return "" if before.distance_to(after) > 0.01 else "the backdrop's camera doesn't move"


func test_s06_s15_new_game_opens_play() -> Variant:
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
	return "" if opened == PLAY_SCENE else "New Game > Slot 1 opened %s, expected %s" % [opened, PLAY_SCENE]


func test_s06_play_has_music_and_pause_menu() -> Variant:
	var play := (load(PLAY_SCENE) as PackedScene).instantiate()
	var music := play.get_node_or_null("Music") as AudioStreamPlayer
	var pause := play.get_node_or_null("PauseMenu") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay:
		err = "Play needs a Music player that autoplays music_workshop.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "Play needs the shell's pause menu, named PauseMenu"
	play.free()
	return err


# Pausing stops physics too: a falling crate hangs in mid-air.
func test_s06_pause_freezes_a_falling_crate() -> Variant:
	var play := (load(PLAY_SCENE) as PackedScene).instantiate() as Node3D
	var crate := (load(CRATE_SCENE) as PackedScene).instantiate() as RigidBody3D
	crate.position = Vector3(-4, 6, -4)
	play.add_child(crate)
	add_child(play)
	await _wait_physics(10)
	var pause := play.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	var start := crate.position
	await _wait_physics(20)
	var moved := crate.position.distance_to(start)
	var paused := get_tree().paused and pause.visible
	pause.call(&"close")
	var unpaused := not get_tree().paused
	await _wait_physics(20)
	var falls := crate.position.y < start.y - 0.1
	play.free()
	get_tree().paused = false
	if not paused:
		return "PauseMenu.open() must pause the game and show the menu"
	if moved > 0.001:
		return "the crate moved %.3f m while the game was paused" % moved
	if not unpaused or not falls:
		return "after Resume the crate must fall again"
	return ""


func test_s06_pause_and_resume_by_action() -> Variant:
	var play := (load(PLAY_SCENE) as PackedScene).instantiate()
	add_child(play)
	await get_tree().process_frame
	var pause := play.get_node("PauseMenu") as CanvasLayer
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
	play.free()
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
	if defaults.get("unlocked") != 1 or defaults.get("best") != {}:
		return "Saves.defaults is %s, expected unlocked 1 and best {}" % defaults
	return ""


func test_s07_clear_save_and_load() -> Variant:
	var game := get_tree().root.get_node("Game")
	var saves := get_tree().root.get_node("Saves")
	var saved := _use_test_saves()
	saves.call(&"new_run", 2)
	game.call(&"record_clear", 1, 4)
	game.call(&"record_clear", 1, 3)
	game.call(&"record_clear", 1, 5)
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var loaded: bool = saves.call(&"load_run", 2)
	var unlocked: int = game.call(&"unlocked")
	var best: int = game.call(&"best_shots", 1)
	var none: int = game.call(&"best_shots", 2)
	_restore_saves(saved)
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if not loaded or unlocked != 2 or best != 3 or none != 0:
		return "after load: loaded %s, unlocked %d, best for level 1 %d, level 2 %d; expected true, 2, 3, 0" % [
				loaded, unlocked, best, none]
	return ""


# A save from before a key existed still loads, and the key takes its
# default. A later version's save, or one with no version, counts as broken.
func test_s07_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var saved := _use_test_saves()
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"unlocked": 3}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"unlocked": 5}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var unlocked: int = game.call(&"unlocked")
	var best: Variant = (saves.get(&"state") as Dictionary).get("best")
	var newer_loads: bool = saves.call(&"load_run", 3)
	_restore_saves(saved)
	if not old_loads or unlocked != 3 or best != {}:
		return "a save without best gave loaded %s, unlocked %d, best %s; expected true, 3, {}" % [
				old_loads, unlocked, best]
	if newer_loads:
		return "a save from version 2 loaded, but this game writes version 1"
	return ""


func test_s07_broken_main_falls_back_to_bak() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var saved := _use_test_saves()
	saves.call(&"new_run", 1)
	game.call(&"record_clear", 1, 2)
	saves.call(&"save_run")
	game.call(&"record_clear", 2, 4)
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path(TEST_SAVES + "/slot_1.json")
	var bak_exists := FileAccess.file_exists(path + ".bak")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var unlocked: int = game.call(&"unlocked")
	_restore_saves(saved)
	if not bak_exists:
		return "the second save didn't keep the first as slot_1.json.bak"
	if not loaded or unlocked != 2:
		return "with slot_1.json broken, load gave %s with unlocked %d; expected the .bak (unlocked 2)" % [
				loaded, unlocked]
	return ""


func test_s07_pause_save_and_continue() -> Variant:
	var saved := _use_test_saves()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 3)
	var play := (load(PLAY_SCENE) as PackedScene).instantiate()
	add_child(play)
	await get_tree().process_frame
	var pause := play.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	(pause.get_node("Dim/Panel/Menu/Save") as Button).pressed.emit()
	var heading := (pause.get_node("Dim/Panel/Menu/Heading") as Label).text
	play.free()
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
	if file.get("version") != 1.0 or (file.get("state", {}) as Dictionary).get("unlocked") != 1.0:
		return "slot_3.json holds %s, expected version 1 and unlocked 1" % file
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
