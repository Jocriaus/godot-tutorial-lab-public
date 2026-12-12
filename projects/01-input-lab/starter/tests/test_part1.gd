# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 8): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const WORLD_SCENE := "res://scenes/world.tscn"


# Step 1: create your project ---------------------------------------------

func test_s01_renderer_is_compatibility() -> Variant:
	var method: String = ProjectSettings.get_setting("rendering/renderer/rendering_method", "")
	return "" if method == "gl_compatibility" else "renderer is '%s'" % method


func test_s01_viewport_320x180() -> Variant:
	var size := Vector2i(
			ProjectSettings.get_setting("display/window/size/viewport_width", 0),
			ProjectSettings.get_setting("display/window/size/viewport_height", 0))
	return "" if size == Vector2i(320, 180) else "viewport is %s" % size


func test_s01_window_1280x720() -> Variant:
	var size := Vector2i(
			ProjectSettings.get_setting("display/window/size/window_width_override", 0),
			ProjectSettings.get_setting("display/window/size/window_height_override", 0))
	return "" if size == Vector2i(1280, 720) else "window override is %s" % size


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


func test_s01_world_scene_is_node2d() -> Variant:
	var scene := load(WORLD_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % WORLD_SCENE
	var world := scene.instantiate()
	var script := world.get_script() as Script
	var err := ""
	if not (world is Node2D) or world.name != &"World":
		err = "the scene's root is %s '%s', expected a Node2D named World" % [
				world.get_class(), world.name]
	elif script == null or not script.can_instantiate():
		err = "World has no working script (res://scripts/world.gd)"
	world.free()
	return err


# Step 5 makes the title screen the main scene, so this holds for steps 1 to 4.
func test_s01_s04_main_scene_is_world() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != WORLD_SCENE:
		return "main scene is '%s', expected %s" % [main, WORLD_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/char_courier_p1_0bas_body_v01.png",
	"res://assets/art/char_courier_p1_0bas_body_v01.tres",
	"res://assets/art/char_courier_p1_1out_cour_v01.tres",
	"res://assets/art/char_courier_p1_4har_crop_v01.tres",
	"res://assets/art/char_courier_p1_5hat_ccap_v01.tres",
	"res://assets/art/town_ground_summer.png",
	"res://assets/art/town_walls_summer.png",
	"res://assets/art/town_props_summer.png",
	"res://assets/art/town_shadows.png",
	"res://assets/art/town_ground_winter.png",
	"res://assets/audio/music_town.wav",
	"res://assets/audio/sfx_pickup.wav",
	"res://assets/audio/ui_confirm.wav",
	"res://assets/ui/course_font.fnt",
	"res://assets/ui/ui_kit.tres",
	"res://assets/ui/title_logo.png",
	"res://assets/ui/hud_icons.png",
]


func test_s02_starter_assets_present() -> Variant:
	for path in STARTER_FILES:
		if not FileAccess.file_exists(path):
			return "%s is missing: copy starter/assets into the project" % path
	return ""


func test_s02_courier_frames_load() -> Variant:
	var path := "res://assets/art/char_courier_p1_0bas_body_v01.tres"
	var frames := load(path) as SpriteFrames
	if frames == null:
		return "%s did not load as SpriteFrames" % path
	for facing: String in ["down", "left", "right", "up"]:
		for anim: String in ["idle_" + facing, "walk_" + facing]:
			if not frames.has_animation(anim):
				return "no %s animation" % anim
	# The paper-doll grid: every frame is a 64 x 64 cell.
	var size := frames.get_frame_texture(&"idle_down", 0).get_size()
	if size != Vector2(64, 64):
		return "courier frames are %s, expected 64 x 64" % size
	return ""


func test_s02_music_loops_forward() -> Variant:
	var path := "res://assets/audio/music_town.wav"
	var stream := load(path) as AudioStreamWAV
	if stream == null:
		return "%s did not load" % path
	if stream.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return "music_town.wav loop mode is %d: set Loop Mode to Forward in the Import dock" % (
				stream.loop_mode)
	return ""


func test_s02_sfx_do_not_loop() -> Variant:
	var stream := load("res://assets/audio/sfx_pickup.wav") as AudioStreamWAV
	if stream == null:
		return "sfx_pickup.wav did not load"
	return "" if stream.loop_mode == AudioStreamWAV.LOOP_DISABLED else "sfx_pickup.wav loops"


# Step 3: actions in the Input Map ----------------------------------------

const MOVE_ACTIONS: PackedStringArray = ["move_left", "move_right", "move_up", "move_down"]
## Each action's keys (physical keycodes), then its controller buttons, then
## its stick direction as [axis, sign] (empty if none).
const BINDINGS: Dictionary[String, Array] = {
	"move_left": [[KEY_LEFT, KEY_A], [JOY_BUTTON_DPAD_LEFT], [JOY_AXIS_LEFT_X, -1]],
	"move_right": [[KEY_RIGHT, KEY_D], [JOY_BUTTON_DPAD_RIGHT], [JOY_AXIS_LEFT_X, 1]],
	"move_up": [[KEY_UP, KEY_W], [JOY_BUTTON_DPAD_UP], [JOY_AXIS_LEFT_Y, -1]],
	"move_down": [[KEY_DOWN, KEY_S], [JOY_BUTTON_DPAD_DOWN], [JOY_AXIS_LEFT_Y, 1]],
	"interact": [[KEY_E, KEY_SPACE], [JOY_BUTTON_A], []],
	"pause": [[KEY_ESCAPE], [JOY_BUTTON_START], []],
}


func test_s03_actions_exist() -> Variant:
	for action: String in BINDINGS:
		if not InputMap.has_action(action):
			return "no %s action in the Input Map" % action
	return ""


func test_s03_every_action_has_key_and_pad() -> Variant:
	for action: String in BINDINGS:
		if not InputMap.has_action(action):
			return "no %s action in the Input Map" % action
		var key := false
		var pad := false
		for event in InputMap.action_get_events(action):
			key = key or event is InputEventKey
			pad = pad or event is InputEventJoypadButton or event is InputEventJoypadMotion
		if not (key and pad):
			return "%s needs a keyboard and a controller binding" % action
	return ""


func test_s03_bindings_match() -> Variant:
	for action: String in BINDINGS:
		if not InputMap.has_action(action):
			return "no %s action in the Input Map" % action
		var events := InputMap.action_get_events(action)
		var spec: Array = BINDINGS[action]
		for key: int in spec[0]:
			if not events.any(func(e: InputEvent) -> bool:
					return e is InputEventKey and (e as InputEventKey).physical_keycode == key):
				return "%s has no physical %s key" % [action, OS.get_keycode_string(key)]
		for button: int in spec[1]:
			if not events.any(func(e: InputEvent) -> bool:
					return e is InputEventJoypadButton \
							and (e as InputEventJoypadButton).button_index == button):
				return "%s has no controller button %d" % [action, button]
		var stick: Array = spec[2]
		if not stick.is_empty() and not events.any(func(e: InputEvent) -> bool:
				var m := e as InputEventJoypadMotion
				return m != null and m.axis == stick[0] and signf(m.axis_value) == stick[1]):
			return "%s has no left-stick direction" % action
	return ""


func test_s03_move_deadzone() -> Variant:
	for action in MOVE_ACTIONS:
		if not InputMap.has_action(action):
			return "no %s action in the Input Map" % action
		var deadzone := InputMap.action_get_deadzone(action)
		if not is_equal_approx(deadzone, 0.25):
			return "%s deadzone is %s, expected 0.25" % [action, deadzone]
	return ""


# Step 4: move the courier ------------------------------------------------

const COURIER_SCENE := "res://scenes/courier.tscn"
const COURIER_LAYERS: PackedStringArray = ["Body", "Uniform", "Hair", "Cap"]


func test_s04_courier_scene() -> Variant:
	var scene := load(COURIER_SCENE) as PackedScene if ResourceLoader.exists(COURIER_SCENE) else null
	if scene == null:
		return "%s is missing" % COURIER_SCENE
	var courier := scene.instantiate()
	var err := _check_courier(courier)
	courier.free()
	return err


func _check_courier(courier: Node) -> String:
	var body := courier as CharacterBody2D
	if body == null or courier.name != &"Courier":
		return "the courier's root is %s '%s', expected a CharacterBody2D named Courier" % [
				courier.get_class(), courier.name]
	if body.motion_mode != CharacterBody2D.MOTION_MODE_FLOATING:
		return "set the Courier's Motion Mode to Floating (top-down)"
	var shape := courier.get_node_or_null("Feet") as CollisionShape2D
	if shape == null or shape.shape == null:
		return "the Courier needs a CollisionShape2D named Feet with a shape"
	for layer_name in COURIER_LAYERS:
		var layer := courier.get_node_or_null(layer_name) as AnimatedSprite2D
		if layer == null or layer.sprite_frames == null:
			return "the Courier needs an AnimatedSprite2D named %s with its Sprite Frames" % layer_name
		if not layer.sprite_frames.has_animation(&"walk_down"):
			return "%s's Sprite Frames have no walk_down animation" % layer_name
		if layer.offset != Vector2(0, -12):
			return "%s's offset is %s, expected (0, -12)" % [layer_name, layer.offset]
	return ""


func _spawn_courier(at: Vector2) -> CharacterBody2D:
	var courier := (load(COURIER_SCENE) as PackedScene).instantiate() as CharacterBody2D
	courier.position = at
	add_child(courier)
	return courier


func _hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	for i in frames:
		await get_tree().physics_frame
	Input.action_release(action)


func test_s04_move_right_moves_courier() -> Variant:
	if not ResourceLoader.exists(COURIER_SCENE):
		return "%s is missing" % COURIER_SCENE
	var courier := _spawn_courier(Vector2(100, 100))
	await _hold(&"move_right", 10)
	var moved := courier.position.x - 100.0
	courier.free()
	return "" if moved > 5.0 else "holding move_right for 10 physics frames moved %.1f px" % moved


func test_s04_wall_stops_courier() -> Variant:
	if not ResourceLoader.exists(COURIER_SCENE):
		return "%s is missing" % COURIER_SCENE
	var wall := StaticBody2D.new()
	wall.position = Vector2(140, 100)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 64)
	shape.shape = rect
	wall.add_child(shape)
	add_child(wall)
	var courier := _spawn_courier(Vector2(100, 100))
	await get_tree().physics_frame
	await _hold(&"move_right", 60)
	var x := courier.position.x
	courier.free()
	wall.free()
	return "" if x < 132.0 else "the courier walked into the wall (x = %.1f, wall starts at 132)" % x


# Diagonals are no faster than straight lines; a half-pushed stick walks
# slower, and a push inside the 0.25 deadzone doesn't move the courier.
func test_s04_diagonal_and_stick_strength() -> Variant:
	if not ResourceLoader.exists(COURIER_SCENE):
		return "%s is missing" % COURIER_SCENE
	var full := await _moved_by({&"move_right": 1.0}, 10)
	var diagonal := await _moved_by({&"move_right": 1.0, &"move_up": 1.0}, 10)
	var half := await _moved_by({&"move_right": 0.5}, 10)
	var tiny := await _moved_by({&"move_right": 0.2}, 10)
	if diagonal.x <= 3.0 or diagonal.y >= -3.0:
		return "holding move_right and move_up moved the courier by %s, expected up and right" % diagonal
	if diagonal.length() > full.length() + 0.5:
		return "diagonal walking is faster (%.1f px) than straight (%.1f px)" % [
				diagonal.length(), full.length()]
	if half.x <= 0.5 or half.x >= full.x * 0.6:
		return "a half push moved %.1f px; a full one moved %.1f px" % [half.x, full.x]
	if tiny.length() > 0.01:
		return "a push of 0.2, inside the 0.25 deadzone, moved the courier %.1f px" % tiny.length()
	return ""


func _moved_by(strengths: Dictionary[StringName, float], frames: int) -> Vector2:
	var courier := _spawn_courier(Vector2(100, 100))
	await get_tree().physics_frame
	for action in strengths:
		Input.action_press(action, strengths[action])
	for i in frames:
		await get_tree().physics_frame
	for action in strengths:
		Input.action_release(action)
	var moved := courier.position - Vector2(100, 100)
	courier.free()
	return moved


func test_s04_animation_follows_movement() -> Variant:
	if not ResourceLoader.exists(COURIER_SCENE):
		return "%s is missing" % COURIER_SCENE
	var courier := _spawn_courier(Vector2(100, 100))
	Input.action_press(&"move_left")
	for i in 5:
		await get_tree().physics_frame
	var walking := _layer_animations(courier)
	Input.action_release(&"move_left")
	for i in 3:
		await get_tree().physics_frame
	var standing := _layer_animations(courier)
	courier.free()
	for animation in walking:
		if animation != "walk_left":
			return "walking left plays %s, expected walk_left on every layer" % [walking]
	for animation in standing:
		if animation != "idle_left":
			return "after walking left the courier plays %s, expected idle_left" % [standing]
	return ""


func _layer_animations(courier: Node) -> PackedStringArray:
	var out := PackedStringArray()
	for layer_name in COURIER_LAYERS:
		var layer := courier.get_node_or_null(layer_name) as AnimatedSprite2D
		out.append(String(layer.animation) if layer and layer.is_playing() else "(stopped)")
	return out


# The town replaces the test walls in step 9.
func test_s04_s08_world_has_courier_and_walls() -> Variant:
	var world := (load(WORLD_SCENE) as PackedScene).instantiate()
	var err := ""
	var courier := world.get_node_or_null("Courier")
	if courier == null:
		err = "World has no Courier: drag courier.tscn into world.tscn"
	elif not (world.get_node_or_null("WallLeft") is StaticBody2D) \
			or not (world.get_node_or_null("WallRight") is StaticBody2D):
		err = "World needs two StaticBody2D walls, WallLeft and WallRight"
	else:
		err = _check_courier(courier)
	world.free()
	return err


# Step 5: title screen ----------------------------------------------------

const TITLE_SCENE := "res://scenes/title.tscn"
const TITLE_BUTTONS: PackedStringArray = ["NewGame", "Continue", "Options", "Quit"]
const TITLE_TEXTS: PackedStringArray = ["New Game", "Continue", "Options", "Quit"]


func test_s05_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	return ""


func test_s05_menus_take_controller_buttons() -> Variant:
	for pair: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var action: Dictionary = ProjectSettings.get_setting("input/" + pair[0], {})
		var found := false
		for event: InputEvent in action.get("events", []):
			if event is InputEventJoypadButton and event.button_index == pair[1]:
				found = true
		if not found:
			return "%s has no Joypad Button %d: add it in the Input Map with Show Built-in Actions on" % pair
	return ""


func test_s05_title_buttons() -> Variant:
	if not ResourceLoader.exists(TITLE_SCENE):
		return "%s is missing" % TITLE_SCENE
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var err := _check_title(title)
	title.free()
	return err


func _check_title(title: Node) -> String:
	if not (title is Control) or (title as Control).theme == null:
		return "Title must be a Control with the theme assets/ui/ui_kit.tres"
	var menu := title.get_node_or_null("Menu")
	if not (menu is VBoxContainer) or not menu.has_method("focus_first"):
		return "Title needs a VBoxContainer named Menu with scripts/menu_buttons.gd"
	var names := PackedStringArray()
	for button in _menu_buttons(menu):
		names.append(button.name)
	if names != TITLE_BUTTONS:
		return "Menu's buttons are %s, expected %s" % [names, TITLE_BUTTONS]
	for i in TITLE_BUTTONS.size():
		var text: String = (menu.get_node(TITLE_BUTTONS[i]) as Button).text
		if text != TITLE_TEXTS[i]:
			return "%s's text is '%s', expected '%s'" % [TITLE_BUTTONS[i], text, TITLE_TEXTS[i]]
	return ""


func test_s05_continue_disabled_without_save() -> Variant:
	if not ResourceLoader.exists(TITLE_SCENE):
		return "%s is missing" % TITLE_SCENE
	# From step 8, Game finds saves: point it at an empty test folder.
	var saved := _use_test_saves()
	var title := await _open_title()
	var button := title.get_node("Menu/Continue") as Button
	var err := ""
	if not button.disabled or button.focus_mode != Control.FOCUS_NONE:
		err = "with no save, Continue must be disabled and out of the focus chain"
	_close(title)
	_restore_saves(saved)
	return err


func test_s05_focus_wraps_and_skips_disabled() -> Variant:
	if not ResourceLoader.exists(TITLE_SCENE):
		return "%s is missing" % TITLE_SCENE
	var title := await _open_title()
	var enabled: Array[Button] = []
	for button in _menu_buttons(title.get_node("Menu")):
		if not button.disabled:
			enabled.append(button)
	var err := _expect_focus(enabled[0], "when the title opens")
	for i in enabled.size():
		if err != "":
			break
		await _press_action(&"ui_down")
		err = _expect_focus(enabled[(i + 1) % enabled.size()], "after ui_down from %s" % enabled[i].name)
	if err == "":
		await _press_action(&"ui_up")
		err = _expect_focus(enabled[-1], "after ui_up from %s" % enabled[0].name)
	_close(title)
	return err


func test_s05_focused_button_slides() -> Variant:
	if not ResourceLoader.exists(TITLE_SCENE):
		return "%s is missing" % TITLE_SCENE
	var title := await _open_title()
	await get_tree().create_timer(0.2).timeout
	var err := ""
	for button in _menu_buttons(title.get_node("Menu")):
		var x := button.offset_transform_position.x
		if not button.offset_transform_enabled:
			err = "%s's offset transform is off" % button.name
		elif button.has_focus() and x <= 0.0:
			err = "the focused button, %s, didn't slide (offset x %.1f)" % [button.name, x]
		elif not button.has_focus() and x != 0.0:
			err = "%s isn't focused but is slid by %.1f" % [button.name, x]
		if err != "":
			break
	_close(title)
	return err


func test_s05_mouse_moves_focus() -> Variant:
	if not ResourceLoader.exists(TITLE_SCENE):
		return "%s is missing" % TITLE_SCENE
	var title := await _open_title()
	var quit_button := title.get_node("Menu/Quit") as Button
	var motion := InputEventMouseMotion.new()
	motion.position = quit_button.get_global_rect().get_center()
	motion.global_position = motion.position
	get_viewport().push_input(motion, true)
	await get_tree().process_frame
	var err := _expect_focus(quit_button, "after pointing the mouse at Quit")
	await _back_to_keys()
	_close(title)
	return err


# While the mouse is in use the menu picks nothing out; the first key press
# after that picks out the first button, and does not press it.
func test_s05_mouse_leaves_the_menu_unfocused() -> Variant:
	if not ResourceLoader.exists(TITLE_SCENE):
		return "%s is missing" % TITLE_SCENE
	var title := await _open_title()
	var new_game := title.get_node("Menu/NewGame") as Button
	var at_start := new_game.has_focus()
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(2, 2)
	motion.global_position = Vector2(2, 2)
	get_viewport().push_input(motion, true)
	await get_tree().process_frame
	var with_mouse := get_viewport().gui_get_focus_owner()
	await _back_to_keys()
	var with_keys := new_game.has_focus()
	var still_title := is_instance_valid(title) and title.is_inside_tree()
	_close(title)
	if not at_start:
		return "before any input, New Game should have the focus"
	if with_mouse != null:
		return "after the mouse moved, %s still has the focus; nothing should" % with_mouse.name
	if not with_keys or not still_title:
		return "the first key press after the mouse must focus New Game and press nothing"
	return ""


# A key press and release, which tells the menus the mouse is no longer in
# use. The menus share that knowledge, so a test that moves the mouse ends
# with this.
func _back_to_keys() -> void:
	for pressed: bool in [true, false]:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_DOWN
		key.keycode = KEY_DOWN
		key.pressed = pressed
		get_viewport().push_input(key, true)
		await get_tree().process_frame


# Step 8 puts the slot picker between New Game and the world.
func test_s05_s07_new_game_opens_world() -> Variant:
	if not ResourceLoader.exists(TITLE_SCENE):
		return "%s is missing" % TITLE_SCENE
	var title := await _open_title()
	await _press_action(&"ui_accept")
	await get_tree().create_timer(0.5).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current else "nothing"
	_close(title)
	_close(current)
	return "" if opened == WORLD_SCENE else "New Game opened %s, expected %s" % [opened, WORLD_SCENE]


# Opens the title as the current scene, as the game does at start.
func _open_title() -> Control:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate() as Control
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await get_tree().process_frame
	return title


# Frees a scene a test opened, unless a scene change has freed it already.
func _close(scene: Variant) -> void:
	if is_instance_valid(scene):
		(scene as Node).free()


func _menu_buttons(menu: Node) -> Array[Button]:
	var buttons: Array[Button] = []
	for child in menu.get_children():
		if child is Button:
			buttons.append(child)
	return buttons


# Presses and releases an action the way a key or a controller button does.
func _press_action(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		get_viewport().push_input(event)
		await get_tree().process_frame


func _expect_focus(button: Control, when: String) -> String:
	var focused := get_viewport().gui_get_focus_owner()
	if focused == button:
		return ""
	return "%s, %s has the focus, expected %s" % [when, str(focused.name) if focused else "nothing", button.name]


# Step 6: pause menu ------------------------------------------------------

const PAUSE_BUTTONS: PackedStringArray = ["Resume", "Options", "Save", "ReturnToTitle"]
const PAUSE_TEXTS: PackedStringArray = ["Resume", "Options", "Save", "Return to Title"]


func test_s06_world_has_pause_menu() -> Variant:
	var world := (load(WORLD_SCENE) as PackedScene).instantiate()
	var pause := world.get_node_or_null("PauseMenu")
	var err := ""
	if not (pause is CanvasLayer):
		err = "World needs a PauseMenu: drag scenes/pause_menu.tscn into world.tscn"
	elif pause.process_mode != Node.PROCESS_MODE_ALWAYS:
		err = "PauseMenu's Process Mode must be Always, or it freezes with the game"
	else:
		var menu := pause.get_node_or_null("Dim/Panel/Menu")
		var names := PackedStringArray()
		if menu != null:
			for button in _menu_buttons(menu):
				names.append(button.name)
		if names != PAUSE_BUTTONS:
			err = "the pause menu's buttons are %s, expected %s under Dim/Panel/Menu" % [names, PAUSE_BUTTONS]
		else:
			for i in PAUSE_BUTTONS.size():
				var text: String = (menu.get_node(PAUSE_BUTTONS[i]) as Button).text
				if text != PAUSE_TEXTS[i]:
					err = "%s's text is '%s', expected '%s'" % [PAUSE_BUTTONS[i], text, PAUSE_TEXTS[i]]
	world.free()
	return err


func test_s06_pause_freezes_the_game() -> Variant:
	var world := await _open_world()
	var pause := world.get_node("PauseMenu") as CanvasLayer
	var courier := _courier_in(world)
	var err := ""
	if pause.visible:
		err = "the pause menu shows before pause is pressed"
	else:
		await _press_action(&"pause")
		var start := courier.position
		Input.action_press(&"move_right")
		for i in 10:
			await get_tree().physics_frame
		Input.action_release(&"move_right")
		if not get_tree().paused or not pause.visible:
			err = "pressing pause must pause the game and show the menu"
		elif courier.position != start:
			err = "the courier moved while the game was paused"
		else:
			err = _expect_focus(pause.get_node("Dim/Panel/Menu/Resume"), "when the pause menu opens")
	_close_world(world)
	return err


func test_s06_resume_cancel_and_pause_close() -> Variant:
	var world := await _open_world()
	var pause := world.get_node("PauseMenu") as CanvasLayer
	var err := ""
	for closer: StringName in [&"ui_accept", &"ui_cancel", &"pause"]:
		await _press_action(&"pause")
		await _press_action(closer)
		if pause.visible or get_tree().paused:
			var how := "Resume" if closer == &"ui_accept" else String(closer)
			err = "%s didn't close the pause menu and unpause the game" % how
			break
	_close_world(world)
	return err


func test_s06_return_to_title() -> Variant:
	var world := await _open_world()
	await _press_action(&"pause")
	(world.get_node("PauseMenu/Dim/Panel/Menu/ReturnToTitle") as Button).grab_focus()
	await _press_action(&"ui_accept")
	await get_tree().create_timer(0.3).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current else "nothing"
	var err := ""
	if opened != TITLE_SCENE:
		err = "Return to Title opened %s, expected %s" % [opened, TITLE_SCENE]
	elif get_tree().paused:
		err = "the game is still paused on the title"
	_close_world(world)
	_close(current)
	return err


# Opens the world as the current scene, as New Game does.
func _open_world() -> Node:
	var world := (load(WORLD_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(world)
	get_tree().current_scene = world
	await get_tree().process_frame
	return world


# The courier, wherever the world keeps it: under World until step 9, then
# under World/Town.
func _courier_in(world: Node) -> Node2D:
	return world.find_child("Courier", true, false) as Node2D


func _close_world(world: Variant) -> void:
	get_tree().paused = false
	_close(world)


# Step 7: options ---------------------------------------------------------

const OPTIONS_SCENE := "res://scenes/options.tscn"
const TEST_SETTINGS := "user://test_settings.cfg"


func test_s07_buses() -> Variant:
	for bus: String in ["Music", "SFX"]:
		var index := AudioServer.get_bus_index(bus)
		if index < 0:
			return "there is no %s bus: add it in the Audio panel" % bus
		if AudioServer.get_bus_send(index) != &"Master":
			return "the %s bus must send to Master" % bus
	if not FileAccess.file_exists("res://default_bus_layout.tres"):
		return "res://default_bus_layout.tres is missing: the Audio panel saves it"
	return ""


func test_s07_settings_round_trip() -> Variant:
	var settings := _settings()
	if settings == null:
		return "there is no Settings autoload"
	var saved := _use_test_settings()
	settings.volumes[&"Music"] = 0.35
	settings.fullscreen = true
	settings.large_text = true
	settings.save_settings()
	settings.volumes[&"Music"] = 1.0
	settings.fullscreen = false
	settings.large_text = false
	settings.load_settings()
	var err := ""
	if not is_equal_approx(settings.volumes[&"Music"], 0.35) or not settings.fullscreen \
			or not settings.large_text:
		err = "after save and load: Music %s, fullscreen %s, large text %s; expected 0.35, true, true" % [
				settings.volumes[&"Music"], settings.fullscreen, settings.large_text]
	_restore_settings(saved)
	return err


func test_s07_options_change_and_save() -> Variant:
	if _settings() == null:
		return "there is no Settings autoload"
	var saved := _use_test_settings()
	var title := await _open_title()
	var button := title.get_node("Menu/Options") as Button
	var options := title.get_node_or_null("Options") as Control
	var err := ""
	if options == null:
		err = "Title needs the options screen: drag scenes/options.tscn onto Title"
	else:
		button.grab_focus()
		await _press_action(&"ui_accept")
		if not options.visible:
			err = "pressing Options didn't open the options screen"
		else:
			# Master is focused first; down to Music, then two steps quieter.
			await _press_action(&"ui_down")
			await _press_action(&"ui_left")
			await _press_action(&"ui_left")
			var music: float = _settings().volumes[&"Music"]
			var bus_volume := AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(&"Music"))
			await _press_action(&"ui_cancel")
			var config := ConfigFile.new()
			config.load(TEST_SETTINGS)
			if not is_equal_approx(music, 0.7) or not is_equal_approx(bus_volume, 0.7):
				err = "two presses left on Music set it to %.2f (bus %.2f), expected 0.70" % [music, bus_volume]
			elif options.visible:
				err = "ui_cancel didn't close the options screen"
			elif not is_equal_approx(float(config.get_value("audio", "Music", -1.0)), 0.7):
				err = "closing Options didn't save Music 0.7 to settings.cfg"
			else:
				err = _expect_focus(button, "after the options screen closes")
	_close(title)
	_restore_settings(saved)
	return err


func test_s07_pause_menu_opens_options() -> Variant:
	if _settings() == null:
		return "there is no Settings autoload"
	var saved := _use_test_settings()
	var world := await _open_world()
	await _press_action(&"pause")
	var button := world.get_node("PauseMenu/Dim/Panel/Menu/Options") as Button
	var options := world.get_node_or_null("PauseMenu/Options") as Control
	var err := ""
	if options == null:
		err = "PauseMenu needs the options screen: drag scenes/options.tscn onto PauseMenu"
	else:
		button.grab_focus()
		await _press_action(&"ui_accept")
		var opened := options.visible
		await _press_action(&"ui_cancel")
		if not opened:
			err = "Options in the pause menu didn't open the options screen"
		elif options.visible or not get_tree().paused:
			err = "ui_cancel must close only the options screen, and the game stay paused"
		else:
			err = _expect_focus(button, "back in the pause menu")
	_close_world(world)
	_restore_settings(saved)
	return err


func test_s07_music_and_sounds_on_their_buses() -> Variant:
	for scene_path: String in [TITLE_SCENE, WORLD_SCENE]:
		var scene := (load(scene_path) as PackedScene).instantiate()
		var music := scene.get_node_or_null("Music") as AudioStreamPlayer
		var err := ""
		if music == null or music.stream == null or not music.autoplay:
			err = "%s needs a Music AudioStreamPlayer playing music_town.wav, with Autoplay on" % scene_path
		elif music.bus != &"Music":
			err = "%s's Music plays on the %s bus, expected Music" % [scene_path, music.bus]
		scene.free()
		if err != "":
			return err
	var title := await _open_title()
	var sound_bus := ""
	for child in title.get_node("Menu").get_children():
		if child is AudioStreamPlayer:
			sound_bus = (child as AudioStreamPlayer).bus
	_close(title)
	return "" if sound_bus == "SFX" else "the menu sounds play on '%s', expected SFX" % sound_bus


# Large text doubles the menus; everything must still fit on the 320x180
# screen, and the options list must not need to scroll sideways.
func test_s07_large_text_fits() -> Variant:
	if _settings() == null:
		return "there is no Settings autoload"
	var saved := _use_test_settings()
	_settings().large_text = true
	_settings().apply()
	var err := ""
	var title := await _open_title()
	err = await _fits(title, "the title")
	if err == "":
		(title.get_node("Options") as Control).call("open")
		err = await _fits(title.get_node("Options"), "the options screen")
	_close(title)
	if err == "":
		var world := await _open_world()
		await _press_action(&"pause")
		err = await _fits(world.get_node("PauseMenu/Dim"), "the pause menu")
		_close_world(world)
	_restore_settings(saved)
	return err


func _fits(root: Node, what: String) -> String:
	await get_tree().process_frame
	await get_tree().process_frame
	var screen := Rect2(Vector2.ZERO, Vector2(320, 180))
	for node in _all_nodes(root):
		var control := node as Control
		if control == null or not control.is_visible_in_tree() or _inside_scroll(control):
			continue
		var rect := control.get_global_rect().grow(-0.5)
		if not screen.encloses(rect):
			return "with large text, %s's %s (%s) goes off the screen" % [what, control.name, rect]
		if control is ScrollContainer:
			var content := control.get_child(0) as Control
			if content.size.x > control.size.x + 0.5:
				return "with large text, %s is wider than its scroll box" % what
	return ""


func _inside_scroll(control: Control) -> bool:
	var up := control.get_parent()
	while up != null:
		if up is ScrollContainer:
			return true
		up = up.get_parent()
	return false


func _all_nodes(root: Node) -> Array[Node]:
	var out: Array[Node] = [root]
	for child in root.get_children():
		out.append_array(_all_nodes(child))
	return out


func _settings() -> Node:
	return get_tree().root.get_node_or_null("Settings")


# Points Settings at a test file with the default options, so tests never
# read or change the player's own settings.cfg. Returns what to put back.
func _use_test_settings() -> Dictionary:
	var settings := _settings()
	var saved := {
		"path": settings.path, "volumes": settings.volumes.duplicate(),
		"fullscreen": settings.fullscreen, "large_text": settings.large_text,
	}
	settings.path = TEST_SETTINGS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	for bus: StringName in [&"Master", &"Music", &"SFX"]:
		settings.volumes[bus] = 1.0 if bus == &"Master" else 0.8
	settings.fullscreen = false
	settings.large_text = false
	settings.apply()
	return saved


func _restore_settings(saved: Dictionary) -> void:
	var settings := _settings()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	settings.path = saved["path"]
	var volumes: Dictionary = saved["volumes"]
	for bus: StringName in volumes:
		settings.volumes[bus] = volumes[bus]
	settings.fullscreen = saved["fullscreen"]
	settings.large_text = saved["large_text"]
	settings.apply()


# Step 8: save slots ------------------------------------------------------

const TEST_SAVES := "user://test_saves"


func test_s08_slot_round_trip() -> Variant:
	var game := _game()
	if game == null:
		return "there is no Game autoload"
	var saved := _use_test_saves()
	game.new_run(2)
	game.state["courier"] = [12.0, 34.0]
	var error: Error = game.save_run()
	var file: Dictionary = _read_json(TEST_SAVES + "/slot_2.json")
	game.new_run(1)
	var loaded: bool = game.load_run(2)
	var err := ""
	if error != OK:
		err = "save_run() returned %s" % error_string(error)
	elif file.get("version") != 1.0 or file.get("state") is not Dictionary:
		err = "slot_2.json must hold a version of 1 and the state, found %s" % file
	elif not loaded or game.slot != 2 or game.state.get("courier") != [12.0, 34.0]:
		err = "load_run(2) gave %s, slot %d, state %s; expected true, 2, courier [12, 34]" % [
				loaded, game.slot, game.state]
	elif FileAccess.file_exists(TEST_SAVES + "/slot_2.json.tmp"):
		err = "slot_2.json.tmp is still there after the save"
	_restore_saves(saved)
	return err


# A save from an earlier version or build lacks keys added since: it still
# loads, and each missing key takes its default. A later version's save, or
# one with no version, counts as broken.
func test_s08_older_save_loads_with_defaults() -> Variant:
	var game := _game()
	if game == null:
		return "there is no Game autoload"
	var saved := _use_test_saves()
	_write(TEST_SAVES + "/slot_1.json", '{"version": 1, "state": {}}')
	_write(TEST_SAVES + "/slot_2.json", '{"version": %d, "state": {}}' % (game.VERSION + 1))
	_write(TEST_SAVES + "/slot_3.json", '{"state": {}}')
	var err := ""
	if not game.load_run(1):
		err = "a version 1 save with an empty state didn't load"
	else:
		var defaults: Dictionary = game.default_state()
		for key: Variant in defaults:
			if not game.state.has(key):
				err = "after loading an old save, the state has no '%s'" % key
	if err == "" and game.load_run(2):
		err = "a save from a later version loaded; it must count as broken"
	elif err == "" and game.load_run(3):
		err = "a save with no version loaded; it must count as broken"
	_restore_saves(saved)
	return err


func test_s08_tmp_never_replaces_good_save() -> Variant:
	var game := _game()
	if game == null:
		return "there is no Game autoload"
	var saved := _use_test_saves()
	game.state["courier"] = [1.0, 2.0]
	game.save_run()
	# A save cut off halfway, as a crash or a pulled plug leaves it.
	_write(TEST_SAVES + "/slot_1.json.tmp", '{"version": 1, "state": {"cour')
	var err := ""
	if not game.load_run(1) or game.state.get("courier") != [1.0, 2.0]:
		err = "a half-written slot_1.json.tmp got in the way of the good save"
	else:
		game.state["courier"] = [3.0, 4.0]
		var error: Error = game.save_run()
		game.load_run(1)
		if error != OK or game.state.get("courier") != [3.0, 4.0]:
			err = "saving over a leftover .tmp failed (%s)" % error_string(error)
	_restore_saves(saved)
	return err


func test_s08_broken_main_falls_back_to_bak() -> Variant:
	var game := _game()
	if game == null:
		return "there is no Game autoload"
	var saved := _use_test_saves()
	var main := TEST_SAVES + "/slot_1.json"
	game.state["courier"] = [1.0, 2.0]
	game.save_run()
	game.state["courier"] = [3.0, 4.0]
	game.save_run()
	var err := ""
	if _read_json(main + ".bak").get("state", {}).get("courier") != [1.0, 2.0]:
		err = "the second save didn't keep the first as slot_1.json.bak"
	if err == "":
		_write(main, "{ broken")
		if not game.load_run(1) or game.state.get("courier") != [1.0, 2.0]:
			err = "with slot_1.json broken, load_run didn't load slot_1.json.bak"
		elif game.saved_at(1) == "":
			err = "with slot_1.json broken but a good .bak, the slot shows as empty"
	if err == "":
		# Saving over a broken main file keeps the good backup.
		game.state["courier"] = [5.0, 6.0]
		game.save_run()
		if _read_json(main + ".bak").get("state", {}).get("courier") != [1.0, 2.0]:
			err = "saving over a broken slot_1.json replaced the good .bak with it"
	if err == "":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(main))
		if not game.load_run(1) or game.state.get("courier") != [1.0, 2.0]:
			err = "with slot_1.json missing, load_run didn't load slot_1.json.bak"
	_restore_saves(saved)
	return err


func test_s08_continue_enabled_with_a_save() -> Variant:
	var game := _game()
	if game == null:
		return "there is no Game autoload"
	var saved := _use_test_saves()
	game.new_run(3)
	game.save_run()
	var title := await _open_title()
	var button := title.get_node("Menu/Continue") as Button
	var err := ""
	if button.disabled or button.focus_mode == Control.FOCUS_NONE:
		err = "with a save in slot 3, Continue must be enabled"
	_close(title)
	_restore_saves(saved)
	return err


func test_s08_new_game_picks_a_slot() -> Variant:
	var game := _game()
	if game == null:
		return "there is no Game autoload"
	var saved := _use_test_saves()
	var title := await _open_title()
	var picker := title.get_node_or_null("SlotPicker") as Control
	var err := ""
	if picker == null:
		err = "Title needs the slot picker: drag scenes/slot_picker.tscn onto Title"
	else:
		await _press_action(&"ui_accept")
		if not picker.visible:
			err = "New Game didn't open the slot picker"
		else:
			err = _expect_focus(picker.get_node("Panel/Menu/Slot1"), "when the slot picker opens")
		if err == "":
			await _press_action(&"ui_cancel")
			if picker.visible:
				err = "ui_cancel didn't close the slot picker"
			else:
				err = _expect_focus(title.get_node("Menu/NewGame"), "after the slot picker closes")
		if err == "":
			await _press_action(&"ui_accept")
			await _press_action(&"ui_down")
			await _press_action(&"ui_accept")
			await get_tree().create_timer(0.5).timeout
			var current := get_tree().current_scene
			var opened := current.scene_file_path if current else "nothing"
			if opened != WORLD_SCENE:
				err = "picking Slot 2 opened %s, expected %s" % [opened, WORLD_SCENE]
			elif game.slot != 2:
				err = "picking Slot 2 started a run in slot %d" % game.slot
			if current != title:
				_close(current)
	_close(title)
	_restore_saves(saved)
	return err


func test_s08_continue_loads_the_save() -> Variant:
	var game := _game()
	if game == null:
		return "there is no Game autoload"
	var saved := _use_test_saves()
	game.new_run(3)
	game.state["courier"] = [100.0, 200.0]
	game.save_run()
	game.new_run(1)
	var title := await _open_title()
	var picker := title.get_node("SlotPicker") as Control
	(title.get_node("Menu/Continue") as Button).grab_focus()
	await _press_action(&"ui_accept")
	var err := ""
	var slots: Array[Button] = []
	for n in 3:
		slots.append(picker.get_node("Panel/Menu/Slot%d" % (n + 1)))
	if not picker.visible:
		err = "Continue didn't open the slot picker"
	elif not slots[0].disabled or not slots[1].disabled or slots[2].disabled:
		err = "to continue, only Slot 3 (the one with a save) may be enabled"
	else:
		err = _expect_focus(slots[2], "when the slot picker opens to continue")
	if err == "":
		await _press_action(&"ui_accept")
		await get_tree().create_timer(0.5).timeout
		var current := get_tree().current_scene
		var courier := _courier_in(current) if current else null
		if courier == null:
			err = "picking Slot 3 didn't open the world"
		elif courier.position != Vector2(100, 200):
			err = "the courier starts at %s, expected the saved (100, 200)" % courier.position
		if current != title:
			_close(current)
	_close(title)
	_restore_saves(saved)
	return err


func test_s08_pause_save_writes_the_slot() -> Variant:
	var game := _game()
	if game == null:
		return "there is no Game autoload"
	var saved := _use_test_saves()
	game.new_run(2)
	var world := await _open_world()
	_courier_in(world).position = Vector2(150, 200)
	await _press_action(&"pause")
	var save := world.get_node("PauseMenu/Dim/Panel/Menu/Save") as Button
	var err := ""
	if save.disabled:
		err = "the pause menu's Save is still disabled"
	else:
		save.grab_focus()
		await _press_action(&"ui_accept")
		var file: Dictionary = _read_json(TEST_SAVES + "/slot_2.json")
		var heading := (world.get_node("PauseMenu/Dim/Panel/Menu/Heading") as Label).text
		if file.get("state", {}).get("courier") != [150.0, 200.0]:
			err = "Save didn't write the courier's position (150, 200) to slot_2.json: %s" % file
		elif heading != "Saved":
			err = "after saving, the heading says '%s', expected 'Saved'" % heading
		elif not get_tree().paused:
			err = "saving must leave the game paused"
	_close_world(world)
	_restore_saves(saved)
	return err


func test_s08_slot_picker_fits_large_text() -> Variant:
	if _settings() == null or _game() == null:
		return "there is no Settings or Game autoload"
	var saved_settings := _use_test_settings()
	var saved := _use_test_saves()
	_game().save_run()
	_settings().large_text = true
	_settings().apply()
	var title := await _open_title()
	(title.get_node("SlotPicker") as Control).call("open", false)
	var err := await _fits(title.get_node("SlotPicker"), "the slot picker")
	_close(title)
	_restore_saves(saved)
	_restore_settings(saved_settings)
	return err


func _game() -> Node:
	return get_tree().root.get_node_or_null("Game")


# Points Game at an empty test folder and a new run in slot 1, so tests never
# read or change the player's own saves. Returns what to put back; before
# step 8 there is no Game and nothing to do.
func _use_test_saves() -> Dictionary:
	var game := _game()
	if game == null:
		return {}
	var saved := {"save_dir": game.save_dir, "slot": game.slot, "state": game.state}
	game.save_dir = TEST_SAVES
	_remove_test_saves()
	game.new_run(1)
	return saved


func _restore_saves(saved: Dictionary) -> void:
	var game := _game()
	if game == null:
		return
	_remove_test_saves()
	game.save_dir = saved["save_dir"]
	game.slot = saved["slot"]
	game.state = saved["state"]


func _remove_test_saves() -> void:
	var dir := ProjectSettings.globalize_path(TEST_SAVES)
	if not DirAccess.dir_exists_absolute(dir):
		return
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))
	DirAccess.remove_absolute(dir)


func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if data is Dictionary else {}
