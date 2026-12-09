# SPDX-License-Identifier: MIT
# Tests for Part 4 (steps 28 to 30): controller layouts. Which brand of
# controller the player has, its glyphs, and remaps that survive a restart.
# No controller need be plugged in: the brands are checked from the names
# and vendor IDs real pads give.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const CONTROLS_SCENE := "res://shell/controls.tscn"
const HUD_SCRIPT := "res://scripts/hud.gd"

# The brands, as Prompts.Brand numbers them.
const UNKNOWN := 0
const XBOX := 1
const PLAYSTATION := 2
const NINTENDO := 3


func _prompts() -> Node:
	return get_node("/root/Prompts")


# Puts Prompts back as it was before a test picked up a pretend controller.
func _forget_pad() -> void:
	if _prompts().has_method(&"note_pad"):
		_prompts().call(&"note_pad", -1, "", {})


# Step 28: which controller is this? ------------------------------------------

# Names and vendor IDs as controllers give them: some systems send the ID
# as a number, some as text, and some send none.
const SAMPLES := [
	["Xbox Series Controller", {"vendor_id": "1118", "product_id": "2834"}, XBOX],
	["XInput Gamepad", {"xinput_index": 0}, XBOX],
	["PS5 Controller", {"vendor_id": "1356", "product_id": "3302"}, PLAYSTATION],
	["PS4 Controller", {"vendor_id": 1356}, PLAYSTATION],
	["DualSense Wireless Controller", {}, PLAYSTATION],
	["Nintendo Switch Pro Controller", {"vendor_id": "1406", "product_id": "8201"}, NINTENDO],
	["Pro Controller", {"vendor_id": "1406"}, NINTENDO],
	["PowerA Switch Wired Controller", {"vendor_id": "8406"}, NINTENDO],
	["USB Gamepad", {"vendor_id": "121", "product_id": "6"}, UNKNOWN],
	["", {}, UNKNOWN],
]


func test_s28_brands_from_names_and_makers() -> Variant:
	if not _prompts().has_method(&"brand_of"):
		return "Prompts needs a brand_of(joy_name, info) function"
	for sample: Array in SAMPLES:
		var got := int(_prompts().call(&"brand_of", sample[0], sample[1]))
		if got != sample[2]:
			return "'%s' with %s should be brand %d; brand_of gave %d" % [sample[0], sample[1], sample[2], got]
	return ""


func test_s28_the_last_controller_used_sets_the_brand() -> Variant:
	if not _prompts().has_method(&"note_pad"):
		return "Prompts needs note_pad(device, joy_name, info)"
	var heard: Array[int] = [0]
	var count := func() -> void: heard[0] += 1
	_prompts().connect(&"pad_changed", count)
	_prompts().call(&"note_pad", 2, "PS4 Controller", {"vendor_id": "1356"})
	var err := ""
	if int(_prompts().get(&"pad")) != 2 or int(_prompts().get(&"brand")) != PLAYSTATION:
		err = "after a PS4 Controller as device 2, pad is %s and brand %s" % [_prompts().get(&"pad"), _prompts().get(&"brand")]
	elif _prompts().call(&"pad_text") != "PlayStation (PS4 Controller)":
		err = "pad_text() gave '%s'; expected 'PlayStation (PS4 Controller)'" % _prompts().call(&"pad_text")
	else:
		_prompts().call(&"note_pad", 2, "PS4 Controller", {"vendor_id": "1356"})
		if heard[0] != 1:
			err = "the same controller again should not emit pad_changed; it was emitted %d times" % heard[0]
		else:
			_prompts().call(&"note_pad", 0, "Xbox Wireless Controller", {})
			if int(_prompts().get(&"brand")) != XBOX or heard[0] != 2:
				err = "picking up an Xbox pad should switch the brand to Xbox and emit pad_changed"
	_prompts().disconnect(&"pad_changed", count)
	_forget_pad()
	if err == "" and _prompts().call(&"pad_text") != "none yet":
		err = "with no controller pad_text() should say 'none yet', not '%s'" % _prompts().call(&"pad_text")
	return err


# Every input event says which device sent it (Godot 4.7).
func test_s28_a_controller_event_names_its_device() -> Variant:
	if not _prompts().has_method(&"note_pad"):
		return "Prompts needs note_pad(device, joy_name, info)"
	var press := InputEventJoypadButton.new()
	press.device = 5
	press.button_index = JOY_BUTTON_MISC1
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	var release := press.duplicate() as InputEventJoypadButton
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame
	var err := ""
	if int(_prompts().get(&"pad")) != 5:
		err = "a button from device 5 should make it the controller used last; pad is %s" % _prompts().get(&"pad")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F12
	key.device = InputEvent.DEVICE_ID_KEYBOARD
	key.pressed = true
	Input.parse_input_event(key)
	await get_tree().process_frame
	key.pressed = false
	Input.parse_input_event(key)
	await get_tree().process_frame
	if err == "" and int(_prompts().get(&"pad")) != 5:
		err = "a key press should leave the controller used last alone; pad became %s" % _prompts().get(&"pad")
	_forget_pad()
	return err


func test_s28_controls_names_the_controller() -> Variant:
	var controls := (load(CONTROLS_SCENE) as PackedScene).instantiate() as Control
	add_child(controls)
	var label := controls.get_node_or_null("Panel/Scroll/Menu/Pad") as Label
	var err := ""
	if label == null:
		err = "the Controls screen needs a Pad label above its Grid"
	else:
		controls.call(&"open")
		if label.text != "Controller used last: none yet":
			err = "with no controller the Pad label reads '%s'" % label.text
		else:
			_prompts().call(&"note_pad", 1, "DualSense Wireless Controller", {"vendor_id": "1356"})
			if label.text != "Controller used last: PlayStation (DualSense Wireless Controller)":
				err = "with a DualSense picked up while the screen shows, the label reads '%s'" % label.text
	_forget_pad()
	controls.free()
	return err


func test_s28_the_light_bar_shows_the_hearts() -> Variant:
	var hud := load(HUD_SCRIPT) as Script
	if not "light_for" in hud.get_script_method_list().map(func(m: Dictionary) -> String: return m.name):
		return "hud.gd needs a light_for(health) function"
	var full: Color = hud.call(&"light_for", 5)
	var one: Color = hud.call(&"light_for", 1)
	var middle: Color = hud.call(&"light_for", 3)
	var none: Color = hud.call(&"light_for", 0)
	if not (full.g > 0.9 and full.r < 0.1):
		return "with every heart the light should be green; it is %s" % full
	if not (one.r > 0.9 and one.g < 0.1):
		return "with one heart left the light should be red; it is %s" % one
	if not (middle.r > 0.9 and middle.g > 0.9 and middle.b < 0.1):
		return "with three hearts the light should be yellow; it is %s" % middle
	if none != Color.BLACK:
		return "with no hearts the light should be off (black); it is %s" % none
	return ""


# Step 29: glyphs for each brand ----------------------------------------------

const OPTIONS_SCENE := "res://shell/options.tscn"
const BRAND_SHEET := "res://assets/ui/prompt_glyphs_brands.png"

# What each brand prints on the bottom, right, left and top buttons, the
# left shoulder and Start.
const PRINTED := {
	XBOX: ["A", "B", "X", "Y", "LB", "Menu"],
	PLAYSTATION: ["Cross", "Circle", "Square", "Triangle", "L1", "Options"],
	NINTENDO: ["B", "A", "Y", "X", "L", "+"],
}
const BUTTONS: Array[JoyButton] = [
	JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_START,
]


func _settings() -> Node:
	return get_node("/root/Settings")


# Puts the two step 29 options back to Auto, and the menus' buttons with them.
func _auto_prompts() -> void:
	_settings().set(&"prompt_style", 0)
	_settings().set(&"menu_confirm", 0)
	if _prompts().has_method(&"apply_menu_confirm"):
		_prompts().call(&"apply_menu_confirm")


# The controller buttons bound to an action.
func _buttons(action: StringName) -> Array[int]:
	var found: Array[int] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			found.append((event as InputEventJoypadButton).button_index)
	return found


func test_s29_each_brand_names_its_buttons() -> Variant:
	if not &"prompt_style" in _settings():
		return "Settings needs a prompt_style: 0 Auto, 1 Xbox, 2 PlayStation, 3 Nintendo"
	var err := ""
	for style: int in PRINTED:
		_settings().set(&"prompt_style", style)
		for i in BUTTONS.size():
			var got: String = _prompts().call(&"button_name", BUTTONS[i])
			if got != PRINTED[style][i] and err == "":
				err = "with prompt_style %d, button %d should read '%s'; button_name gave '%s'" % [style, BUTTONS[i], PRINTED[style][i], got]
	_auto_prompts()
	return err


func test_s29_glyphs_come_from_the_brand_row() -> Variant:
	var err := ""
	# Nintendo's bottom button (B), PlayStation's top (the triangle), Xbox's RB.
	var cases := [
		[NINTENDO, JOY_BUTTON_A, Rect2(0, 24, 12, 12)],
		[PLAYSTATION, JOY_BUTTON_Y, Rect2(36, 12, 12, 12)],
		[XBOX, JOY_BUTTON_RIGHT_SHOULDER, Rect2(60, 0, 12, 12)],
	]
	for case: Array in cases:
		_settings().set(&"prompt_style", case[0])
		var glyph := _prompts().call(&"button_glyph", case[1]) as AtlasTexture
		if glyph == null or glyph.atlas == null or glyph.atlas.resource_path != BRAND_SHEET:
			err = "with prompt_style %d the glyph should come from %s" % [case[0], BRAND_SHEET]
		elif glyph.region != case[2]:
			err = "with prompt_style %d, button %d's glyph should be at %s, not %s" % [case[0], case[1], case[2], glyph.region]
		if err != "":
			break
	_auto_prompts()
	if err == "":
		# Auto, with no controller of a known brand: the course's own glyphs.
		var plain := _prompts().call(&"button_glyph", JOY_BUTTON_A) as AtlasTexture
		if plain == null or plain.atlas.resource_path == BRAND_SHEET:
			err = "on Auto with no known controller the glyphs should stay the course's prompt_glyphs.png"
	return err


func test_s29_auto_follows_the_controller() -> Variant:
	_auto_prompts()
	_prompts().call(&"note_pad", 1, "PS4 Controller", {"vendor_id": "1356"})
	var err := ""
	if _prompts().call(&"button_name", JOY_BUTTON_A) != "Cross":
		err = "on Auto after a PS4 Controller the bottom button should read 'Cross', not '%s'" % _prompts().call(&"button_name", JOY_BUTTON_A)
	_forget_pad()
	if err == "" and _prompts().call(&"button_name", JOY_BUTTON_A) != "A":
		err = "with the controller forgotten the bottom button should read 'A' again"
	return err


func test_s29_menu_confirm_swaps_accept_and_cancel() -> Variant:
	if not &"menu_confirm" in _settings():
		return "Settings needs a menu_confirm: 0 Auto, 1 Bottom, 2 Right"
	if not _prompts().has_method(&"apply_menu_confirm"):
		return "Prompts needs apply_menu_confirm()"
	var jump_before := _buttons(&"jump")
	var err := ""
	# [prompt_style, menu_confirm, the button that should confirm]
	var cases := [
		[XBOX, 2, JOY_BUTTON_B],
		[NINTENDO, 1, JOY_BUTTON_A],
		[NINTENDO, 0, JOY_BUTTON_B],
		[XBOX, 0, JOY_BUTTON_A],
	]
	for case: Array in cases:
		_settings().set(&"prompt_style", case[0])
		_settings().set(&"menu_confirm", case[1])
		_prompts().call(&"apply_menu_confirm")
		var other := JOY_BUTTON_A if case[2] == JOY_BUTTON_B else JOY_BUTTON_B
		if _buttons(&"ui_accept") != [case[2]] or _buttons(&"ui_cancel") != [other]:
			err = "prompt_style %d, menu_confirm %d: ui_accept should be button %d only and ui_cancel %d; they are %s and %s" % [case[0], case[1], case[2], other, _buttons(&"ui_accept"), _buttons(&"ui_cancel")]
			break
	if err == "" and _buttons(&"jump") != jump_before:
		err = "menu confirm must leave the game's own actions alone: jump went from %s to %s" % [jump_before, _buttons(&"jump")]
	_auto_prompts()
	return err


func test_s29_options_steps_through_the_choices_and_saves_them() -> Variant:
	var saved_path: String = _settings().get(&"path")
	_settings().set(&"path", "user://test_saves/settings.cfg")
	var options := (load(OPTIONS_SCENE) as PackedScene).instantiate() as Control
	add_child(options)
	var style := options.get_node_or_null("Panel/Scroll/Menu/PromptStyle") as Button
	var confirm := options.get_node_or_null("Panel/Scroll/Menu/MenuConfirm") as Button
	var err := ""
	if style == null or confirm == null:
		err = "Options needs PromptStyle and MenuConfirm buttons in its Menu, above Controls"
	else:
		_auto_prompts()
		options.call(&"open")
		if style.text != "Button prompts: Auto" or confirm.text != "Menu confirm: Auto (bottom)":
			err = "opened on Auto, the buttons read '%s' and '%s'" % [style.text, confirm.text]
		else:
			for i in 3:
				style.pressed.emit()
			confirm.pressed.emit()
			confirm.pressed.emit()
			if style.text != "Button prompts: Nintendo" or confirm.text != "Menu confirm: Right":
				err = "three presses of Button prompts and two of Menu confirm should give Nintendo and Right; they read '%s' and '%s'" % [style.text, confirm.text]
			else:
				options.call(&"close")
				var config := ConfigFile.new()
				config.load("user://test_saves/settings.cfg")
				if config.get_value("prompts", "style", -1) != 3 or config.get_value("prompts", "confirm", -1) != 2:
					err = "closing Options should save [prompts] style 3 and confirm 2 in settings.cfg"
				elif _buttons(&"ui_accept") != [JOY_BUTTON_B]:
					err = "after closing Options with Menu confirm Right, ui_accept should be the right button"
	options.free()
	_settings().set(&"path", saved_path)
	_auto_prompts()
	return err


# Step 30: remaps that survive a restart --------------------------------------

const TEST_SETTINGS := "user://test_saves/settings.cfg"


# Runs `check` with Settings saving to the test folder, then puts the
# player's options and the Input Map back as they were.
func _with_test_settings(check: Callable) -> String:
	var settings := _settings()
	var saved_path: String = settings.get(&"path")
	var saved_volumes: Dictionary = (settings.get(&"volumes") as Dictionary).duplicate()
	settings.set(&"path", TEST_SETTINGS)
	for suffix: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS + suffix))
	var err: String = await check.call()
	settings.set(&"path", saved_path)
	(settings.get(&"volumes") as Dictionary).merge(saved_volumes, true)
	InputMap.load_from_project_settings()
	_auto_prompts()
	return err


func _write_text(file_path: String, text: String) -> void:
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _volume(bus: StringName) -> float:
	return (_settings().get(&"volumes") as Dictionary)[bus]


func test_s30_saves_with_a_version_and_a_backup() -> Variant:
	return await _with_test_settings(func() -> String:
		_settings().call(&"save_settings")
		_settings().call(&"save_settings")
		var config := ConfigFile.new()
		if config.load(TEST_SETTINGS) != OK:
			return "save_settings() should write settings.cfg"
		if config.get_value("meta", "version", 0) != 1:
			return "settings.cfg needs [meta] version = 1; it has %s" % config.get_value("meta", "version", "none")
		if not FileAccess.file_exists(TEST_SETTINGS + ".bak"):
			return "saving over a good settings.cfg should keep it as settings.cfg.bak"
		if FileAccess.file_exists(TEST_SETTINGS + ".tmp"):
			return "settings.cfg.tmp should be renamed to settings.cfg, not left behind"
		return "")


func test_s30_a_broken_file_falls_back_to_the_backup() -> Variant:
	return await _with_test_settings(func() -> String:
		(_settings().get(&"volumes") as Dictionary)[&"Music"] = 0.3
		_settings().call(&"save_settings")
		_settings().call(&"save_settings")
		_write_text(TEST_SETTINGS, "[audio\nMusic=?? this file was cut short")
		(_settings().get(&"volumes") as Dictionary)[&"Music"] = 0.9
		_settings().call(&"load_settings")
		if not is_equal_approx(_volume(&"Music"), 0.3):
			return "with settings.cfg broken, load_settings() should read the .bak: Music should be 0.3, not %s" % _volume(&"Music")
		return "")


func test_s30_a_bad_value_keeps_the_others() -> Variant:
	return await _with_test_settings(func() -> String:
		_write_text(TEST_SETTINGS, '[meta]\nversion=1\n[audio]\nMaster=0.5\nMusic="loud"\n[keys]\njump="space"\nattack=[%d]\n' % KEY_U)
		(_settings().get(&"volumes") as Dictionary)[&"Music"] = 0.8
		_settings().call(&"load_settings")
		if not is_equal_approx(_volume(&"Master"), 0.5):
			return "Master saved as 0.5 should load as 0.5, not %s" % _volume(&"Master")
		if not is_equal_approx(_volume(&"Music"), 0.8):
			return "Music saved as text should keep 0.8; it became %s" % _volume(&"Music")
		var jump := _settings().call(&"bindings", &"jump", false) as Array
		if jump.is_empty():
			return "jump saved as text should keep the project's keys; it has none"
		var attack := _settings().call(&"bindings", &"attack", false) as Array
		if attack.size() != 1 or (attack[0] as InputEventKey).physical_keycode != KEY_U:
			return "attack saved as [U] should load as U, next to the bad values"
		return "")


func test_s30_an_old_file_still_loads() -> Variant:
	return await _with_test_settings(func() -> String:
		_write_text(TEST_SETTINGS, "[audio]\nSFX=0.25\n")
		_settings().call(&"load_settings")
		if not is_equal_approx(_volume(&"SFX"), 0.25):
			return "a file with no version should still load: SFX should be 0.25, not %s" % _volume(&"SFX")
		_settings().call(&"save_settings")
		var config := ConfigFile.new()
		config.load(TEST_SETTINGS)
		if config.get_value("meta", "version", 0) != 1:
			return "saving an old file again should add the version"
		return "")


func test_s30_remaps_survive_a_restart() -> Variant:
	return await _with_test_settings(func() -> String:
		# A remap made on a PlayStation pad: Jump on Triangle, the top button.
		_prompts().call(&"note_pad", 0, "PS5 Controller", {"vendor_id": "1356"})
		_settings().call(&"rebind", &"jump", _settings().call(&"make_button", JOY_BUTTON_Y))
		_settings().call(&"rebind", &"jump", _settings().call(&"make_key", KEY_U))
		_settings().call(&"save_settings")
		# A restart: the project's bindings, then the saved file, on an Xbox pad.
		InputMap.load_from_project_settings()
		_prompts().call(&"note_pad", 0, "Xbox Series Controller", {"vendor_id": "1118"})
		_settings().call(&"load_settings")
		var err := ""
		if _buttons(&"jump") != [JOY_BUTTON_Y]:
			err = "after a restart Jump should be on the top button (JOY_BUTTON_Y); it is on %s" % [_buttons(&"jump")]
		elif _prompts().call(&"pad_name", &"jump") != "Y":
			err = "on an Xbox pad the remapped Jump should read Y, not '%s'" % _prompts().call(&"pad_name", &"jump")
		elif (_settings().call(&"bindings", &"jump", false)[0] as InputEventKey).physical_keycode != KEY_U:
			err = "after a restart Jump's key should still be U"
		_forget_pad()
		return err)
