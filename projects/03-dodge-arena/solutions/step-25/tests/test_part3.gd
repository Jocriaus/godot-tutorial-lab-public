# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 20 to 22): rumble and controller events.
# Godot records a rumble's strength even with no controller connected, and a
# script may emit Input.joy_connection_changed, so none of these tests needs
# a controller. They use device 3, which is nobody's first controller.
extends Node

const ARENA_SCENE := "res://scenes/arena.tscn"
const SHOT_SCENE := "res://scenes/shot.tscn"
const TURRET_SCENE := "res://scenes/turret.tscn"
const TEST_SAVES := "user://test_saves"
const PAD := 3


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Input from the test controller: a face button, pressed and let go.
func _use_pad(pad := PAD) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.device = pad
		event.button_index = JOY_BUTTON_Y
		event.pressed = pressed
		Input.parse_input_event(event)
		await get_tree().process_frame


# Input from the keyboard: a key that no action uses.
func _use_keyboard() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.device = InputEvent.DEVICE_ID_KEYBOARD
		event.physical_keycode = KEY_F9
		event.pressed = pressed
		Input.parse_input_event(event)
		await get_tree().process_frame


# The test controller's rumble as Godot recorded it: (weak, strong).
func _rumble(pad := PAD) -> Vector2:
	return Input.get_joy_vibration_strength(pad)


func _calm() -> void:
	Input.stop_joy_vibration(PAD)
	get_tree().root.get_node("Rumble").set(&"device", -1)


func _fresh_run() -> Dictionary:
	var saves := get_tree().root.get_node("Saves")
	var saved := {"dir": saves.get(&"save_dir"), "slot": saves.get(&"slot"), "state": saves.get(&"state")}
	saves.set(&"save_dir", TEST_SAVES)
	_clear_test_saves()
	saves.call(&"new_run", 1)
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


# The arena with no wave rising, so only the test's own shots fly.
func _open_quiet_arena() -> Node2D:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate() as Node2D
	add_child(arena)
	await _wait_physics(2)
	(arena.get_node("SpawnTimer") as Timer).stop()
	return arena


# Fires a shot at the fighter from beside them and waits for it to land.
func _hit_fighter(arena: Node) -> void:
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
	arena.get_node("Field/Actors/Shots").add_child(shot)
	shot.position = fighter.position + Vector2(14, -3)
	shot.call(&"launch", Vector2.LEFT)
	await _wait_physics(10)


# Step 20: hit rumble -----------------------------------------------------

func test_s20_rumble_autoload() -> Variant:
	var setting := _autoload_path("Rumble")
	if setting != "res://scripts/rumble.gd":
		return "autoload Rumble is '%s', expected res://scripts/rumble.gd" % setting
	return ""


func test_s20_remembers_the_last_device() -> Variant:
	var rumble := get_tree().root.get_node("Rumble")
	await _use_pad()
	var after_pad: int = rumble.get(&"device")
	await _use_keyboard()
	var after_keys: int = rumble.get(&"device")
	await _use_pad(1)
	var after_other: int = rumble.get(&"device")
	_calm()
	if after_pad != PAD or after_keys != -1 or after_other != 1:
		return "Rumble.device was %d after controller %d, %d after the keyboard and %d after controller 1; expected %d, -1, 1" % [
				after_pad, PAD, after_keys, after_other, PAD]
	return ""


## Each named pulse: its weak and strong motor strengths.
const PULSES: Dictionary[StringName, Vector2] = {
	&"hurt": Vector2(0.4, 0.8),
	&"knocked_out": Vector2(0.6, 1.0),
	&"turret_down": Vector2(0.2, 0.6),
	&"deflect": Vector2(0.3, 0.0),
}


# Step 21 scales these by the Rumble option; at Full they are as written.
func test_s20_named_pulses() -> Variant:
	var rumble := get_tree().root.get_node("Rumble")
	await _use_pad()
	var err := ""
	for pulse in PULSES:
		Input.stop_joy_vibration(PAD)
		rumble.call(pulse)
		if not _rumble().is_equal_approx(PULSES[pulse]):
			err = "Rumble.%s() set the motors to %s, expected %s" % [pulse, _rumble(), PULSES[pulse]]
			break
	_calm()
	return err


func test_s20_nothing_after_keyboard_input() -> Variant:
	var rumble := get_tree().root.get_node("Rumble")
	await _use_pad()
	await _use_keyboard()
	Input.stop_joy_vibration(PAD)
	rumble.call(&"hurt")
	var strength := _rumble()
	_calm()
	return "" if strength == Vector2.ZERO else "after keyboard input a pulse still rumbled controller %d: %s" % [PAD, strength]


func test_s20_a_hit_rumbles_the_controller_in_use() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	await _use_pad()
	Input.stop_joy_vibration(PAD)
	await _hit_fighter(arena)
	var hit := _rumble()
	get_tree().root.get_node("Game").call(&"set_health", 1)
	await _wait_physics(62)
	Input.stop_joy_vibration(PAD)
	await _hit_fighter(arena)
	var out := _rumble()
	arena.free()
	get_tree().paused = false
	_restore_saves(saved)
	_calm()
	if not hit.is_equal_approx(Vector2(0.4, 0.8)):
		return "a hit rumbled the controller at %s, expected (0.4, 0.8)" % hit
	if not out.is_equal_approx(Vector2(0.6, 1.0)):
		return "the knock-out rumbled the controller at %s, expected (0.6, 1)" % out
	return ""


func test_s20_deflect_and_turret_down_rumble() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	await _use_pad()
	Input.stop_joy_vibration(PAD)
	(arena.get_node("Field/Actors/Fighter") as Node).emit_signal(&"deflected")
	var deflect := _rumble()
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate() as Node2D
	turret.position = Vector2(104, 41)
	turret.connect(&"destroyed", Callable(arena, &"_on_turret_destroyed"))
	arena.get_node("Field/Actors").add_child(turret)
	await _wait_physics(2)
	Input.stop_joy_vibration(PAD)
	(turret.get_node("Hurtbox") as Area2D).call(&"take_hit", 9)
	var down := _rumble()
	arena.free()
	get_tree().paused = false
	_restore_saves(saved)
	_calm()
	if not deflect.is_equal_approx(Vector2(0.3, 0.0)):
		return "a deflect rumbled the controller at %s, expected (0.3, 0)" % deflect
	if not down.is_equal_approx(Vector2(0.2, 0.6)):
		return "a destroyed turret rumbled the controller at %s, expected (0.2, 0.6)" % down
	return ""


# Step 21: rumble in Options ----------------------------------------------

const TEST_SETTINGS := "user://test_settings.cfg"


# Puts the Rumble option back to Full and the settings file where it was.
func _restore_settings(saved_path: String) -> void:
	var settings := get_tree().root.get_node("Settings")
	settings.set(&"rumble", 1.0)
	settings.set(&"path", saved_path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))


func test_s21_rumble_setting_scales_the_pulse() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var rumble := get_tree().root.get_node("Rumble")
	await _use_pad()
	var got: Array[Vector2] = []
	for level: float in [1.0, 0.5, 0.0]:
		settings.set(&"rumble", level)
		Input.stop_joy_vibration(PAD)
		rumble.call(&"hurt")
		got.append(_rumble())
	settings.set(&"rumble", 1.0)
	_calm()
	var want: Array[Vector2] = [Vector2(0.4, 0.8), Vector2(0.2, 0.4), Vector2.ZERO]
	for i in want.size():
		if not got[i].is_equal_approx(want[i]):
			return "at Full, Low and Off a hit rumbles at %s, expected %s" % [got, want]
	return ""


func test_s21_rumble_setting_is_saved() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved_path: String = settings.get(&"path")
	settings.set(&"path", TEST_SETTINGS)
	settings.set(&"rumble", 0.5)
	settings.call(&"save_settings")
	settings.set(&"rumble", 1.0)
	settings.call(&"load_settings")
	var loaded: float = settings.get(&"rumble")
	var config := ConfigFile.new()
	config.load(TEST_SETTINGS)
	var in_file: Variant = config.get_value("controller", "rumble", null)
	_restore_settings(saved_path)
	if not is_equal_approx(loaded, 0.5) or in_file != 0.5:
		return "after saving Low and loading, Settings.rumble is %s and the file holds %s; expected 0.5 and 0.5" % [loaded, in_file]
	return ""


func test_s21_options_steps_through_full_off_low() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved_path: String = settings.get(&"path")
	settings.set(&"path", TEST_SETTINGS)
	var options := (load("res://shell/options.tscn") as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	options.call(&"open")
	var button := options.get_node_or_null("Panel/Scroll/Menu/Rumble") as Button
	var test := options.get_node_or_null("Panel/Scroll/Menu/RumbleTest") as Button
	var err := ""
	if button == null or test == null:
		err = "Options needs the buttons Rumble and RumbleTest in its Menu"
	else:
		var texts: Array[String] = [button.text]
		var levels: Array[float] = []
		for i in 3:
			button.pressed.emit()
			texts.append(button.text)
			levels.append(settings.get(&"rumble"))
		if texts != ["Rumble: Full", "Rumble: Off", "Rumble: Low", "Rumble: Full"] or levels != [0.0, 0.5, 1.0]:
			err = "three presses took the button through %s with settings %s; expected Full, Off, Low, Full" % [texts, levels]
		# No controller is connected while the tests run.
		elif Input.get_connected_joypads().is_empty() and (not button.disabled or not test.disabled):
			err = "with no controller connected, Rumble and Test rumble must be greyed out"
	# Let the buttons' confirm sound end: freed while it plays, it would
	# be reported as a leak when the tests quit.
	await get_tree().create_timer(0.6).timeout
	options.free()
	_restore_settings(saved_path)
	return err


# Step 22: pause when the controller disconnects --------------------------

func _heading(arena: Node) -> String:
	return (arena.get_node("PauseMenu/Dim/Panel/Menu/Heading") as Label).text


func test_s22_losing_the_controller_in_use_pauses() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var rumble := get_tree().root.get_node("Rumble")
	var pause := arena.get_node("PauseMenu") as CanvasLayer
	await _use_pad()
	rumble.call(&"hurt")
	Input.joy_connection_changed.emit(PAD, false)
	await get_tree().process_frame
	var paused := get_tree().paused and pause.visible
	var heading := _heading(arena)
	var still := _rumble()
	var device: int = rumble.get(&"device")
	# Plugging it back in resumes nothing.
	Input.joy_connection_changed.emit(PAD, true)
	await get_tree().process_frame
	var waits := get_tree().paused and pause.visible
	# Resume says Paused again next time.
	pause.call(&"close")
	pause.call(&"open")
	var plain := _heading(arena)
	pause.call(&"close")
	get_tree().paused = false
	await get_tree().create_timer(0.6).timeout
	arena.free()
	_restore_saves(saved)
	_calm()
	if not paused or heading != "Controller disconnected":
		return "unplugging the controller in use must pause under 'Controller disconnected' (paused %s, heading '%s')" % [paused, heading]
	if still != Vector2.ZERO or device != -1:
		return "the unplugged controller must stop rumbling and stop being the one in use (rumble %s, device %d)" % [still, device]
	if not waits:
		return "plugging the controller back in must not resume the game"
	if plain != "Paused":
		return "an ordinary pause must say 'Paused' again, not '%s'" % plain
	return ""


func test_s22_another_controller_changes_nothing() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	await _use_pad()
	Input.joy_connection_changed.emit(PAD + 1, false)
	await get_tree().process_frame
	var with_pad := get_tree().paused
	# With the keyboard in use, no controller's loss pauses.
	await _use_keyboard()
	Input.joy_connection_changed.emit(PAD, false)
	await get_tree().process_frame
	var with_keys := get_tree().paused
	get_tree().paused = false
	await get_tree().create_timer(0.6).timeout
	arena.free()
	_restore_saves(saved)
	_calm()
	if with_pad or with_keys:
		return "the game paused when a controller that wasn't in use disconnected (other controller: %s, keyboard in use: %s)" % [with_pad, with_keys]
	return ""


# The end screen has already paused the game: the pause menu stays shut.
func test_s22_no_pause_menu_over_the_end_screen() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	await _use_pad()
	(arena.get_node("EndScreen") as CanvasLayer).call(&"open", "Knocked out", "Wave 1", "Retry")
	Input.joy_connection_changed.emit(PAD, false)
	await get_tree().process_frame
	var menu_open := (arena.get_node("PauseMenu") as CanvasLayer).visible
	get_tree().paused = false
	await get_tree().create_timer(0.6).timeout
	arena.free()
	_restore_saves(saved)
	_calm()
	return "" if not menu_open else "the pause menu opened over the end screen"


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
