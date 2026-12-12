# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 12 to 15): keyboard and controller as equals. Like
# the other test files, they reach the game only through paths, node names
# and dynamic calls, so this file loads in the project as it stands after
# any step.
extends Node

const WORLD_SCENE := "res://scenes/world.tscn"
const TITLE_SCENE := "res://scenes/title.tscn"
const TEST_SETTINGS := "user://test_settings.cfg"
const HINT_SCENE := "res://scenes/prompt_hint.tscn"
const KEYCAP := Rect2(24, 0, 12, 12)
const PAD_A := Rect2(36, 0, 12, 12)
const PAD_B := Rect2(48, 0, 12, 12)
const PAD_X := Rect2(60, 0, 12, 12)

# Game's state while a test's world is open; _close_world puts it back.
var _state_before: Variant = null


# Step 12: prompts that follow the last-used device -------------------------

func test_s12_prompts_autoload() -> Variant:
	var prompts := _prompts()
	if prompts == null:
		return "add scripts/prompts.gd as an autoload named Prompts"
	if not ("using_controller" in prompts) or not prompts.has_signal("changed"):
		return "Prompts needs a using_controller variable and a changed signal"
	if not prompts.has_method("key_name") or not prompts.has_method("pad_glyph"):
		return "Prompts needs key_name(action) and pad_glyph(action)"
	if prompts.process_mode != Node.PROCESS_MODE_ALWAYS:
		return "Prompts must keep listening while the game is paused (Process Mode Always)"
	return ""


func test_s12_last_device_sets_mode() -> Variant:
	var prompts := _prompts()
	if prompts == null:
		return "add scripts/prompts.gd as an autoload named Prompts"
	var start: bool = prompts.using_controller
	var changes: Array[int] = [0]
	var count := func() -> void: changes[0] += 1
	prompts.changed.connect(count)
	var err := ""
	# Each event, the mode it must leave, and what it is.
	var steps: Array = [
		[_key(KEY_E), false, "a key press"],
		[_pad_button(JOY_BUTTON_A), true, "a controller button"],
		[_mouse_motion(), false, "the mouse moving"],
		[_stick(0.2), false, "a stick barely moved (inside the deadzone)"],
		[_stick(0.9), true, "a stick pushed"],
		[_key(KEY_SPACE), false, "another key press"],
	]
	var switches := 0
	var mode: bool = prompts.using_controller
	for step: Array in steps:
		get_tree().root.push_input(step[0] as InputEvent)
		await get_tree().process_frame
		if step[1] != mode:
			switches += 1
			mode = step[1]
		if prompts.using_controller != step[1]:
			err = "after %s, using_controller is %s, expected %s" % [step[2], prompts.using_controller, step[1]]
			break
	if err == "" and changes[0] != switches:
		err = "Prompts emitted changed %d times for %d switches" % [changes[0], switches]
	prompts.changed.disconnect(count)
	_set_mode(start)
	return err


func test_s12_prompt_follows_remap() -> Variant:
	var prompts := _prompts()
	if prompts == null or not ResourceLoader.exists(HINT_SCENE):
		return "needs the Prompts autoload and %s" % HINT_SCENE
	var start: bool = prompts.using_controller
	var saved := InputMap.action_get_events(&"interact")
	var hint := (load(HINT_SCENE) as PackedScene).instantiate()
	add_child(hint)
	await get_tree().process_frame
	var err := ""
	_set_mode(false)
	if prompts.key_name(&"interact") != "E":
		err = "Prompts.key_name(&\"interact\") is \"%s\", expected \"E\"" % prompts.key_name(&"interact")
	elif _region(prompts.pad_glyph(&"interact")) != PAD_A:
		err = "Prompts.pad_glyph(&\"interact\") isn't the A glyph"
	elif (hint.get_node("Key/KeyName") as Label).text != "E":
		err = "a new PromptHint for interact shows \"%s\" on its key, expected \"E\"" % (hint.get_node("Key/KeyName") as Label).text
	else:
		# Rebind interact to F and the X button, as Options will in step 14.
		InputMap.action_erase_events(&"interact")
		var key := InputEventKey.new()
		key.physical_keycode = KEY_F
		var button := InputEventJoypadButton.new()
		button.button_index = JOY_BUTTON_X
		InputMap.action_add_event(&"interact", key)
		InputMap.action_add_event(&"interact", button)
		hint.call("refresh")
		if prompts.key_name(&"interact") != "F" or (hint.get_node("Key/KeyName") as Label).text != "F":
			err = "after binding interact to F, the prompt still says \"%s\"" % prompts.key_name(&"interact")
		else:
			_set_mode(true)
			if _region((hint.get_node("Glyph") as TextureRect).texture) != PAD_X:
				err = "after binding interact to the X button, the controller prompt isn't the X glyph"
	InputMap.action_erase_events(&"interact")
	for event in saved:
		InputMap.action_add_event(&"interact", event)
	hint.free()
	_set_mode(start)
	return err


func test_s12_hud_hint_at_mailbox() -> Variant:
	var world := await _open_world()
	var hint := world.get_node("Hud").find_child("Hint", true, false) as Control if world.has_node("Hud") else null
	if hint == null:
		_close_world(world)
		return "the HUD needs a PromptHint named Hint"
	var start: bool = _prompts().using_controller
	var state: Dictionary = _game().state
	(state["carried"] as Array).append("red")
	(state["collected"] as Array).append(String(_first_of(&"parcels", "red").name))
	var courier := world.get_node("Town/Courier") as Node2D
	var err := ""
	_set_mode(false)
	courier.position = (_first_of(&"mailboxes", "blue") as Node2D).position + Vector2(0, 12)
	await _physics_frames(4)
	if hint.visible:
		err = "the deliver prompt shows at the blue mailbox, but the courier carries only a red parcel"
	else:
		courier.position = (_first_of(&"mailboxes", "red") as Node2D).position + Vector2(0, 12)
		await _physics_frames(4)
		var key_name := hint.get_node("Key/KeyName") as Label
		var glyph := hint.get_node("Glyph") as TextureRect
		if not hint.visible:
			err = "the deliver prompt doesn't show at the red mailbox with a red parcel"
		elif not (hint.get_node("Key") as Control).visible or key_name.text != "E":
			err = "after a key press, the prompt should be a keycap reading E"
		else:
			get_tree().root.push_input(_pad_button(JOY_BUTTON_RIGHT_SHOULDER))
			await get_tree().process_frame
			if not glyph.visible or (hint.get_node("Key") as Control).visible or _region(glyph.texture) != PAD_A:
				err = "after a controller button, the prompt should be the A glyph"
			else:
				courier.position = Vector2(328, 200)
				await _physics_frames(4)
				if hint.visible:
					err = "the deliver prompt stays after the courier walks away"
				else:
					courier.position = (_first_of(&"mailboxes", "red") as Node2D).position + Vector2(0, 12)
					await _physics_frames(4)
					if not hint.visible:
						err = "the deliver prompt doesn't come back when the courier returns to the red mailbox"
					else:
						var press := InputEventAction.new()
						press.action = &"interact"
						press.pressed = true
						get_tree().root.push_input(press)
						await get_tree().process_frame
						if not (state["carried"] as Array).is_empty():
							err = "pressing interact at the red mailbox didn't deliver the red parcel"
						elif hint.visible:
							err = "the deliver prompt stays after the courier delivers their only red parcel"
	_set_mode(start)
	_close_world(world)
	return err


func test_s12_pause_menu_hints() -> Variant:
	var world := await _open_world()
	var pause := world.get_node("PauseMenu")
	var select := pause.find_child("SelectHint", true, false)
	var back := pause.find_child("BackHint", true, false)
	if select == null or back == null:
		_close_world(world)
		return "the pause menu needs two PromptHints, SelectHint and BackHint"
	var start: bool = _prompts().using_controller
	var err := ""
	pause.call("open")
	await get_tree().process_frame
	get_tree().root.push_input(_key(KEY_DOWN))
	await get_tree().process_frame
	var select_key := (select.get_node("Key/KeyName") as Label).text
	var back_key := (back.get_node("Key/KeyName") as Label).text
	if select_key != "Enter" or back_key != "Escape":
		err = "on the keyboard the pause menu's prompts read \"%s\" and \"%s\", expected Enter and Escape" % [select_key, back_key]
	else:
		# The game is paused now; the prompts must still switch.
		get_tree().root.push_input(_pad_button(JOY_BUTTON_DPAD_DOWN))
		await get_tree().process_frame
		if _region((select.get_node("Glyph") as TextureRect).texture) != PAD_A \
				or _region((back.get_node("Glyph") as TextureRect).texture) != PAD_B:
			err = "with a controller, the paused menu's prompts should be the A and B glyphs"
	_set_mode(start)
	_close_world(world)
	return err


# Step 13: controller hot-plug -----------------------------------------------

func test_s13_toast_autoload() -> Variant:
	var toast := _toast()
	if toast == null:
		return "add scenes/toast.tscn as an autoload named Toast"
	if not (toast is CanvasLayer) or toast.get_node_or_null("Row/Panel/Message") == null:
		return "the Toast autoload must be the toast scene (scenes/toast.tscn), not its script"
	if toast.process_mode != Node.PROCESS_MODE_ALWAYS:
		return "the toast must work while the game is paused (Process Mode Always)"
	if (toast as CanvasLayer).layer <= 10:
		return "the toast must draw above the pause menu, which is on layer 10: give it Layer 20"
	if toast.visible:
		return "the toast must start hidden"
	return ""


# Godot emits Input.joy_connection_changed when a controller is plugged in or
# pulled out; a script can emit it too, which is how this test fakes one.
func test_s13_connect_shows_toast() -> Variant:
	var toast := _toast()
	if toast == null or _prompts() == null:
		return "needs the Prompts and Toast autoloads"
	var message := toast.get_node("Row/Panel/Message") as Label
	var err := ""
	# Paused, as when a controller is plugged in at the pause menu.
	get_tree().paused = true
	Input.joy_connection_changed.emit(7, true)
	await get_tree().process_frame
	if not toast.visible or not message.text.begins_with("Controller connected"):
		err = "plugging in a controller should show the toast \"Controller connected\", it shows \"%s\"" % message.text if toast.visible else "plugging in a controller should show the toast"
	else:
		await get_tree().create_timer(3.3, true).timeout
		if toast.visible:
			err = "the toast should fade and hide after about 3 seconds, even while the game is paused"
	get_tree().paused = false
	toast.hide()
	return err


func test_s13_disconnect_switches_to_keyboard() -> Variant:
	var prompts := _prompts()
	var toast := _toast()
	if toast == null or prompts == null:
		return "needs the Prompts and Toast autoloads"
	var start: bool = prompts.using_controller
	var err := ""
	# The player uses controller 0; pulling out a spare one, 7, changes
	# nothing, and pulling out 0 switches the prompts back.
	get_tree().root.push_input(_pad_button(JOY_BUTTON_A))
	await get_tree().process_frame
	Input.joy_connection_changed.emit(7, false)
	await get_tree().process_frame
	var spare_kept: bool = prompts.using_controller
	Input.joy_connection_changed.emit(0, false)
	await get_tree().process_frame
	var message := toast.get_node("Row/Panel/Message") as Label
	if not spare_kept:
		err = "pulling out a controller the player isn't using should leave the prompts alone"
	elif prompts.using_controller:
		err = "after the controller in use is pulled out, the prompts should switch back to the keyboard"
	elif not toast.visible or message.text != "Controller disconnected":
		err = "pulling out a controller should show the toast \"Controller disconnected\""
	toast.hide()
	_set_mode(start)
	return err


# Step 14: rebind keyboard and controller ------------------------------------

func test_s14_controls_list() -> Variant:
	var settings := _settings()
	if settings == null or not ("REMAPPABLE" in settings) or not settings.has_method("rebind"):
		return "Settings needs REMAPPABLE, bindings(action, pad) and rebind(action, event)"
	var saved := _use_test_settings()
	var title := await _open_title()
	var controls := title.get_node_or_null("Options/Controls") as Control
	var err := ""
	if controls == null or title.get_node_or_null("Options/Panel/Scroll/Menu/Controls") == null:
		err = "the options screen needs a Controls button and the controls screen (scenes/controls.tscn)"
	else:
		(title.get_node("Options") as Control).call("open")
		(title.get_node("Options/Panel/Scroll/Menu/Controls") as Button).grab_focus()
		await _press_action(&"ui_accept")
		var keys := _cell(controls, &"interact", false)
		var pad := _cell(controls, &"interact", true)
		if not controls.visible:
			err = "Options > Controls didn't open the controls screen"
		elif keys == null or keys.text != "E, Space" or pad == null or pad.text != "A":
			err = "the Interact row should read \"E, Space\" and \"A\", it reads \"%s\" and \"%s\"" % [keys.text if keys else "?", pad.text if pad else "?"]
		elif _cell(controls, &"move_up", false).text != "Up, W" or _cell(controls, &"move_up", true).text != "D-pad up":
			err = "the Up row should read \"Up, W\" and \"D-pad up\""
		elif get_viewport().gui_get_focus_owner() != _cell(controls, &"move_up", false):
			err = "the controls screen should focus the Up row's keys first"
		else:
			await _press_action(&"ui_cancel")
			if controls.visible or not (title.get_node("Options") as Control).visible:
				err = "ui_cancel should close only the controls screen"
	_close(title)
	_restore_settings(saved)
	return err


func test_s14_rebind_a_key() -> Variant:
	if _settings() == null or not _settings().has_method("rebind"):
		return "Settings needs rebind(action, event)"
	var saved := _use_test_settings()
	var title := await _open_title()
	var controls := await _open_controls(title)
	var hint := (load(HINT_SCENE) as PackedScene).instantiate()
	title.add_child(hint)
	await get_tree().process_frame
	_set_mode(false)
	var cell := _cell(controls, &"interact", false)
	cell.grab_focus()
	await _press_action(&"ui_accept")
	var err := ""
	if cell.text != "...":
		err = "choosing the Interact keys should show \"...\" while it waits, it shows \"%s\"" % cell.text
	else:
		get_tree().root.push_input(_key(KEY_F))
		await get_tree().process_frame
		var config := ConfigFile.new()
		config.load(TEST_SETTINGS)
		var keys: Array = _settings().bindings(&"interact", false)
		if keys.size() != 1 or (keys[0] as InputEventKey).physical_keycode != KEY_F:
			err = "pressing F should bind Interact to F alone"
		elif cell.text != "F":
			err = "the Interact keys should read \"F\", they read \"%s\"" % cell.text
		elif config.get_value("keys", "interact", []) != [KEY_F]:
			err = "the new key should be saved in settings.cfg at once, as [keys] interact=[%d]" % KEY_F
		elif (hint.get_node("Key/KeyName") as Label).text != "F":
			err = "the deliver prompt should read F after the rebind"
		elif _cell(controls, &"interact", true).text != "A":
			err = "binding a key mustn't change the controller button"
	_close(title)
	_restore_settings(saved)
	return err


func test_s14_rebind_a_button() -> Variant:
	if _settings() == null or not _settings().has_method("rebind"):
		return "Settings needs rebind(action, event)"
	var saved := _use_test_settings()
	var start: bool = _prompts().using_controller
	var title := await _open_title()
	var controls := await _open_controls(title)
	var hint := (load(HINT_SCENE) as PackedScene).instantiate()
	title.add_child(hint)
	await get_tree().process_frame
	var cell := _cell(controls, &"interact", true)
	cell.grab_focus()
	await _press_action(&"ui_accept")
	# A key press doesn't count while the screen waits for a button.
	get_tree().root.push_input(_key(KEY_G))
	await get_tree().process_frame
	get_tree().root.push_input(_pad_button(JOY_BUTTON_RIGHT_SHOULDER))
	await get_tree().process_frame
	var err := ""
	var buttons: Array = _settings().bindings(&"interact", true)
	if buttons.size() != 1 or (buttons[0] as InputEventJoypadButton).button_index != JOY_BUTTON_RIGHT_SHOULDER:
		err = "pressing the right shoulder should bind Interact to RB alone"
	elif cell.text != "RB":
		err = "the Interact button should read \"RB\", it reads \"%s\"" % cell.text
	elif _cell(controls, &"interact", false).text != "E, Space":
		err = "a key pressed while the screen waits for a button mustn't change the keys"
	else:
		_set_mode(true)
		# RB has no glyph in the atlas, so the prompt writes its name on the keycap.
		if not (hint.get_node("Key") as Control).visible or (hint.get_node("Key/KeyName") as Label).text != "RB":
			err = "on a controller, the deliver prompt should be a keycap reading RB"
	_set_mode(start)
	_close(title)
	_restore_settings(saved)
	return err


func test_s14_waiting_cancels() -> Variant:
	if _settings() == null or not _settings().has_method("rebind"):
		return "Settings needs rebind(action, event)"
	var saved := _use_test_settings()
	var title := await _open_title()
	var controls := await _open_controls(title)
	var cell := _cell(controls, &"pause", false)
	cell.grab_focus()
	await _press_action(&"ui_accept")
	await get_tree().create_timer(5.3).timeout
	get_tree().root.push_input(_key(KEY_J))
	await get_tree().process_frame
	var err := ""
	if cell.text != "Escape":
		err = "after five seconds with no key, Pause should still read \"Escape\", it reads \"%s\"" % cell.text
	elif (controls.get_node("Panel/Scroll/Menu/Status") as Label).text != "Nothing changed.":
		err = "after the wait runs out, the screen should say \"Nothing changed.\""
	_close(title)
	_restore_settings(saved)
	return err


# A restart is the project's bindings loaded afresh, then settings.cfg read.
func test_s14_bindings_survive_restart() -> Variant:
	if _settings() == null or not _settings().has_method("rebind"):
		return "Settings needs rebind(action, event)"
	var settings := _settings()
	var saved := _use_test_settings()
	settings.rebind(&"interact", _key(KEY_F))
	settings.rebind(&"interact", _pad_button(JOY_BUTTON_X))
	settings.save_settings()
	InputMap.load_from_project_settings()
	var err := ""
	if _prompts().key_name(&"interact") != "E":
		err = "loading the project's bindings should bring back E"
	else:
		settings.load_settings()
		if _prompts().key_name(&"interact") != "F" or _prompts().pad_name(&"interact") != "X":
			err = "after a restart Interact should be F and X, it is %s and %s" % [_prompts().key_name(&"interact"), _prompts().pad_name(&"interact")]
		elif not InputMap.action_has_event(&"move_up", _stick_up()):
			err = "the stick must still move the courier after the bindings load"
	_restore_settings(saved)
	return err


func test_s14_controls_fit_large_text() -> Variant:
	if _settings() == null or not _settings().has_method("rebind"):
		return "Settings needs rebind(action, event)"
	var saved := _use_test_settings()
	_settings().large_text = true
	_settings().apply()
	var title := await _open_title()
	var controls := await _open_controls(title)
	await get_tree().process_frame
	await get_tree().process_frame
	var err := ""
	var screen := Rect2(Vector2.ZERO, Vector2(320, 180))
	var panel := controls.get_node("Panel") as Control
	var scroll := controls.get_node("Panel/Scroll") as ScrollContainer
	if not screen.encloses(panel.get_global_rect().grow(-0.5)):
		err = "with large text, the controls panel (%s) goes off the screen" % panel.get_global_rect()
	elif (scroll.get_child(0) as Control).size.x > scroll.size.x + 0.5:
		err = "with large text, the controls list is wider than its scroll box"
	_close(title)
	_restore_settings(saved)
	return err


# Step 15: clash warnings and reset to defaults ------------------------------

func test_s15_clash_asks_then_swaps() -> Variant:
	if _settings() == null or not _settings().has_method("swap"):
		return "Settings needs action_using(event, except), swap(action, other, event) and reset_bindings()"
	var saved := _use_test_settings()
	var title := await _open_title()
	var controls := await _open_controls(title)
	var clash := controls.get_node_or_null("Clash") as Control
	var question := controls.get_node_or_null("Clash/Box/Ask/Question") as Label
	var swap := controls.get_node_or_null("Clash/Box/Ask/Answers/Swap") as Button
	var err := ""
	if clash == null or question == null or swap == null:
		err = "the controls screen needs the Clash panel: Clash/Box/Ask with Question, and Answers with Swap and Cancel"
	else:
		var cell := _cell(controls, &"move_up", false)
		cell.grab_focus()
		await _press_action(&"ui_accept")
		get_tree().root.push_input(_key(KEY_E))
		await get_tree().process_frame
		if not clash.visible or not question.text.contains("Interact"):
			err = "pressing E for Up should ask about Interact, which uses E"
		elif cell.text != "Up, W":
			err = "nothing may change before the player answers"
		elif get_viewport().gui_get_focus_owner() != swap:
			err = "the swap question should focus its Swap button, so a controller can answer"
		else:
			# Answer with ui_accept, as Enter or the A button would.
			var press := InputEventAction.new()
			press.action = &"ui_accept"
			press.pressed = true
			get_tree().root.push_input(press)
			press = press.duplicate() as InputEventAction
			press.pressed = false
			get_tree().root.push_input(press)
			await get_tree().process_frame
			var config := ConfigFile.new()
			config.load(TEST_SETTINGS)
			if clash.visible:
				err = "ui_accept on Swap should answer the question"
			elif cell.text != "E" or _cell(controls, &"interact", false).text != "Up, W":
				err = "after the swap Up should read \"E\" and Interact \"Up, W\"; they read \"%s\" and \"%s\"" % [cell.text, _cell(controls, &"interact", false).text]
			elif config.get_value("keys", "interact", []) != [KEY_UP, KEY_W]:
				err = "the swap should be saved in settings.cfg at once"
	_close(title)
	_restore_settings(saved)
	return err


func test_s15_clash_cancel_changes_nothing() -> Variant:
	if _settings() == null or not _settings().has_method("swap"):
		return "Settings needs action_using(event, except), swap(action, other, event) and reset_bindings()"
	var saved := _use_test_settings()
	var title := await _open_title()
	var controls := await _open_controls(title)
	var clash := controls.get_node("Clash") as Control
	var question := controls.get_node("Clash/Box/Ask/Question") as Label
	var cell := _cell(controls, &"interact", true)
	cell.grab_focus()
	await _press_action(&"ui_accept")
	get_tree().root.push_input(_pad_button(JOY_BUTTON_START))
	await get_tree().process_frame
	var err := ""
	if not clash.visible or not question.text.contains("Pause"):
		err = "pressing Start for Interact should ask about Pause, which uses Start"
	else:
		# Answer with the controller's B button.
		get_tree().root.push_input(_pad_button(JOY_BUTTON_B))
		await get_tree().process_frame
		if clash.visible or cell.text != "A" or _cell(controls, &"pause", true).text != "Start":
			err = "the B button should answer Cancel and leave Interact on A and Pause on Start"
		elif (controls.get_node("Panel/Scroll/Menu/Status") as Label).text != "Nothing changed.":
			err = "after Cancel the screen should say \"Nothing changed.\""
		elif get_viewport().gui_get_focus_owner() != cell:
			err = "after the question the focus should go back to Interact's button"
		elif not controls.visible:
			err = "answering the question mustn't close the controls screen"
	_close(title)
	_restore_settings(saved)
	return err


func test_s15_reset_to_defaults() -> Variant:
	if _settings() == null or not _settings().has_method("reset_bindings"):
		return "Settings needs reset_bindings()"
	var saved := _use_test_settings()
	var title := await _open_title()
	var controls := await _open_controls(title)
	_settings().rebind(&"interact", _key(KEY_F))
	_settings().rebind(&"pause", _pad_button(JOY_BUTTON_BACK))
	var reset := controls.get_node_or_null("Panel/Scroll/Menu/Buttons/Reset") as Button
	var err := ""
	if reset == null:
		err = "the controls screen needs a Reset button (Panel/Scroll/Menu/Buttons/Reset)"
	else:
		reset.grab_focus()
		await _press_action(&"ui_accept")
		var config := ConfigFile.new()
		config.load(TEST_SETTINGS)
		if _cell(controls, &"interact", false).text != "E, Space" or _cell(controls, &"pause", true).text != "Start":
			err = "Reset to defaults should bring back E, Space for Interact and Start for Pause"
		elif config.get_value("keys", "interact", []) != [KEY_E, KEY_SPACE]:
			err = "Reset to defaults should save the default bindings"
		elif _prompts().key_name(&"interact") != "E":
			err = "after a reset the prompts should show E again"
	_close(title)
	_restore_settings(saved)
	return err


func _prompts() -> Node:
	return get_tree().root.get_node_or_null("Prompts")


func _game() -> Node:
	return get_tree().root.get_node_or_null("Game")


func _toast() -> Node:
	return get_tree().root.get_node_or_null("Toast")


func _settings() -> Node:
	return get_tree().root.get_node_or_null("Settings")


# Points Settings at a test file, so tests never change the player's own
# settings.cfg. _restore_settings puts back the path, the text size and the
# project's bindings.
func _use_test_settings() -> Dictionary:
	var settings := _settings()
	var saved := {"path": settings.path, "large_text": settings.large_text}
	settings.path = TEST_SETTINGS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	return saved


func _restore_settings(saved: Dictionary) -> void:
	var settings := _settings()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	settings.path = saved["path"]
	settings.large_text = saved["large_text"]
	settings.apply()
	InputMap.load_from_project_settings()
	if _prompts() != null:
		_prompts().changed.emit()


func _open_title() -> Control:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate() as Control
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await get_tree().process_frame
	return title


func _close(scene: Variant) -> void:
	if is_instance_valid(scene):
		(scene as Node).free()


func _open_controls(title: Node) -> Control:
	(title.get_node("Options") as Control).call("open")
	var controls := title.get_node("Options/Controls") as Control
	controls.call("open")
	await get_tree().process_frame
	return controls


# The button in the controls list for an action's keys (pad false) or its
# controller button (pad true): the cells after the action's name label.
func _cell(controls: Node, action: StringName, pad: bool) -> Button:
	var names: Dictionary = controls.get("NAMES")
	var grid := controls.get_node("Panel/Scroll/Menu/Grid")
	for i in grid.get_child_count():
		var label := grid.get_child(i) as Label
		if label != null and label.text == names[action] and i + 2 < grid.get_child_count():
			return grid.get_child(i + (2 if pad else 1)) as Button
	return null


func _press_action(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		get_viewport().push_input(event)
		await get_tree().process_frame


func _stick_up() -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_LEFT_Y
	event.axis_value = -1.0
	return event


# Puts Prompts in a mode the way a device would, and tells the prompts.
func _set_mode(controller: bool) -> void:
	var prompts := _prompts()
	if prompts != null and prompts.using_controller != controller:
		prompts.using_controller = controller
		prompts.changed.emit()


func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.device = InputEvent.DEVICE_ID_KEYBOARD
	event.physical_keycode = keycode
	event.pressed = true
	return event


func _pad_button(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = button
	event.pressed = true
	return event


func _stick(value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.device = 0
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = value
	return event


func _mouse_motion() -> InputEventMouseMotion:
	var event := InputEventMouseMotion.new()
	event.device = InputEvent.DEVICE_ID_MOUSE
	event.position = Vector2(10, 10)
	event.relative = Vector2(3, 0)
	return event


func _region(texture: Texture2D) -> Rect2:
	var atlas := texture as AtlasTexture
	return atlas.region if atlas != null else Rect2()


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
	await get_tree().process_frame


# The first parcel or mailbox of a colour in the open world.
func _first_of(group: StringName, colour: String) -> Node:
	for node in get_tree().get_nodes_in_group(group):
		if node.colour == colour and not node.is_queued_for_deletion():
			return node
	return null


# Opens the world on a new run, so earlier tests' parcels don't carry over.
func _open_world() -> Node:
	var game := _game()
	_state_before = game.state
	game.state = game.default_state()
	var world := (load(WORLD_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(world)
	get_tree().current_scene = world
	await get_tree().process_frame
	await get_tree().physics_frame
	return world


func _close_world(world: Variant) -> void:
	get_tree().paused = false
	if is_instance_valid(world):
		(world as Node).free()
	if _state_before != null:
		_game().state = _state_before
		_state_before = null
