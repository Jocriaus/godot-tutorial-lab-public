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
