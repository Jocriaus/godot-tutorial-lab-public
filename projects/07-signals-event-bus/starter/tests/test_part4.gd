# SPDX-License-Identifier: MIT
# Tests for Part 4 (steps 25 to 28): couch-friendly menus.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const TITLE_SCENE := "res://shell/title.tscn"
const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
const CURSOR_SCENE := "res://shell/focus_cursor.tscn"
const MOVE_SOUND := "res://assets/audio/ui_move.wav"
## Where the hand's fingertip is in its picture, from the top left.
const FINGERTIP := Vector2(13, 8)
## How far from a control's left side the fingertip may be, in pixels.
const NEAR := 3.0

## Saves.state before a test opened the dungeon, put back when it closes.
var _saved_state: Dictionary = {}


# Step 25: a focus cursor ----------------------------------------------------

func test_s25_focus_cursor_scene() -> Variant:
	var setting := _autoload_path("FocusCursor")
	if setting != CURSOR_SCENE:
		return "add the autoload FocusCursor, %s (Project Settings > Globals); found '%s'" % [CURSOR_SCENE, setting]
	var cursor := get_tree().root.get_node_or_null("FocusCursor") as CanvasLayer
	if cursor == null:
		return "the FocusCursor autoload isn't running, or its scene's root isn't a CanvasLayer"
	if cursor.layer <= 30:
		return "FocusCursor's Layer is %d: make it 40, over the menus, the toast (20) and the event log (30)" % cursor.layer
	if cursor.process_mode != Node.PROCESS_MODE_ALWAYS:
		return "FocusCursor's Process Mode must be Always, or the hand stops in the pause menu"
	var hand := cursor.get_node_or_null("Hand") as AnimatedSprite2D
	if hand == null:
		return "FocusCursor needs an AnimatedSprite2D named Hand"
	if hand.centered:
		return "untick the Hand's Centered, so its position is the top left of its picture"
	var frames := hand.sprite_frames
	if frames == null or not frames.has_animation(&"default") or frames.get_frame_count(&"default") != 2:
		return "the Hand's SpriteFrames needs a default animation of two frames, cursor_1 and cursor_2"
	if not frames.get_animation_loop(&"default") or hand.autoplay != "default":
		return "the Hand's default animation must loop and play on load (Autoplay on Load)"
	for i in 2:
		var texture := frames.get_frame_texture(&"default", i) as AtlasTexture
		if texture == null or texture.region != Rect2(16 * i, 16, 16, 16):
			return "the Hand's frame %d should be cursor_%d of hud_icons.png, region (%d, 16, 16, 16)" % [i, i + 1, 16 * i]
	var tick := cursor.get_node_or_null("Tick") as AudioStreamPlayer
	if tick == null or tick.stream == null or tick.stream.resource_path != MOVE_SOUND or tick.bus != &"SFX":
		return "FocusCursor needs an AudioStreamPlayer named Tick, playing ui_move.wav on the SFX bus"
	return ""


func test_s25_hand_points_at_the_focus() -> Variant:
	var title := await _open_title()
	var hand := _cursor().get_node("Hand") as AnimatedSprite2D
	await _settle()
	var at_start := _miss(hand, title.get_node("Menu/NewGame") as Control)
	var from := hand.position
	await _press(&"ui_down")
	var options := get_viewport().gui_get_focus_owner()
	var on_the_way := hand.position
	await _settle()
	var after_move := _miss(hand, options)
	var focused := String(options.name) if options != null else "nothing"
	var to := hand.position
	_close(title)
	# A button in a CanvasLayer moved by an offset.
	var layer := CanvasLayer.new()
	layer.offset = Vector2(120, 40)
	add_child(layer)
	var button := Button.new()
	button.text = "Moved"
	button.position = Vector2(20, 30)
	layer.add_child(button)
	button.grab_focus()
	await _settle()
	var in_layer := _miss(hand, button)
	_close(layer)
	await get_tree().process_frame
	var left := hand.visible
	if at_start > NEAR:
		return "with New Game focused, the hand's fingertip (its top left plus %s) should touch New Game's left side: %s" % [
				FINGERTIP, _say_miss(at_start)]
	if focused != "Options" or after_move > NEAR:
		return "after ui_down the focus should be on Options (it's on %s), and the hand point at it: %s" % [focused, _say_miss(after_move)]
	var whole := from.distance_to(to)
	var gone := from.distance_to(on_the_way)
	if gone <= 0.0 or gone > 0.9 * whole:
		return "the hand should slide to Options over a few frames, not jump (%.1f of %.1f px after the press)" % [gone, whole]
	if in_layer > NEAR:
		return "the hand should point at a button in a CanvasLayer with an offset: %s (use get_global_transform_with_canvas())" % _say_miss(in_layer)
	if left:
		return "the hand should hide when the focused control leaves the tree"
	return ""


func test_s25_tick_when_the_focus_moves() -> Variant:
	var title := await _open_title()
	var tick := _cursor().get_node("Tick") as AudioStreamPlayer
	var stream := tick.stream
	# A second of silence instead of the short tick, so a test can see it play.
	tick.stream = _silence()
	await _settle()
	tick.stop()
	await _press(&"ui_down")
	var ticked := tick.playing
	var menu_moved := false
	for player in title.get_node("Menu").find_children("*", "AudioStreamPlayer", false, false):
		var sound := (player as AudioStreamPlayer).stream
		menu_moved = menu_moved or (sound != null and sound.resource_path == MOVE_SOUND)
	tick.stop()
	await _press(&"ui_accept")
	var options_open := (title.get_node("Options") as CanvasItem).visible
	var ticked_on_open := tick.playing
	(title.get_node("Options") as Control).call(&"close")
	await _settle()
	# The mouse onto Quit: it takes the focus, with a tick.
	tick.stop()
	var quit := title.get_node("Menu/Quit") as Control
	_mouse_motion(get_tree().root.get_final_transform() * quit.get_global_rect().get_center())
	await get_tree().process_frame
	await get_tree().process_frame
	var hovered := quit.has_focus()
	var ticked_on_hover := tick.playing
	tick.stop()
	tick.stream = stream
	_close(title)
	if not ticked:
		return "moving the focus with ui_down should play the cursor's Tick"
	if menu_moved:
		return "the menu played ui_move too: take MOVE_SOUND out of menu_buttons.gd, as the cursor ticks now"
	if not options_open:
		return "ui_accept on Options should open the options screen"
	if ticked_on_open:
		return "opening a menu moves the focus but shouldn't tick: only a direction (or the mouse) steers"
	if not hovered:
		return "the mouse on Quit should give it the focus (the menus' own rule)"
	if not ticked_on_hover:
		return "the mouse moving onto a button steers the focus too, so it should tick"
	return ""


func test_s25_mouse_or_keys() -> Variant:
	var title := await _open_title()
	var cursor := _cursor()
	var hand := cursor.get_node("Hand") as AnimatedSprite2D
	await _settle()
	var shown_at_start := hand.visible
	_mouse_motion(Vector2(2, 2))
	await _settle()
	var mouse := [cursor.get(&"mouse_in_use"), hand.visible, Input.mouse_mode]
	# A screen that focuses a button for itself, as Controls does when it opens.
	(title.get_node("Menu/Options") as Control).grab_focus()
	await _settle()
	var grabbed := hand.visible
	_mouse_motion(Vector2(3, 3))
	await _settle()
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_Y
	stick.axis_value = 0.2
	Input.parse_input_event(stick)
	await _settle()
	var nudged: Variant = cursor.get(&"mouse_in_use")
	# The first key after the mouse: the menu keeps it for itself.
	_key(KEY_DOWN, true)
	await get_tree().process_frame
	_key(KEY_DOWN, false)
	await _settle()
	var keys := [cursor.get(&"mouse_in_use"), hand.visible, Input.mouse_mode]
	var at_picked := _miss(hand, get_viewport().gui_get_focus_owner())
	_mouse_motion(Vector2(2, 2))
	await _settle()
	stick.axis_value = 0.8
	Input.parse_input_event(stick)
	await _settle()
	var pushed: Variant = cursor.get(&"mouse_in_use")
	stick.axis_value = 0.0
	Input.parse_input_event(stick)
	await get_tree().process_frame
	_close(title)
	var windowed := DisplayServer.get_name() != "headless"
	if not shown_at_start:
		return "before any input the hand should point at New Game"
	if mouse[0] != true or mouse[1]:
		return "moving the mouse should set mouse_in_use and hide the hand"
	if grabbed:
		return "while the mouse is in use the hand stays hidden, even when a screen focuses a button in code"
	if windowed and mouse[2] != Input.MOUSE_MODE_VISIBLE:
		return "moving the mouse should show the mouse pointer (Input.mouse_mode)"
	if nudged != true:
		return "a stick nudged less than halfway isn't the player taking up the controller: keep the mouse"
	if keys[0] != false or not keys[1]:
		return "the first key press after the mouse should show the hand, even though the menu keeps that press (window_input)"
	if at_picked > NEAR:
		return "the first key press after the mouse picks out a button, and the hand should point at it: %s" % _say_miss(at_picked)
	if windowed and keys[2] != Input.MOUSE_MODE_HIDDEN:
		return "a key press should hide the mouse pointer (Input.MOUSE_MODE_HIDDEN)"
	if pushed != false:
		return "a stick pushed past halfway should hide the mouse pointer and show the hand"
	return ""


func test_s25_no_hand_in_the_game() -> Variant:
	var dungeon := await _open_dungeon()
	var hand := _cursor().get_node("Hand") as AnimatedSprite2D
	_key(KEY_SHIFT, true)
	await get_tree().process_frame
	_key(KEY_SHIFT, false)
	await _settle()
	var playing := hand.visible
	var pause := dungeon.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	await _settle()
	var resume := dungeon.get_node("PauseMenu/Dim/Panel/Menu/Resume") as Control
	var paused := _miss(hand, resume)
	pause.call(&"close")
	await _settle()
	var resumed := hand.visible
	_close_dungeon(dungeon)
	if playing:
		return "nothing has the focus while the adventurer walks, so the hand should hide"
	if paused > NEAR:
		return "in the pause menu the hand should point at Resume, while the game is paused: %s" % _say_miss(paused)
	if resumed:
		return "the hand should hide when the pause menu closes (its button loses the focus without a signal)"
	return ""


# Step 26: no dead ends -----------------------------------------------------

func test_s26_title_has_no_dead_ends() -> Variant:
	var title := await _open_title()
	var err := await _walk(title, title.get_node("Menu/NewGame") as Control)
	_close(title)
	return "on the title: " + err if err != "" else ""


func test_s26_options_have_no_dead_ends() -> Variant:
	var title := await _open_title()
	var kept := _keep_settings()
	var err := ""
	for large in [false, true]:
		_set_large_text(large)
		var options := title.get_node("Options") as Control
		options.call(&"open")
		await _settle()
		err = await _walk(options, get_viewport().gui_get_focus_owner())
		options.hide()
		if err != "":
			err = "in Options%s: %s" % [" with Large text" if large else "", err]
			break
	_put_back_settings(kept)
	_close(title)
	return err


func test_s26_controls_have_no_dead_ends() -> Variant:
	var title := await _open_title()
	var kept := _keep_settings()
	var err := ""
	var controls := title.get_node("Options/Controls") as Control
	for large in [false, true]:
		_set_large_text(large)
		(title.get_node("Options") as Control).call(&"open")
		controls.call(&"open")
		await _settle()
		err = await _walk(controls, get_viewport().gui_get_focus_owner())
		if err != "":
			err = "in Controls%s: %s" % [" with Large text" if large else "", err]
			break
	# The grid wraps: left from a key goes to the same row's controller button,
	# up from the first row to the buttons at the bottom.
	if err == "":
		var first_key := _cells(controls)[0]
		var first_pad := _cells(controls)[1]
		first_key.grab_focus()
		await _press(&"ui_left")
		var left_to := get_viewport().gui_get_focus_owner()
		first_key.grab_focus()
		await _press(&"ui_up")
		var up_to := get_viewport().gui_get_focus_owner()
		if left_to != first_pad:
			err = "ui_left from the first keys button should wrap to its controller button, not %s" % _name(left_to)
		elif up_to == null or up_to.get_parent().name != "Buttons":
			err = "ui_up from the first row should wrap to Reset or Back at the bottom, not %s" % _name(up_to)
	controls.call(&"close")
	(title.get_node("Options") as Control).hide()
	_put_back_settings(kept)
	_close(title)
	return err


func test_s26_swap_question_has_no_dead_ends() -> Variant:
	var title := await _open_title()
	var kept := _keep_settings()
	var controls := title.get_node("Options/Controls") as Control
	(title.get_node("Options") as Control).call(&"open")
	controls.call(&"open")
	await _settle()
	# Move left's keys, given D, which Move right uses: the question shows.
	await _press(&"ui_accept")
	_key(KEY_D, true)
	await get_tree().process_frame
	_key(KEY_D, false)
	await _settle()
	var clash := controls.get_node("Clash") as Control
	var err := "pressing D for Move left should ask whether to swap" if not clash.visible else ""
	if err == "":
		err = await _walk(clash, get_viewport().gui_get_focus_owner())
		err = "in the swap question: " + err if err != "" else ""
	controls.call(&"close")
	_put_back_settings(kept)
	_close(title)
	return err


func test_s26_slot_picker_has_no_dead_ends() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var title := await _open_title()
	var picker := title.get_node("SlotPicker") as Control
	picker.call(&"open", true)
	await _settle()
	var err := await _walk(picker, get_viewport().gui_get_focus_owner())
	picker.hide()
	if err == "":
		# Continue with one save, in slot 2: slots 1 and 3 can't be picked.
		saves.call(&"new_run", 2)
		saves.call(&"save_run")
		picker.call(&"open", false)
		await _settle()
		err = await _walk(picker, get_viewport().gui_get_focus_owner())
		err = "in the slot picker for Continue: " + err if err != "" else ""
	else:
		err = "in the slot picker for New Game: " + err
	_close(title)
	return err


func test_s26_pause_and_end_have_no_dead_ends() -> Variant:
	var dungeon := await _open_dungeon()
	var kept := _keep_settings()
	await _keys_in_use()
	var pause := dungeon.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	await _settle()
	var err := await _walk(pause, get_viewport().gui_get_focus_owner())
	err = "in the pause menu: " + err if err != "" else ""
	if err == "":
		var options := pause.get_node("Options") as Control
		options.call(&"open")
		await _settle()
		err = await _walk(options, get_viewport().gui_get_focus_owner())
		err = "in the pause menu's Options: " + err if err != "" else ""
		options.hide()
	pause.call(&"close")
	if err == "":
		var end := dungeon.get_node("EndScreen") as CanvasLayer
		end.call(&"open", "Treasure!", "Test", "Again")
		await _settle()
		err = await _walk(end, get_viewport().gui_get_focus_owner())
		err = "on the end screen: " + err if err != "" else ""
		end.hide()
	_put_back_settings(kept)
	_close_dungeon(dungeon)
	return err


func test_s26_menus_remember_where_you_were() -> Variant:
	var title := await _open_title()
	var kept := _keep_settings()
	var err := ""
	# Options: down to Large text, back out, in again.
	await _focus_by_press(title.get_node("Menu/Options") as Control)
	await _press(&"ui_accept")
	for i in 4:
		await _press(&"ui_down")
	var left_on := get_viewport().gui_get_focus_owner()
	await _press(&"ui_cancel")
	var back_on := get_viewport().gui_get_focus_owner()
	await _press(&"ui_accept")
	var again_on := get_viewport().gui_get_focus_owner()
	if back_on == null or back_on.name != "Options":
		err = "leaving Options should put the focus back on the title's Options button, not %s" % _name(back_on)
	elif again_on != left_on:
		err = "Options opened again should focus %s, where you left it, not %s" % [_name(left_on), _name(again_on)]
	# Controls: two rows down and across, back out, in again.
	var controls_button := title.get_node("Options/Panel/Scroll/Menu/Controls") as Control
	if err == "":
		controls_button.grab_focus()
		await _press(&"ui_accept")
		for action in [&"ui_down", &"ui_down", &"ui_right"]:
			await _press(action)
		left_on = get_viewport().gui_get_focus_owner()
		await _press(&"ui_cancel")
		back_on = get_viewport().gui_get_focus_owner()
		await _press(&"ui_accept")
		again_on = get_viewport().gui_get_focus_owner()
		if back_on != controls_button:
			err = "leaving Controls should put the focus back on Options' Controls button, not %s" % _name(back_on)
		elif again_on != left_on:
			err = "Controls opened again should focus %s, where you left it, not %s" % [_name(left_on), _name(again_on)]
		await _press(&"ui_cancel")
	# Leaving by Back: Back isn't remembered.
	if err == "":
		var options_back := title.get_node("Options/Panel/Scroll/Menu/Back") as Control
		var before_back := get_viewport().gui_get_focus_owner()
		await _focus_by_press(options_back)
		await _press(&"ui_accept")
		await _press(&"ui_accept")
		again_on = get_viewport().gui_get_focus_owner()
		if again_on == options_back or again_on != before_back:
			err = "after leaving Options by Back, opening it again should focus %s, the item before Back, not %s" % [
					_name(before_back), _name(again_on)]
		await _press(&"ui_cancel")
	# The slot picker: Slot 2, back out, in again.
	if err == "":
		await _focus_by_press(title.get_node("Menu/NewGame") as Control)
		await _press(&"ui_accept")
		await _press(&"ui_down")
		left_on = get_viewport().gui_get_focus_owner()
		await _press(&"ui_cancel")
		back_on = get_viewport().gui_get_focus_owner()
		await _press(&"ui_accept")
		again_on = get_viewport().gui_get_focus_owner()
		if back_on == null or back_on.name != "NewGame":
			err = "leaving the slot picker should put the focus back on New Game, not %s" % _name(back_on)
		elif again_on != left_on:
			err = "the slot picker opened again should focus %s, not %s" % [_name(left_on), _name(again_on)]
	_put_back_settings(kept)
	_close(title)
	if err != "":
		return err
	# The pause menu is the exception: it opens on Resume every time.
	var dungeon := await _open_dungeon()
	await _keys_in_use()
	var pause := dungeon.get_node("PauseMenu") as CanvasLayer
	pause.call(&"open")
	await _settle()
	await _press(&"ui_down")
	pause.call(&"close")
	pause.call(&"open")
	await _settle()
	var opened_on := _name(get_viewport().gui_get_focus_owner())
	pause.call(&"close")
	_close_dungeon(dungeon)
	if opened_on != '"Resume"':
		return "the pause menu should open on Resume every time, so Start then A resumes; it opened on %s" % opened_on
	return ""


func test_s26_coming_back_with_the_mouse() -> Variant:
	var title := await _open_title()
	var kept := _keep_settings()
	var options := title.get_node("Options") as Control
	await _focus_by_press(title.get_node("Menu/Options") as Control)
	await _press(&"ui_accept")
	await _settle()
	_mouse_motion(Vector2(2, 2))
	await _settle()
	options.call(&"close")
	await _settle()
	var focused := _name(get_viewport().gui_get_focus_owner())
	await _keys_in_use()
	await _settle()
	var with_keys := _name(get_viewport().gui_get_focus_owner())
	_put_back_settings(kept)
	_close(title)
	if focused != "nothing":
		return "back from Options with the mouse in use, nothing should be picked out (the menus' mouse rule), but %s is" % focused
	if with_keys != '"Options"':
		return "the first key after that should pick out the button you left, Options, not %s" % with_keys
	return ""


# Step 27: an on-screen keyboard ---------------------------------------------

func test_s27_typing_actions() -> Variant:
	var wanted: Dictionary[StringName, Array] = {
		&"text_delete": [[KEY_BACKSPACE], [JOY_BUTTON_LEFT_SHOULDER]],
		&"text_space": [[KEY_SPACE], [JOY_BUTTON_RIGHT_SHOULDER]],
		&"text_done": [[KEY_ENTER, KEY_KP_ENTER], [JOY_BUTTON_START]],
	}
	for action in wanted:
		if not InputMap.has_action(action):
			return "add the action %s to the Input Map" % action
		var keys: Array = []
		var buttons: Array = []
		for event in InputMap.action_get_events(action):
			var key := event as InputEventKey
			if key != null:
				keys.append(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
			elif event is InputEventJoypadButton:
				buttons.append((event as InputEventJoypadButton).button_index)
		keys.sort()
		var want_keys: Array = wanted[action][0].duplicate()
		want_keys.sort()
		if keys != want_keys or buttons != wanted[action][1]:
			return "%s should be the keys %s and the button %s, not %s and %s" % [
					action, want_keys.map(OS.get_keycode_string), wanted[action][1],
					keys.map(OS.get_keycode_string), buttons]
	return ""


func test_s27_keyboard_scene() -> Variant:
	if not ResourceLoader.exists(KEYBOARD_SCENE):
		return "make the keyboard scene, %s" % KEYBOARD_SCENE
	if FileAccess.get_file_as_string(KEYBOARD_SCENE).contains('type="Button"'):
		return "the keys are made in code: keyboard.tscn should hold no Button"
	var keyboard := (load(KEYBOARD_SCENE) as PackedScene).instantiate() as Control
	add_child(keyboard)
	await get_tree().process_frame
	var hidden_at_start := not keyboard.visible
	var submitted := _signal_args(keyboard, "submitted")
	var has_canceled := keyboard.has_signal(&"canceled")
	var keys := keyboard.get_node("Panel/Box/Rows").find_children("*", "Button", true, false)
	var texts: Array[String] = []
	var bouncy := true
	var left_to_the_hand := true
	for key: Button in keys:
		texts.append(key.text)
		bouncy = bouncy and key.offset_transform_enabled
		left_to_the_hand = left_to_the_hand and key.is_in_group(&"no_cursor")
	_close(keyboard)
	var wanted: Array[String] = []
	for row in KEY_ROWS:
		for letter in row:
			wanted.append(letter)
	wanted.append_array(["Space", "Delete", "Done"])
	if not hidden_at_start:
		return "the keyboard should hide itself in _ready() until open() is called"
	if submitted.size() != 1 or submitted[0]["type"] != TYPE_STRING or not has_canceled:
		return "the keyboard needs signal submitted(text: String) and signal canceled"
	if texts != wanted:
		return "Rows should hold the keys %s, made in _ready(); found %s" % [", ".join(wanted), ", ".join(texts)]
	if not bouncy:
		return "every key needs offset_transform_enabled for its bounce"
	if not left_to_the_hand:
		return "every key should be in the group no_cursor: a lit key shows the focus, and the hand would cover its neighbour"
	return ""


func test_s27_typing_mira_with_actions() -> Variant:
	var keyboard := await _open_keyboard()
	var got: Array[String] = []
	keyboard.connect(&"submitted", func(text: String) -> void: got.append(text))
	var err := await _type_with_actions("MIRA")
	var hand_hidden := not (_cursor().get_node("Hand") as CanvasItem).visible
	await _press(&"text_space")
	await _press(&"text_done")
	var hidden := not keyboard.visible
	_close(keyboard)
	if err != "":
		return err
	if got != ["MIRA"]:
		return "typing M, I, R, A with the arrows and confirm, then a space and Done, should submit \"MIRA\" (no space at the end), not %s" % [got]
	if not hidden:
		return "the keyboard should hide when Done is pressed"
	if not hand_hidden:
		return "the focus cursor's hand should leave the keys alone (group no_cursor)"
	return ""


func test_s27_delete_space_and_limit() -> Variant:
	var keyboard := await _open_keyboard("AB")
	await _press(&"text_space")
	var spaced: String = keyboard.get(&"text")
	await _press(&"text_delete")
	await _press(&"text_delete")
	var deleted: String = keyboard.get(&"text")
	for i in 12:
		await _press(&"ui_accept")
	var full: String = keyboard.get(&"text")
	var field: String = (keyboard.get_node("Panel/Box/Top/Field") as Label).text
	_close(keyboard)
	if spaced != "AB ":
		return "text_space after \"AB\" should give \"AB \", not \"%s\"" % spaced
	if deleted != "A":
		return "text_delete twice after \"AB \" should leave \"A\", not \"%s\"" % deleted
	if full != "AAAAAAAAAA":
		return "the text should stop at 10 letters: pressing A 12 times after \"A\" gave \"%s\"" % full
	if field != full:
		return "the field shows \"%s\": a full text has no line after it" % field
	return ""


func test_s27_real_keyboard_types() -> Variant:
	var keyboard := await _open_keyboard()
	var got: Array[String] = []
	keyboard.connect(&"submitted", func(text: String) -> void: got.append(text))
	for letter in "mira":
		await _type_key(OS.find_keycode_from_string(letter.to_upper()), letter.unicode_at(0))
	var typed: String = keyboard.get(&"text")
	var focus_stayed := _name(get_viewport().gui_get_focus_owner()) == '"A"'
	await _type_key(KEY_SPACE, 32)
	var spaced: String = keyboard.get(&"text")
	await _type_key(KEY_BACKSPACE, 0)
	await _type_key(KEY_ENTER, 0)
	_close(keyboard)
	if typed != "MIRA" or not focus_stayed:
		return "typing m, i, r, a on a real keyboard should give \"MIRA\" and leave the focus on A; got \"%s\"" % typed
	if spaced != "MIRA ":
		return "Space on a real keyboard should add a space, not press the focused key: got \"%s\"" % spaced
	if got != ["MIRA"]:
		return "Backspace, then Enter, should submit \"MIRA\" (Enter is Done, not the focused key), not %s" % [got]
	return ""


func test_s27_back_cancels() -> Variant:
	var keyboard := await _open_keyboard("ED")
	var canceled := [0]
	var submitted := [0]
	keyboard.connect(&"canceled", func() -> void: canceled[0] += 1)
	keyboard.connect(&"submitted", func(_typed: String) -> void: submitted[0] += 1)
	await _press(&"ui_cancel")
	var hidden := not keyboard.visible
	_close(keyboard)
	if canceled[0] != 1 or submitted[0] != 0 or not hidden:
		return "ui_cancel should hide the keyboard and emit canceled once (canceled %d, submitted %d)" % [canceled[0], submitted[0]]
	return ""


func test_s27_keys_bounce_and_sound() -> Variant:
	var keyboard := await _open_keyboard()
	var key := keyboard.get_node("Panel/Box/Rows").find_children("*", "Button", true, false)[0] as Button
	var at := key.position
	await _press(&"ui_accept")
	var grown := key.offset_transform_scale
	var sound := keyboard.get_node("Sound") as AudioStreamPlayer
	var typed_sound := sound.stream.resource_path if sound.stream != null else ""
	await _press(&"text_delete")
	var deleted_sound := sound.stream.resource_path if sound.stream != null else ""
	await get_tree().create_timer(0.5).timeout
	var settled := key.offset_transform_scale
	var moved := key.position != at
	_close(keyboard)
	if grown.x <= 1.05:
		return "a key should grow when it types (offset_transform_scale %s just after)" % grown
	if not settled.is_equal_approx(Vector2.ONE):
		return "the key should settle back to its size, not %s" % settled
	if moved:
		return "the bounce must not move the key in its row: tween offset_transform_scale, not the size"
	if typed_sound != "res://assets/audio/sfx_key.wav" or deleted_sound != "res://assets/audio/sfx_delete.wav":
		return "typing should play sfx_key and deleting sfx_delete, not %s and %s" % [typed_sound, deleted_sound]
	return ""


func test_s27_keyboard_has_no_dead_ends() -> Variant:
	var keyboard := await _open_keyboard()
	var err := await _walk(keyboard, get_viewport().gui_get_focus_owner())
	var keys := {}
	for key: Button in keyboard.get_node("Panel/Box/Rows").find_children("*", "Button", true, false):
		keys[key.text] = key
	# Down from V, the bottom row's Space; up from A, round to Space too.
	var down_from_v := ""
	var up_from_a := ""
	if err == "":
		(keys["V"] as Control).grab_focus()
		await _press(&"ui_down")
		down_from_v = _name(get_viewport().gui_get_focus_owner())
		(keys["A"] as Control).grab_focus()
		await _press(&"ui_up")
		up_from_a = _name(get_viewport().gui_get_focus_owner())
	_close(keyboard)
	if err != "":
		return "on the keyboard: " + err
	if down_from_v != '"Space"' or up_from_a != '"Space"':
		return "down from V and up from A should both reach Space, the key nearest below or round the top; got %s and %s" % [
				down_from_v, up_from_a]
	return ""


func test_s27_columns_line_up() -> Variant:
	var kept := _keep_settings()
	var err := ""
	for large: bool in [false, true]:
		_set_large_text(large)
		var keyboard := await _open_keyboard()
		await get_tree().process_frame
		var keys := {}
		for key: Button in keyboard.get_node("Panel/Box/Rows").find_children("*", "Button", true, false):
			keys[key.text] = key
		var text_size := "Large text" if large else "normal text"
		for column in KEY_ROWS[0].length():
			var top: Button = keys[KEY_ROWS[0][column]]
			for row in KEY_ROWS:
				if err == "" and column < row.length():
					var key: Button = keys[row[column]]
					if absf(key.global_position.x - top.global_position.x) > 0.5 or key.size.x != top.size.x:
						err = "with %s, %s should sit under %s, the same width: open() calls _size_keys()" % [
								text_size, key.text, top.text]
		if err == "" and not large and (keys["I"] as Button).size.x != 16.0:
			err = "with normal text a letter key is 16 px wide, not %s" % (keys["I"] as Button).size.x
		_close(keyboard)
	_put_back_settings(kept)
	return err


func test_s27_holding_backspace() -> Variant:
	var keyboard := await _open_keyboard("ABC")
	for echo: bool in [false, true, true]:
		var key := InputEventKey.new()
		key.keycode = KEY_BACKSPACE
		key.physical_keycode = KEY_BACKSPACE
		key.pressed = true
		key.echo = echo
		Input.parse_input_event(key)
		await get_tree().process_frame
	_key(KEY_BACKSPACE, false)
	await get_tree().process_frame
	var left: String = keyboard.get(&"text")
	_close(keyboard)
	if left != "":
		return "holding Backspace should keep deleting (its repeats are echo events): \"ABC\" left \"%s\"" % left
	return ""


func test_s27_mouse_types() -> Variant:
	var keyboard := await _open_keyboard()
	var b := keyboard.get("_keys")["B"] as Button
	var at := get_tree().root.get_final_transform() * b.get_global_rect().get_center()
	_mouse_motion(at)
	await get_tree().process_frame
	await get_tree().process_frame
	var lit := b.has_focus()
	for pressed: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		click.position = at
		click.global_position = at
		Input.parse_input_event(click)
		await get_tree().process_frame
	var typed: String = keyboard.get("text")
	_close(keyboard)
	await _keys_in_use()
	if not lit:
		return "pointing at a key should light it: mouse_entered.connect(key.grab_focus)"
	if typed != "B":
		return "clicking B should type B, not %s" % JSON.stringify(typed)
	return ""


func test_s27_keyboard_runs_alone() -> Variant:
	get_tree().change_scene_to_file(KEYBOARD_SCENE)
	await _settle()
	var keyboard := get_tree().current_scene
	var shown := keyboard != null and (keyboard as CanvasItem).visible
	var focused := _name(get_viewport().gui_get_focus_owner())
	var connected := keyboard != null and keyboard.get_signal_connection_list(&"submitted").size() == 1 \
			and keyboard.get_signal_connection_list(&"canceled").size() == 1
	_close(keyboard)
	if not connected:
		return "run on its own, the keyboard should connect submitted and canceled to print what it gives back"
	if not shown:
		return "run on its own (F6), the keyboard should open itself: get_tree().current_scene == self"
	if focused != '"A"':
		return "open() should focus A, not %s" % focused
	return ""


func test_s28_keyboard_answers() -> Variant:
	var keyboard := await _open_keyboard("MIRA ")
	var answered := _signal_args(keyboard, "answered")
	var answers: Array = []
	if answered.size() == 1:
		keyboard.connect(&"answered", func(text: Variant) -> void: answers.append(text))
	await _press(&"text_done")
	keyboard.call(&"open", "Test", "")
	await get_tree().process_frame
	await _press(&"ui_cancel")
	_close(keyboard)
	if answered.size() != 1:
		return "the keyboard needs signal answered(text: Variant), emitted whichever way it closes"
	if answers != ["MIRA", null]:
		return "answered should give the text after Done (\"MIRA\") and null after Back, not %s" % [answers]
	return ""


func test_s28_saves_keep_a_name() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1, "MIRA")
	var saved: int = saves.call(&"save_run")
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(saves.call(&"slot_path", 1)))
	saves.call(&"new_run", 2)
	var fresh_name: String = saves.get(&"slot_name")
	var named: String = saves.call(&"name_of", 1)
	var loaded: bool = saves.call(&"load_run", 1)
	var loaded_name: String = saves.get(&"slot_name")
	if saved != OK:
		return "the test couldn't save a run (error %d)" % saved
	if data is not Dictionary or (data as Dictionary).get("name") != "MIRA":
		return "save_run() should write the run's name as a \"name\" key: new_run(1, \"MIRA\") saved %s" % JSON.stringify(data)
	if (data as Dictionary).get("version") != 1.0:
		return "the version stays 1: an older game reading this save ignores the name"
	if fresh_name != "":
		return "new_run(2) with no name should leave slot_name \"\", not \"%s\"" % fresh_name
	if named != "MIRA":
		return "Saves.name_of(1) should give \"MIRA\", not \"%s\"" % named
	if not loaded or loaded_name != "MIRA":
		return "load_run(1) should set slot_name to \"MIRA\", not \"%s\"" % loaded_name
	return ""


func test_s28_old_saves_load_with_no_name() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_write_old_save(2)
	saves.set(&"slot_name", "LEFTOVER")
	var loaded: bool = saves.call(&"load_run", 2)
	var loaded_name: String = saves.get(&"slot_name")
	var named: String = saves.call(&"name_of", 2)
	if not loaded:
		return "a save from before names (no \"name\" key) should still load"
	if loaded_name != "" or named != "":
		return "a save with no \"name\" gets the default, \"\": slot_name is \"%s\", name_of(2) \"%s\"" % [loaded_name, named]
	return ""


func test_s28_picker_shows_names() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1, "MIRA")
	saves.call(&"save_run")
	_write_old_save(2)
	var title := await _open_title()
	var picker := title.get_node("SlotPicker") as Control
	picker.call(&"open", false)
	await _settle()
	var texts: Array[String] = []
	for slot in ["Slot1", "Slot2", "Slot3"]:
		texts.append((picker.get_node("Panel/Menu/" + slot) as Button).text)
	_close(title)
	var when := RegEx.create_from_string("^MIRA  \\d\\d-\\d\\d \\d\\d:\\d\\d$")
	if when.search(texts[0]) == null:
		return "slot 1, saved as MIRA, should read \"MIRA  12-08 17:15\" (its date and time), not \"%s\"" % texts[0]
	if texts[1] != "Slot 2  12-01 09:30":
		return "slot 2, saved before names, should read \"Slot 2  12-01 09:30\", not \"%s\"" % texts[1]
	if texts[2] != "Slot 3  empty":
		return "slot 3 has no save: \"Slot 3  empty\", not \"%s\"" % texts[2]
	return ""


func test_s28_new_game_asks_for_a_name() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var title := await _open_title_as_scene()
	await _press(&"ui_accept")
	await _settle()
	await _press(&"ui_accept")
	await _settle()
	var keyboard := title.get_node_or_null("SlotPicker/Keyboard") as Control
	var asked := keyboard != null and keyboard.visible
	var heading := (keyboard.get_node("Panel/Box/Top/Heading") as Label).text if asked else ""
	var picker_shown := (title.get_node("SlotPicker") as CanvasItem).visible
	var err := await _type_with_actions("MIRA") if asked else ""
	await _press(&"text_done")
	await get_tree().create_timer(0.6).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	var run: Array = [saves.get(&"slot"), saves.get(&"slot_name")]
	_close(current)
	if is_instance_valid(title):
		_close(title)
	if not asked:
		return "New Game > Slot 1 should open the keyboard, SlotPicker/Keyboard, to name the save"
	if heading != "Name this save" or not picker_shown:
		return "the keyboard should open over the slots with the heading \"Name this save\", not \"%s\"" % heading
	if err != "":
		return err
	if opened != DUNGEON_SCENE:
		return "Done on the keyboard should start the game; it opened %s" % opened
	if run != [1, "MIRA"]:
		return "the new run should be slot 1 named MIRA, not slot %s named \"%s\"" % run
	return ""


func test_s28_back_from_the_name() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var title := await _open_title_as_scene()
	var picker := title.get_node("SlotPicker") as Control
	var chosen: Array = []
	picker.connect(&"chosen", func(slot: int, slot_name: String) -> void: chosen.append([slot, slot_name]))
	await _press(&"ui_accept")
	await _settle()
	(picker.get_node("Panel/Menu/Slot2") as Control).grab_focus()
	await _press(&"ui_accept")
	await _settle()
	var keyboard := picker.get_node("Keyboard") as Control
	var asked := keyboard.visible
	await _press(&"ui_cancel")
	await _settle()
	var back_on := _name(get_viewport().gui_get_focus_owner())
	var on_slot_2 := get_viewport().gui_get_focus_owner() == picker.get_node("Panel/Menu/Slot2")
	var still_picking := picker.visible and not keyboard.visible
	# Once more, and this time Done, with A typed.
	await _press(&"ui_accept")
	await _settle()
	await _press(&"ui_accept")
	await _press(&"text_done")
	await get_tree().create_timer(0.6).timeout
	var current := get_tree().current_scene
	var run: Array = [saves.get(&"slot"), saves.get(&"slot_name")]
	_close(current)
	if is_instance_valid(title):
		_close(title)
	if not asked:
		return "New Game > Slot 2 should open the keyboard"
	if not still_picking or not on_slot_2:
		return "Back on the keyboard should return to the slots, on Slot 2 (the focus is on %s)" % back_on
	if chosen != [[2, "A"]]:
		return "after Back, then Done, chosen should be emitted once, with [2, \"A\"]: got %s. Await answered, not submitted: after Back an await on submitted never ends, and resumes at the next Done" % [chosen]
	if run != [2, "A"]:
		return "the new run should be slot 2 named A, not slot %s named \"%s\"" % run
	return ""


func test_s28_new_game_over_a_save_offers_its_name() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1, "MIRA")
	saves.call(&"save_run")
	var title := await _open_title_as_scene()
	await _press(&"ui_accept")
	await _settle()
	await _press(&"ui_accept")
	await _settle()
	var keyboard := title.get_node("SlotPicker/Keyboard") as Control
	var offered: String = keyboard.get(&"text")
	await _press(&"ui_cancel")
	_close(title)
	if offered != "MIRA":
		return "New Game over a save named MIRA should open the keyboard with MIRA typed in, not \"%s\"" % offered
	return ""


func test_s28_continue_asks_nothing() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1, "MIRA")
	saves.call(&"save_run")
	saves.set(&"slot_name", "")
	var title := await _open_title_as_scene()
	(title.get_node("Menu/Continue") as Control).grab_focus()
	await _press(&"ui_accept")
	await _settle()
	await _press(&"ui_accept")
	var asked := (title.get_node("SlotPicker/Keyboard") as CanvasItem).visible
	await get_tree().create_timer(0.6).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	var loaded_name: String = saves.get(&"slot_name")
	_close(current)
	if is_instance_valid(title):
		_close(title)
	if asked:
		return "Continue shouldn't ask for a name: the save has one"
	if opened != DUNGEON_SCENE or loaded_name != "MIRA":
		return "Continue > Slot 1 should open the dungeon with the run named MIRA; it opened %s named \"%s\"" % [opened, loaded_name]
	return ""


func test_s28_long_names_fit() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var kept := _keep_settings()
	for slot in [1, 2, 3]:
		saves.call(&"new_run", slot, "WWWWWWWWWW")
		saves.call(&"save_run")
	var err := ""
	for large: bool in [false, true]:
		_set_large_text(large)
		var title := await _open_title()
		var picker := title.get_node("SlotPicker") as Control
		picker.call(&"open", false)
		await _settle()
		var panel := (picker.get_node("Panel") as Control).get_global_rect()
		if err == "" and not get_viewport().get_visible_rect().encloses(panel):
			err = "with %s, the slot picker (%s) should fit on the screen with three ten-letter names" % [
					"Large text" if large else "normal text", panel]
		_close(title)
	_put_back_settings(kept)
	return err


# Helpers ---------------------------------------------------------------------

const KEYBOARD_SCENE := "res://shell/keyboard.tscn"
const KEY_ROWS: Array[String] = ["ABCDEFG", "HIJKLMN", "OPQRSTU", "VWXYZ"]


# Opens a keyboard of its own, with the keyboard in use.
func _open_keyboard(start_text := "") -> Control:
	var keyboard := (load(KEYBOARD_SCENE) as PackedScene).instantiate() as Control
	add_child(keyboard)
	await get_tree().process_frame
	await _keys_in_use()
	keyboard.call(&"open", "Test", start_text)
	await get_tree().process_frame
	return keyboard


# Types a word on the keyboard's keys with the arrows and confirm alone,
# going to each letter the way a player would: rows first, then along.
func _type_with_actions(word: String) -> String:
	for letter in word:
		var to := _cell(letter)
		for i in 16:
			var at := _cell(_name(get_viewport().gui_get_focus_owner()).trim_prefix('"').trim_suffix('"'))
			if at == to:
				break
			if at.y < 0:
				return "the focus left the letters on the way to %s" % letter
			if at.y != to.y:
				await _press(&"ui_down" if to.y > at.y else &"ui_up")
			else:
				await _press(&"ui_right" if to.x > at.x else &"ui_left")
		if _cell(_name(get_viewport().gui_get_focus_owner()).trim_prefix('"').trim_suffix('"')) != to:
			return "the arrows didn't reach %s from A: the focus is on %s" % [letter, _name(get_viewport().gui_get_focus_owner())]
		await _press(&"ui_accept")
	return ""


# A letter's column and row on the keyboard, or (-1, -1).
func _cell(letter: String) -> Vector2i:
	for row in KEY_ROWS.size():
		var column := KEY_ROWS[row].find(letter)
		if letter.length() == 1 and column >= 0:
			return Vector2i(column, row)
	return Vector2i(-1, -1)


# Presses and releases a real key that types `unicode`.
func _type_key(code: Key, unicode: int) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.unicode = unicode
	key.pressed = true
	Input.parse_input_event(key)
	await get_tree().process_frame
	key = key.duplicate() as InputEventKey
	key.pressed = false
	Input.parse_input_event(key)
	await get_tree().process_frame


func _signal_args(node: Object, signal_name: StringName) -> Array:
	for info: Dictionary in node.get_signal_list():
		if info["name"] == signal_name:
			return info["args"]
	return []


const DIRECTIONS: Array[StringName] = [&"ui_up", &"ui_down", &"ui_left", &"ui_right"]


# Walks a screen: from each control in it the player can focus, presses each
# direction and notes where the focus goes. Where a press sends the focus
# depends only on where it is, so these are all the moves a player has.
# Returns "" or what is wrong: the focus lost or sent out of the screen, a
# focused control its scroll container doesn't show, a control that can't be
# reached from start, or one with no way back to it.
func _walk(screen: Node, start: Control) -> String:
	var controls := _focusables(screen)
	if start == null or not controls.has(start):
		return "the screen should open with one of its own controls focused, not %s" % _name(start)
	var moves: Dictionary[Control, Array] = {}
	for control in controls:
		var to: Array[Control] = []
		for action in DIRECTIONS:
			control.grab_focus()
			await get_tree().process_frame
			await _press(action)
			var now := get_viewport().gui_get_focus_owner()
			if now == null:
				return "%s from %s loses the focus" % [action, _name(control)]
			if not controls.has(now):
				return "%s from %s sends the focus out of the screen, to %s" % [action, _name(control), _name(now)]
			if not _shown_by_scroll(now):
				return "%s from %s focuses %s, but its scroll container doesn't scroll to show it" % [
						action, _name(control), _name(now)]
			to.append(now)
		moves[control] = to
	var from_start := _reach(moves, start)
	for control in controls:
		if not from_start.has(control):
			return "%s can't be reached from %s with ui_up, ui_down, ui_left and ui_right" % [_name(control), _name(start)]
		if not _reach(moves, control).has(start):
			return "%s is a dead end: no way back to %s" % [_name(control), _name(start)]
	return ""


# Every control the player can focus in the screen now.
func _focusables(screen: Node) -> Array[Control]:
	var found: Array[Control] = []
	for node in screen.find_children("*", "Control", true, false):
		var control := node as Control
		if control.is_visible_in_tree() and control.focus_mode == Control.FOCUS_ALL \
				and not (control is BaseButton and (control as BaseButton).disabled):
			found.append(control)
	return found


# The controls the moves reach from start, start among them.
func _reach(moves: Dictionary[Control, Array], start: Control) -> Array[Control]:
	var seen: Array[Control] = [start]
	var i := 0
	while i < seen.size():
		for next: Control in moves[seen[i]]:
			if not seen.has(next):
				seen.append(next)
		i += 1
	return seen


# Whether every scroll container round the control shows it whole.
func _shown_by_scroll(control: Control) -> bool:
	var parent := control.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			var view := (parent as Control).get_global_rect().grow(1.0)
			if not view.encloses(control.get_global_rect()):
				return false
		parent = parent.get_parent()
	return true


func _name(control: Control) -> String:
	if control == null:
		return "nothing"
	if control is Button and (control as Button).text != "":
		return '"%s"' % (control as Button).text
	return String(control.name)


# The Controls screen's binding buttons, row by row: keys, then controller.
func _cells(controls: Node) -> Array[Button]:
	var found: Array[Button] = []
	for child in controls.get_node("Panel/Scroll/Menu/Grid").get_children():
		if child is Button:
			found.append(child)
	return found


# Moves the focus to a control with ui_down presses, as a player would.
func _focus_by_press(control: Control) -> void:
	for i in 12:
		if control.has_focus():
			return
		await _press(&"ui_down")


func _keys_in_use() -> void:
	_key(KEY_SHIFT, true)
	await get_tree().process_frame
	_key(KEY_SHIFT, false)
	await get_tree().process_frame


func _keep_settings() -> Dictionary:
	var settings := get_tree().root.get_node("Settings")
	return {"volumes": (settings.get(&"volumes") as Dictionary).duplicate(), "large_text": settings.get(&"large_text")}


func _put_back_settings(kept: Dictionary) -> void:
	var settings := get_tree().root.get_node("Settings")
	(settings.get(&"volumes") as Dictionary).merge(kept["volumes"], true)
	settings.set(&"large_text", kept["large_text"])
	settings.call(&"apply")


func _set_large_text(on: bool) -> void:
	var settings := get_tree().root.get_node("Settings")
	settings.set(&"large_text", on)
	settings.call(&"apply")


func _cursor() -> CanvasLayer:
	return get_tree().root.get_node("FocusCursor") as CanvasLayer


# Opens the title, with the keyboard in use, so its first button has the focus.
func _open_title() -> Control:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate() as Control
	add_child(title)
	await get_tree().process_frame
	_key(KEY_SHIFT, true)
	await get_tree().process_frame
	_key(KEY_SHIFT, false)
	await get_tree().process_frame
	return title


# How far the hand's fingertip is from the middle of the control's left side,
# in pixels, or INF when the hand is hidden.
func _miss(hand: AnimatedSprite2D, control: Control) -> float:
	if not hand.visible or control == null:
		return INF
	var left_middle := control.get_global_transform_with_canvas() * Vector2(0.0, control.size.y / 2.0)
	return (hand.position + FINGERTIP).distance_to(left_middle)


func _say_miss(miss: float) -> String:
	return "the hand is hidden" if miss == INF else "%.1f px off" % miss


# Waits 0.4 s of game time, paused or not, for the hand to arrive.
func _settle() -> void:
	await get_tree().create_timer(0.4).timeout
	await get_tree().process_frame


func _silence() -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = 8000
	var data := PackedByteArray()
	data.resize(8000)
	wav.data = data
	return wav


func _mouse_motion(at: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	Input.parse_input_event(motion)


func _key(code: Key, pressed: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = pressed
	Input.parse_input_event(key)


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


# Opens the dungeon at the root of the game, as the title opens it.
func _open_dungeon() -> Node2D:
	var saves := get_tree().root.get_node("Saves")
	_saved_state = saves.get(&"state")
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(dungeon)
	get_tree().current_scene = dungeon
	for i in 2:
		await get_tree().physics_frame
	return dungeon


func _close_dungeon(dungeon: Node) -> void:
	_close(dungeon)
	get_tree().paused = false
	get_tree().root.get_node("Saves").set(&"state", _saved_state)


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Writes a save in slot n as games before step 28 did: no "name" key.
func _write_old_save(n: int) -> void:
	var saves := get_tree().root.get_node("Saves")
	DirAccess.make_dir_recursive_absolute(saves.get(&"save_dir"))
	var state: Dictionary = (saves.get(&"defaults") as Dictionary).duplicate(true)
	var data := {"version": 1, "saved_at": "2026-12-01T09:30:00", "state": state}
	var file := FileAccess.open(saves.call(&"slot_path", n), FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


# The title as the current scene, so New Game can change scene, with the
# keyboard in use and New Game focused.
func _open_title_as_scene() -> Control:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate() as Control
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await get_tree().process_frame
	await _keys_in_use()
	(title.get_node("Menu/NewGame") as Control).grab_focus()
	await get_tree().process_frame
	return title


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
