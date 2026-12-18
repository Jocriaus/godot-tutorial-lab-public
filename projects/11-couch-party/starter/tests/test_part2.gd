# SPDX-License-Identifier: MIT
# Tests for Parts 2 and 3 (steps 8 to 18): up to four players, the arena
# and the camera. They reach the game only through paths, node names and
# dynamic calls, so this file loads in the project as it stands after any
# step. Controllers are simulated: events
# with their device numbers, sent through Input as a real controller's are.
extends Node

const PARK_SCENE := "res://scenes/park.tscn"
const GUEST_SCENE := "res://scenes/guest.tscn"
const KEYBOARD := 16
## Open grass below the pond, room to walk a little every way.
const LEFT_SPOT := Vector2(300, 264)
const RIGHT_SPOT := Vector2(340, 264)

# Every key, button and stick a test has sent down, so _let_go() can let go
# of each: Input keeps them held from one test to the next otherwise.
var _held_keys: Array[Vector2i] = []
var _held_buttons: Array[Vector2i] = []
var _held_sticks: Array[Vector2i] = []


# Step 8: which device pressed it -----------------------------------------

func test_s08_guest_has_player_input() -> Variant:
	var guest := (load(GUEST_SCENE) as PackedScene).instantiate()
	var input := guest.get_node_or_null("PlayerInput")
	var script := input.get_script() as Script if input != null else null
	var err := ""
	if script == null or script.resource_path != "res://scripts/player_input.gd":
		err = "the guest needs a PlayerInput node with res://scripts/player_input.gd"
	elif guest.get(&"device") != -1:
		err = "a guest's Device should default to All Devices (-1), not %s" % guest.get(&"device")
	else:
		add_child(guest)
		if input.process_mode != Node.PROCESS_MODE_ALWAYS or input.process_physics_priority != 100:
			err = "PlayerInput should process Always, with physics priority 100"
		elif input.get(&"device") != -1:
			err = "the guest should give its Device to its PlayerInput"
		else:
			guest.set(&"device", 2)
			if input.get(&"device") != 2:
				err = "setting a guest's Device should set its PlayerInput's too"
	guest.free()
	return err


func test_s08_event_device_numbers() -> Variant:
	if InputEvent.DEVICE_ID_KEYBOARD != 16 or InputEvent.DEVICE_ID_MOUSE != 32:
		return "the keyboard should be device 16 and the mouse 32"
	return ""


# The park's guests in step 8: one on the keyboard, one on controller 1. From
# step 10 the park makes a guest for each seat instead.
func test_s08_s09_park_guests_on_their_devices() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate()
	var first := park.get_node_or_null("Guests/Guest")
	var second := park.get_node_or_null("Guests/Guest2")
	var err := ""
	if first == null or second == null:
		err = "the park's Guests should hold Guest and Guest2"
	elif first.get(&"device") != KEYBOARD or second.get(&"device") != 0:
		err = "Guest should be on the Keyboard (16) and Guest2 on Controller 1 (0), not %s and %s" % [
				first.get(&"device"), second.get(&"device")]
	park.free()
	return err


func test_s08_keyboard_moves_only_its_guest() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, 0])
	await _wait_physics(2)
	var at: Array[Vector2] = [guests[0].position, guests[1].position]
	_key(KEY_W, true)
	await _wait_physics(12)
	var moved: Array[float] = [at[0].y - guests[0].position.y, guests[1].position.distance_to(at[1])]
	await _let_go()
	_close(park)
	if moved[0] < 5.0:
		return "W on the keyboard should walk the keyboard's guest up, moved %.1f px" % moved[0]
	if moved[1] > 0.01:
		return "W on the keyboard moved controller 1's guest %.2f px" % moved[1]
	return ""


func test_s08_controller_moves_only_its_guest() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, 0])
	await _wait_physics(2)
	var at: Array[Vector2] = [guests[0].position, guests[1].position]
	_stick(1, JOY_AXIS_LEFT_X, -1.0)
	await _wait_physics(12)
	var by_other := [guests[0].position.distance_to(at[0]), guests[1].position.distance_to(at[1])]
	await _let_go()
	_stick(0, JOY_AXIS_LEFT_X, -1.0)
	await _wait_physics(12)
	var moved: Array[float] = [guests[0].position.distance_to(at[0]), at[1].x - guests[1].position.x]
	await _let_go()
	_close(park)
	if by_other[0] > 0.01 or by_other[1] > 0.01:
		return "controller 2's stick moved a guest that isn't on controller 2"
	if moved[1] < 5.0:
		return "controller 1's stick should walk its guest left, moved %.1f px" % moved[1]
	if moved[0] > 0.01:
		return "controller 1's stick moved the keyboard's guest %.2f px" % moved[0]
	return ""


func test_s08_s14_action_waves_only_its_guest() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, 0])
	await _wait_physics(2)
	_button(0, JOY_BUTTON_A, true)
	await _wait_physics(4)
	var waving: Array[String] = [_body_animation(guests[0]), _body_animation(guests[1])]
	await _let_go()
	await get_tree().create_timer(0.8).timeout
	var after := _body_animation(guests[1])
	_close(park)
	if waving[1] != "wave_down":
		return "controller 1's action button should make its guest wave, it plays %s" % waving[1]
	if waving[0] != "idle_down":
		return "controller 1's action button made the keyboard's guest play %s" % waving[0]
	if after != "idle_down":
		return "the wave should end after a moment, the guest still plays %s" % after
	return ""


# A stick pushed further and further sends event after event: one press.
func test_s08_a_held_stick_presses_once() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [0])
	var input := guests[0].get_node("PlayerInput")
	await _wait_physics(2)
	var presses := 0
	for value: float in [-0.5, -0.7, -0.9, -1.0, -1.0]:
		_stick(0, JOY_AXIS_LEFT_X, value)
		await get_tree().physics_frame
		if input.call(&"is_action_just_pressed", &"move_left"):
			presses += 1
	await _let_go()
	_close(park)
	return "" if presses == 1 else "a stick held left should press move_left once, not %d times" % presses


# Step 9: two players on one keyboard -----------------------------------------

const KEY_SET_B := 17
## Key set B's actions and their keys (physical key codes): the arrows,
## Right Ctrl and Backspace, and no controller.
const SET_B: Dictionary[StringName, Key] = {
	&"b_move_left": KEY_LEFT,
	&"b_move_right": KEY_RIGHT,
	&"b_move_up": KEY_UP,
	&"b_move_down": KEY_DOWN,
	&"b_action": KEY_CTRL,
	&"b_pause": KEY_BACKSPACE,
}
const SET_A_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down",
		&"action", &"pause"]


func test_s09_key_set_b_actions() -> Variant:
	for action in SET_B:
		if not InputMap.has_action(action):
			return "there is no %s action in the Input Map" % action
		var events := InputMap.action_get_events(action)
		if events.size() != 1 or events[0] is not InputEventKey:
			return "%s should have one key and no controller input, it has %d inputs" % [action, events.size()]
		var key := events[0] as InputEventKey
		if key.physical_keycode != SET_B[action]:
			return "%s's key is %s, expected %s (use Physical Keycode)" % [action,
					OS.get_keycode_string(key.physical_keycode), OS.get_keycode_string(SET_B[action])]
		var side := KEY_LOCATION_RIGHT if action == &"b_action" else KEY_LOCATION_UNSPECIFIED
		if key.location != side:
			return "%s's Physical Location should be %s" % [action, "Right" if side == KEY_LOCATION_RIGHT else "Unspecified"]
	return ""


func test_s09_no_key_in_both_sets() -> Variant:
	for action in SET_A_ACTIONS:
		for event in InputMap.action_get_events(action):
			if event is InputEventKey and (event as InputEventKey).physical_keycode in SET_B.values():
				return "%s's key %s is key set B's too" % [action,
						OS.get_keycode_string((event as InputEventKey).physical_keycode)]
	return ""


# Both sets are in Options > Controls, set B after set A, and set B takes
# keys only.
func test_s09_set_b_in_controls() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var listed: Array = (settings.get(&"REMAPPABLE") as Dictionary).keys()
	var wanted: Array = SET_A_ACTIONS + SET_B.keys()
	if listed.slice(0, wanted.size()) != wanted:
		return "Settings.REMAPPABLE should list set A's six actions, then set B's: %s" % [listed]
	if settings.call(&"uses_pad", &"b_action") or not settings.call(&"uses_pad", &"action"):
		return "Settings.uses_pad() should be false for b_action and true for action"
	var options := (load("res://shell/options.tscn") as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	var controls := options.get_node("Controls")
	var cells: Dictionary = controls.get(&"_cells")
	(cells[&"b_action"][1] as Button).pressed.emit()
	var waiting: Variant = controls.get(&"_waiting")
	var status := (options.get_node("Controls/Panel/Scroll/Menu/Status") as Label).text
	options.free()
	if waiting != null or not status.contains("keys only"):
		return "Action (B)'s controller button should say it takes keys only, not wait for a button"
	return ""


# Set A's keys and set B's clash in Options > Controls, side by side: Right
# Ctrl is set B's, Left Ctrl is free.
func test_s09_clash_across_the_sets() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var up := InputEventKey.new()
	up.physical_keycode = KEY_UP
	var right_ctrl := InputEventKey.new()
	right_ctrl.physical_keycode = KEY_CTRL
	right_ctrl.location = KEY_LOCATION_RIGHT
	var left_ctrl := right_ctrl.duplicate() as InputEventKey
	left_ctrl.location = KEY_LOCATION_LEFT
	var found: Array = [settings.call(&"action_using", up, &"move_left"),
			settings.call(&"action_using", right_ctrl, &"action"),
			settings.call(&"action_using", left_ctrl, &"action")]
	if found != [&"b_move_up", &"b_action", &""]:
		return "Up should clash with b_move_up, Right Ctrl with b_action, and Left Ctrl with nothing: %s" % [found]
	return ""


# A key's side survives a save and a load of the options.
func test_s09_settings_keep_a_keys_side() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var left_ctrl := InputEventKey.new()
	left_ctrl.physical_keycode = KEY_CTRL
	left_ctrl.location = KEY_LOCATION_LEFT
	settings.call(&"rebind", &"action", left_ctrl)
	settings.call(&"save_settings")
	settings.call(&"reset_bindings")
	settings.call(&"load_settings")
	var sides: Array[int] = []
	for action: StringName in [&"action", &"b_action"]:
		sides.append((InputMap.action_get_events(action).filter(func(e: InputEvent) -> bool:
				return e is InputEventKey)[0] as InputEventKey).location)
	settings.call(&"reset_bindings")
	if sides != [KEY_LOCATION_LEFT, KEY_LOCATION_RIGHT]:
		return "after a save and a load, action should be Left Ctrl and b_action Right Ctrl: sides %s" % [sides]
	return ""


func test_s09_key_labels_name_the_side() -> Variant:
	var key := InputEventKey.new()
	key.keycode = KEY_CTRL
	key.location = KEY_LOCATION_RIGHT
	var label: String = get_tree().root.get_node("Prompts").call(&"key_label", key)
	return "" if label == "Right Ctrl" else "Right Ctrl's label is '%s'" % label


# Until step 10, when the park makes a guest for each seat instead.
func test_s09_s09_park_has_a_key_set_b_guest() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate()
	var third := park.get_node_or_null("Guests/Guest3")
	var err := ""
	if third == null or third.get(&"device") != KEY_SET_B:
		err = "the park's Guests should hold Guest3, on Key Set B (17)"
	park.free()
	return err


func test_s09_pause_menu_takes_b_pause() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate()
	var pause_actions: Variant = park.get_node("PauseMenu").get(&"pause_actions")
	park.free()
	if pause_actions is not Array or not (pause_actions as Array).has(&"b_pause"):
		return "the park's PauseMenu should list b_pause in its Pause Actions"
	return ""


func test_s09_each_key_set_moves_its_own_guest() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, KEY_SET_B])
	await _wait_physics(2)
	var at: Array[Vector2] = [guests[0].position, guests[1].position]
	_key(KEY_LEFT, true)
	await _wait_physics(12)
	var by_b: Array[float] = [guests[0].position.distance_to(at[0]), at[1].x - guests[1].position.x]
	await _let_go()
	at = [guests[0].position, guests[1].position]
	_key(KEY_W, true)
	await _wait_physics(12)
	var by_a: Array[float] = [at[0].y - guests[0].position.y, guests[1].position.distance_to(at[1])]
	await _let_go()
	_close(park)
	if by_b[1] < 5.0 or by_b[0] > 0.01:
		return "Left should walk only set B's guest: set B moved %.1f px, set A %.2f px" % [by_b[1], by_b[0]]
	if by_a[0] < 5.0 or by_a[1] > 0.01:
		return "W should walk only set A's guest: set A moved %.1f px, set B %.2f px" % [by_a[0], by_a[1]]
	return ""


func test_s09_s14_right_ctrl_waves_set_b() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, KEY_SET_B])
	await _wait_physics(2)
	_key(KEY_CTRL, true, KEY_LOCATION_LEFT)
	await _wait_physics(4)
	var by_left: Array[String] = [_body_animation(guests[0]), _body_animation(guests[1])]
	await _let_go()
	_key(KEY_CTRL, true, KEY_LOCATION_RIGHT)
	await _wait_physics(4)
	var by_right: Array[String] = [_body_animation(guests[0]), _body_animation(guests[1])]
	await _let_go()
	_close(park)
	if by_left != ["idle_down", "idle_down"]:
		return "Left Ctrl should wave nobody, the guests play %s" % [by_left]
	if by_right != ["idle_down", "wave_down"]:
		return "Right Ctrl should wave set B's guest only, the guests play %s" % [by_right]
	return ""


func test_s09_backspace_pauses() -> Variant:
	var park := await _open_park()
	_key(KEY_BACKSPACE, true)
	await _wait_physics(2)
	var paused := get_tree().paused and (park.get_node("PauseMenu") as CanvasLayer).visible
	await _let_go()
	_key(KEY_BACKSPACE, true)
	await get_tree().process_frame
	await get_tree().process_frame
	var resumed := not get_tree().paused
	await _let_go()
	get_tree().paused = false
	_close(park)
	if not paused:
		return "Backspace, set B's pause, should open the pause menu"
	if not resumed:
		return "Backspace again should close it"
	return ""


# Step 10: the join screen ----------------------------------------------------

const JOIN_SCENE := "res://scenes/join.tscn"
const TITLE_SCENE := "res://shell/title.tscn"
## An open seat's device, and a CPU guest's: no device at all.
const NOBODY := -2


func test_s10_title_opens_the_join_screen() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != JOIN_SCENE:
		return "Title's Game Scene should be %s, not %s" % [JOIN_SCENE, game_scene]
	return ""


# Party's own rules, whatever screen asks: one seat per device, four seats.
func test_s10_party_seats_each_device_once() -> Variant:
	var party := _party()
	var got: Array = []
	for device in [KEYBOARD, KEYBOARD, KEY_SET_B, 0, 1, 2]:
		got.append(party.call(&"join", device))
	party.call(&"leave", 1)
	got.append(party.call(&"join", 2))
	got.append(party.call(&"host"))
	if got != [0, -1, 1, 2, 3, -1, 1, 0]:
		return "joins should give seat 0, -1 for the same device again, seats 1 to 3, -1 when full, then the freed seat 1, host 0: got %s" % [got]
	return ""


func test_s10_join_takes_the_first_open_seat() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(1, JOY_BUTTON_A)
	await _tap_key(KEY_CTRL, KEY_LOCATION_RIGHT)
	var devices := _devices()
	var cards := _card_lines(join, "Who")
	_close(join)
	if devices != [KEYBOARD, 1, KEY_SET_B, NOBODY]:
		return "F, controller 2's A and Right Ctrl should take seats 1, 2 and 3: the seats hold %s" % [devices]
	if cards != ["Key Set A", "Pad 2", "Key Set B", "CPU"]:
		return "the cards' Who should read Key Set A, Pad 2, Key Set B and CPU, not %s" % [cards]
	return ""


# Step 11 takes the Role line away: the icon says it.
func test_s10_s10_cards_name_the_role() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(1, JOY_BUTTON_A)
	var roles := _card_lines(join, "Role")
	_close(join)
	if roles != ["Host", "Joined", "Open", "Open"]:
		return "the cards' Role should read Host, Joined, Open and Open, not %s" % [roles]
	return ""


func test_s10_a_seated_device_cannot_join_twice() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(2, JOY_BUTTON_A)
	await _tap_button(2, JOY_BUTTON_A)
	var devices := _devices()
	var still := is_instance_valid(join) and get_tree().current_scene == join
	_close(join)
	if devices != [KEYBOARD, 2, NOBODY, NOBODY]:
		return "controller 3's A twice should take one seat only: the seats hold %s" % [devices]
	if not still:
		return "a press from a device that isn't the host's should not start the party"
	return ""


func test_s10_leaving_frees_the_seat() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(0, JOY_BUTTON_A)
	await _tap_button(3, JOY_BUTTON_A)
	await _tap_button(0, JOY_BUTTON_START)
	var after_leave := _devices()
	await _tap_key(KEY_CTRL, KEY_LOCATION_RIGHT)
	var after_join := _devices()
	await _tap_key(KEY_ESCAPE)
	var host: Variant = _party().call(&"host")
	var still := is_instance_valid(join) and get_tree().current_scene == join
	_close(join)
	if after_leave != [KEYBOARD, NOBODY, 3, NOBODY]:
		return "controller 1's Start should leave seat 2: the seats hold %s" % [after_leave]
	if after_join != [KEYBOARD, KEY_SET_B, 3, NOBODY]:
		return "Right Ctrl should then take seat 2, the first open one: the seats hold %s" % [after_join]
	if host != 1 or not still:
		return "when the host leaves, the next seat a person holds hosts (seat 2, not %s), and the screen stays" % [host]
	return ""


func test_s10_pause_with_nobody_seated_goes_back() -> Variant:
	var join := await _open_join()
	await _tap_button(0, JOY_BUTTON_START)
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	# The change of scene freed the join screen.
	if is_instance_valid(join):
		_close(join)
	if opened != TITLE_SCENE:
		return "Pause with nobody seated should open the title, not %s" % opened
	return ""


func test_s10_host_starts_with_cpus_in_open_seats() -> Variant:
	var join := await _open_join()
	var start := join.get_node("Layout/Top/Start") as Button
	var off_alone := start.disabled
	await _tap_key(KEY_F)
	await _tap_button(2, JOY_BUTTON_A)
	var on_seated := not start.disabled
	await _host_starts()
	await _wait_physics(2)
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	var party := _party()
	var cpus: Array[bool] = []
	for n in 4:
		cpus.append(party.call(&"is_cpu", n))
	var party_seed: Variant = party.call(&"party_seed")
	var guest_devices: Array = []
	if current != null and current.has_node("Guests"):
		for guest in current.get_node("Guests").get_children():
			guest_devices.append(guest.get(&"device"))
	_close(current)
	# The change of scene freed the join screen.
	if is_instance_valid(join):
		_close(join)
	if not off_alone or not on_seated:
		return "the mouse's Start should be off with nobody seated and on once a person is"
	if opened != PARK_SCENE:
		return "the host's Action should open the park, not %s" % opened
	if cpus != [false, false, true, true] or party_seed == 0:
		return "CPUs should play the open seats (%s) and the party get a seed (%s)" % [cpus, party_seed]
	if guest_devices != [KEYBOARD, 2, NOBODY, NOBODY]:
		return "the park's guests should play on %s, not %s" % [[KEYBOARD, 2, NOBODY, NOBODY], guest_devices]
	return ""


# Step 34 stands each seat's guest on its board space, and the Spots go.
func test_s10_s33_park_makes_a_guest_per_seat() -> Variant:
	var party := _party()
	party.call(&"join", 0)
	party.call(&"join", KEY_SET_B)
	var park := await _open_park()
	var guests := park.get_node("Guests").get_children()
	var spots := park.get_node_or_null("Spots")
	var err := ""
	if spots == null or spots.get_child_count() != 4 or guests.size() != 4:
		err = "the park needs Spots with four Marker2Ds, and a guest for each seat (%d)" % guests.size()
	else:
		for n in 4:
			var want: int = [0, KEY_SET_B, NOBODY, NOBODY][n]
			var guest := guests[n] as Node2D
			if guest.name != "Guest%d" % (n + 1) or guest.get(&"device") != want \
					or guest.position.distance_to((spots.get_child(n) as Node2D).position) > 2.0:
				err = "seat %d's guest should be Guest%d, on device %d, at Spots/%s" % [
						n + 1, n + 1, want, spots.get_child(n).name]
	_close(park)
	return err


func test_s10_a_cpu_guest_takes_no_input() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [NOBODY])
	await _wait_physics(2)
	var at := guests[0].position
	_key(KEY_S, true)
	_key(KEY_DOWN, true)
	_stick(0, JOY_AXIS_LEFT_Y, 1.0)
	_button(0, JOY_BUTTON_A, true)
	await _wait_physics(12)
	var moved := guests[0].position.distance_to(at)
	var playing := _body_animation(guests[0])
	await _let_go()
	_close(park)
	if moved > 0.01 or playing != "idle_down":
		return "a CPU's guest (device -2) should take no keys or buttons: it moved %.1f px, playing %s" % [moved, playing]
	return ""


# Step 11: choosing a character --------------------------------------------------

const CAST_SCRIPT := "res://scripts/cast.gd"
const DOLL_SCENE := "res://scenes/doll.tscn"
const CAST_IDS: Array[String] = ["pip", "wren", "tam", "juno", "fox", "bear", "rabbit", "cat"]
const ANIMALS: Array[String] = ["fox", "bear", "rabbit", "cat"]
const DOLL_LAYERS: Array[String] = ["Body", "Outfit", "Tail", "Hair", "Hat"]


func test_s11_eight_characters() -> Variant:
	var cast := _cast()
	var ids: Array[String] = []
	var names: Array[String] = []
	for character: Resource in cast:
		ids.append(str(character.get(&"id")))
		names.append(str(character.get(&"display_name")))
	if ids != CAST_IDS:
		return "Cast.ALL should hold %s in that order, not %s" % [CAST_IDS, ids]
	var outfit := load("res://assets/art/char_guest_1out_party_v01.tres") as SpriteFrames
	var animations := Array(outfit.get_animation_names())
	for character: Resource in cast:
		var id := str(character.get(&"id"))
		var animal := ANIMALS.has(id)
		var tail := character.get(&"tail") as SpriteFrames
		var hair := character.get(&"hair") as SpriteFrames
		if character.get(&"body") == null or character.get(&"hat") == null:
			return "%s needs a body and a hat" % id
		if animal != (tail != null) or animal == (hair != null):
			return "%s: an animal has a tail and no hair, a person hair and no tail" % id
		if names.count(str(character.get(&"display_name"))) != 1 or str(character.get(&"display_name")) == "":
			return "every character needs a name of its own: %s" % [names]
		for sheet: SpriteFrames in [character.get(&"body"), tail, hair, character.get(&"hat")]:
			if sheet != null and Array(sheet.get_animation_names()) != animations:
				return "%s's sheet %s has other animations than the outfit's" % [id, sheet.resource_path]
	return ""


# From step 29 the doll has a sixth layer, Tool: test_s29_the_doll_has_a_tool_layer.
func test_s11_s28_doll_scene() -> Variant:
	var doll := (load(DOLL_SCENE) as PackedScene).instantiate()
	var script := doll.get_script() as Script
	var names: Array[String] = []
	var offsets_right := true
	var unsheeted: Array[String] = []
	for layer in doll.get_children():
		names.append(String(layer.name))
		offsets_right = offsets_right and layer is AnimatedSprite2D and (layer as AnimatedSprite2D).offset == Vector2(0, -11)
		if layer is AnimatedSprite2D and (layer as AnimatedSprite2D).sprite_frames == null:
			unsheeted.append(String(layer.name))
	doll.free()
	var guest := (load(GUEST_SCENE) as PackedScene).instantiate()
	var in_guest := guest.get_node("Doll").scene_file_path
	guest.free()
	if script == null or script.resource_path != "res://scripts/doll.gd":
		return "%s's root needs res://scripts/doll.gd" % DOLL_SCENE
	if names != DOLL_LAYERS or not offsets_right:
		return "the doll's layers should be AnimatedSprite2Ds %s, bottom to top, each with Offset (0, -11), not %s" % [DOLL_LAYERS, names]
	if not unsheeted.is_empty():
		return "every layer needs Sprite Frames, or the editor warns: give %s a sheet and turn Visible off if it hides" % [unsheeted]
	if in_guest != DOLL_SCENE:
		return "the guest's Doll should be an instance of %s" % DOLL_SCENE
	return ""


func test_s11_doll_wears_a_character() -> Variant:
	var doll := (load(DOLL_SCENE) as PackedScene).instantiate()
	add_child(doll)
	var fox: Resource = _cast()[CAST_IDS.find("fox")]
	doll.set(&"character", fox)
	doll.call(&"play", &"walk_down")
	await get_tree().process_frame
	var as_fox := [doll.get_node("Body").get(&"sprite_frames") == fox.get(&"body"),
			doll.get_node("Tail").visible, doll.get_node("Hair").visible,
			str(doll.get_node("Tail").get(&"animation")), str(doll.get_node("Hat").get(&"animation"))]
	doll.set(&"character", _cast()[0])
	var as_pip := [doll.get_node("Tail").visible, doll.get_node("Hair").visible]
	doll.free()
	if as_fox != [true, true, false, "walk_down", "walk_down"]:
		return "as the fox, the doll should wear its body and tail, hide the hair, and play walk_down on each layer: %s" % [as_fox]
	if as_pip != [false, true]:
		return "as Pip, the doll should hide the tail and show the hair: %s" % [as_pip]
	return ""


func test_s11_join_offers_a_free_character() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(0, JOY_BUTTON_A)
	var characters := _characters()
	var names := _card_lines(join, "Name")
	_close(join)
	if characters != ["pip", "wren", "", ""]:
		return "the first two to join should get pip and wren, the open seats none: %s" % [characters]
	if names.slice(0, 2) != ["Pip", "Wren"]:
		return "the cards should name Pip and Wren, not %s" % [names]
	return ""


func test_s11_up_and_down_skip_taken_characters() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(0, JOY_BUTTON_A)
	await _tap_key(KEY_S)
	var after_down := _characters()
	await _tap_key(KEY_W)
	var after_up := _characters()
	await _tap_key(KEY_W)
	var round_the_top := _characters()
	_stick(0, JOY_AXIS_LEFT_Y, 0.6)
	await _wait_frames(2)
	_stick(0, JOY_AXIS_LEFT_Y, 1.0)
	await _wait_frames(2)
	await _let_go()
	await _wait_frames(2)
	var by_stick := _characters()
	var names := _card_lines(join, "Name")
	_close(join)
	if after_down[0] != "tam" or after_up[0] != "pip":
		return "S should move seat 1 from pip past wren (seat 2's) to tam, and W back to pip: %s, %s" % [after_down[0], after_up[0]]
	if round_the_top[0] != "cat":
		return "W from the first character should go round to the last, cat, not %s" % round_the_top[0]
	if by_stick[1] != "tam" or names.slice(0, 2) != ["Cat", "Tam"]:
		return "one push of controller 1's stick should move seat 2 one down, to tam (%s), and the cards say Cat and Tam (%s)" % [by_stick[1], names]
	return ""


func test_s11_leaving_frees_the_character() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(0, JOY_BUTTON_A)
	await _tap_key(KEY_S)
	await _tap_button(0, JOY_BUTTON_START)
	var after_leave := _characters()
	await _tap_key(KEY_CTRL, KEY_LOCATION_RIGHT)
	var after_join := _characters()
	_close(join)
	if after_leave != ["tam", "", "", ""]:
		return "leaving should free seat 2's character: %s" % [after_leave]
	if after_join != ["tam", "pip", "", ""]:
		return "set B joining should get pip, the first free character: %s" % [after_join]
	return ""


func test_s11_cpus_get_the_rest() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_key(KEY_S)
	await _host_starts()
	await _wait_physics(2)
	var current := get_tree().current_scene
	var characters := _characters()
	var worn: Array[String] = []
	if current != null and current.has_node("Guests"):
		for guest in current.get_node("Guests").get_children():
			var character: Variant = guest.get_node("Doll").get(&"character")
			worn.append(str((character as Resource).get(&"id")) if character != null else "")
	_close(current)
	if is_instance_valid(join):
		_close(join)
	if characters != ["wren", "pip", "tam", "juno"]:
		return "the CPUs should get the first characters nobody has: %s" % [characters]
	if worn != characters:
		return "the park's guests should wear their seats' characters: %s" % [worn]
	return ""


# After a party, Return to Title leaves its devices in their seats, and a new
# game's seats have no character yet. The join screen opens every seat
# before any card shows one: a card shown first would look up the old
# device's character, find none and stop with a script error, which the
# runner fails.
func test_s11_a_new_game_after_a_party() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"join", 0)
	_party().call(&"start")
	get_tree().root.get_node("Saves").set(&"state", {})
	var join := await _open_join()
	var devices := _devices()
	var characters := _characters()
	_close(join)
	if devices != [NOBODY, NOBODY, NOBODY, NOBODY]:
		return "the join screen should open every seat: %s" % [devices]
	if characters != ["", "", "", ""]:
		return "a new game's seats should have no character yet: %s" % [characters]
	return ""


# Step 12: player colours -----------------------------------------------------

const COLOURS_SCRIPT := "res://scripts/seat_colours.gd"
const SWAP_SHADER := "res://shaders/swap.gdshader"
const COLOUR_NAMES: Array[String] = ["Red", "Blue", "Green", "Gold", "Purple", "Teal"]
# The key ramp the art draws a seat's colour in: red-1 to red-5.
const KEY_RAMP: Array[Color] = [Color("f27e73"), Color("cc5151"), Color("a6353e"), Color("801e37"), Color("590e2e")]
const COLOURED_LAYERS: Array[String] = ["Outfit", "Hat"]


func test_s12_six_colours_one_material_each() -> Variant:
	var map := (load(COLOURS_SCRIPT) as GDScript).get_script_constant_map()
	var names: Array = map.get("NAMES", [])
	var ramps: Array = map.get("RAMPS", [])
	if names != COLOUR_NAMES:
		return "SeatColours.NAMES should be %s, not %s" % [COLOUR_NAMES, names]
	if ramps.size() != 6:
		return "SeatColours.RAMPS should hold six ramps, not %d" % ramps.size()
	var seen: Array[Color] = []
	for ramp: Array in ramps:
		if ramp.size() != 5:
			return "each ramp should hold five colours, lightest first: %s" % [ramp]
		for colour: Color in ramp:
			if seen.has(colour):
				return "colour %s is in two ramps: two seats would look alike" % colour.to_html(false)
			seen.append(colour)
	if ramps[0] != KEY_RAMP:
		return "Red, colour 0, should be the key ramp itself, so red art stays red"
	var first: Variant = _colour_material(2)
	var again: Variant = _colour_material(2)
	if not first is ShaderMaterial or (first as ShaderMaterial).shader != load(SWAP_SHADER):
		return "SeatColours.material(2) should be a ShaderMaterial with %s" % SWAP_SHADER
	if first != again:
		return "every guest in one colour should share that colour's material"
	if (first as ShaderMaterial).get_shader_parameter(&"ramp") != PackedColorArray(ramps[2]):
		return "the Green material's ramp should be Green's five colours"
	return ""


func test_s12_doll_wears_a_colour() -> Variant:
	var doll := (load(DOLL_SCENE) as PackedScene).instantiate() as Node2D
	add_child(doll)
	var at_first := doll.material
	doll.set(&"colour", 4)
	var purple := doll.material
	var uses_parent: Array[String] = []
	for layer: CanvasItem in doll.get_children():
		if layer.use_parent_material:
			uses_parent.append(String(layer.name))
	doll.free()
	if at_first != _colour_material(0):
		return "a doll should start in colour 0's material, Red"
	if purple != _colour_material(4):
		return "a doll set to colour 4 should wear Purple's material"
	if uses_parent != COLOURED_LAYERS:
		return "only %s are drawn in the key ramp, so only they should Use Parent Material, not %s" % [COLOURED_LAYERS, uses_parent]
	return ""


func test_s12_left_and_right_skip_taken_colours() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	var at_join := _colours()
	await _tap_key(KEY_D)
	var past_the_cpus := _colours()
	await _tap_key(KEY_D)
	await _tap_key(KEY_D)
	var round_the_end := _colours()
	await _tap_key(KEY_A)
	await _tap_button(0, JOY_BUTTON_A)
	await _tap_button(0, JOY_BUTTON_DPAD_LEFT)
	var pad_left := _colours()
	var names := _card_lines(join, "Colour/ColourName")
	var card_materials: Array = []
	var arrows: Array[bool] = []
	for n in 4:
		var card := join.get_node("Layout/Seats/Seat%d" % (n + 1)) as CanvasItem
		card_materials.append(card.material == _colour_material(pad_left[n]))
		arrows.append((card.get_node("Lines/Colour/Left") as CanvasItem).visible)
	_close(join)
	if at_join[0] != 0:
		return "seat 1 should join in its own colour, Red: %s" % [at_join]
	if past_the_cpus[0] != 4:
		return "D should move seat 1 past Blue, Green and Gold, which the CPU seats wear, to Purple: %s" % [past_the_cpus]
	if round_the_end[0] != 0:
		return "D twice more should go to Teal, then round to Red: %s" % [round_the_end]
	if pad_left != [5, 0, 2, 3]:
		return "A should go back round to Teal, and controller 1's D-pad left take seat 2 from Blue to Red, now free: %s" % [pad_left]
	if names != ["Teal", "Red", "Green", "Gold"]:
		return "the cards should name each seat's colour, open seats too: %s" % [names]
	if card_materials != [true, true, true, true]:
		return "each card should wear its seat's colour's material, for its header: %s" % [card_materials]
	if arrows != [true, true, false, false]:
		return "only a person's card should show the left and right arrows: %s" % [arrows]
	return ""


func test_s12_park_guests_wear_their_colours() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_key(KEY_D)
	await _host_starts()
	await _wait_physics(2)
	var current := get_tree().current_scene
	var colours := _colours()
	var worn: Array[bool] = []
	if current != null and current.has_node("Guests"):
		for guest in current.get_node("Guests").get_children():
			worn.append((guest.get_node("Doll") as CanvasItem).material == _colour_material(colours[worn.size()]))
	_close(current)
	if is_instance_valid(join):
		_close(join)
	if colours != [4, 1, 2, 3]:
		return "seat 1 should play in Purple and the CPUs keep their own colours: %s" % [colours]
	if worn != [true, true, true, true]:
		return "each guest's doll should wear its seat's colour: %s" % [worn]
	return ""


# Step 13: controllers that come and go ----------------------------------------

const MISSING_PANEL := "res://scenes/missing_controller.tscn"


func test_s13_join_screen_frees_an_unplugged_seat() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(0, JOY_BUTTON_A)
	var before := _devices()
	Input.joy_connection_changed.emit(0, false)
	await _wait_frames(1)
	var after := _devices()
	var who := _card_lines(join, "Who")
	_close(join)
	if before != [16, 0, -2, -2]:
		return "set A and controller 1 should hold seats 1 and 2: %s" % [before]
	if after != [16, -2, -2, -2] or who[1] != "CPU":
		return "unplugging controller 1 on the join screen should free its seat: %s, %s" % [after, who]
	return ""


func test_s13_unplugging_pauses_and_names_the_seat() -> Variant:
	var park := await _park_with_pads()
	var panel := park.get_node_or_null("MissingController") as CanvasLayer
	if panel == null or panel.scene_file_path != MISSING_PANEL:
		_close(park)
		return "the park needs an instance of %s named MissingController" % MISSING_PANEL
	Input.joy_connection_changed.emit(3, false)
	await _wait_frames(1)
	var ignored := not get_tree().paused and not panel.visible
	Input.joy_connection_changed.emit(0, false)
	await _wait_frames(1)
	var paused := get_tree().paused
	var shown := panel.visible
	var message := (panel.get_node("Dim/Panel/Lines/Message") as Label).text
	Input.joy_connection_changed.emit(0, true)
	await _wait_frames(1)
	var carried_on := not get_tree().paused and not panel.visible
	var devices := _devices()
	_close(park)
	get_tree().paused = false
	if not ignored:
		return "a controller that holds no seat should change nothing when unplugged"
	if not paused or not shown:
		return "unplugging a seated controller should pause the game and show the panel"
	if message != "Player 2: Pad 1":
		return "the panel should name the seat and its controller, not %s" % message
	if not carried_on or devices != [16, 0, 1, -2]:
		return "plugging it back in should carry on with the seat as it was: %s" % [devices]
	return ""


func test_s13_a_free_device_takes_the_seat() -> Variant:
	var park := await _park_with_pads()
	Input.joy_connection_changed.emit(0, false)
	await _wait_frames(1)
	await _tap_key(KEY_F)
	var seated_ignored: bool = get_tree().paused and _devices()[1] == 0
	await _tap_key(KEY_CTRL, KEY_LOCATION_RIGHT)
	var running := not get_tree().paused
	var devices := _devices()
	var guest_device: Variant = park.get_node("Guests/Guest2").get(&"device")
	var cpu: Variant = _party().call(&"is_cpu", 1)
	_close(park)
	get_tree().paused = false
	if not seated_ignored:
		return "set A's Action should not take the seat: set A holds a seat already"
	if not running or devices != [16, 17, 1, -2]:
		return "set B's Action, from no seat, should take seat 2 and carry on: %s" % [devices]
	if guest_device != 17 or cpu != false:
		return "seat 2's guest should play on set B now, a person's: device %s, cpu %s" % [guest_device, cpu]
	return ""


func test_s13_a_cpu_takes_the_seat() -> Variant:
	var park := await _park_with_pads()
	Input.joy_connection_changed.emit(0, false)
	Input.joy_connection_changed.emit(1, false)
	await _wait_frames(1)
	var panel := park.get_node("MissingController")
	var message := panel.get_node("Dim/Panel/Lines/Message") as Label
	var first := message.text
	(panel.get_node("Dim/Panel/Lines/Cpu") as Button).pressed.emit()
	await _wait_frames(1)
	var second := message.text
	var still_paused := get_tree().paused
	Input.joy_connection_changed.emit(1, true)
	await _wait_frames(1)
	var running := not get_tree().paused
	var devices := _devices()
	var cpu: Variant = _party().call(&"is_cpu", 1)
	var guest_device: Variant = park.get_node("Guests/Guest2").get(&"device")
	_close(park)
	get_tree().paused = false
	if first != "Player 2: Pad 1" or second != "Player 3: Pad 2" or not still_paused:
		return "two controllers gone should be dealt with in turn, seat 2 first: %s, then %s" % [first, second]
	if not running or devices != [16, -2, 1, -2]:
		return "Let a CPU Play should give seat 2 to a CPU, and controller 2 back carry on: %s" % [devices]
	if cpu != true or guest_device != -2:
		return "seat 2 should be a CPU's now, and its guest take no input: cpu %s, device %s" % [cpu, guest_device]
	return ""


func test_s13_the_pause_menu_stays_paused() -> Variant:
	var park := await _park_with_pads()
	await _tap_key(KEY_ESCAPE)
	var menu := park.get_node("PauseMenu") as CanvasLayer
	var menu_open := menu.visible
	Input.joy_connection_changed.emit(0, false)
	await _wait_frames(1)
	await _tap_key(KEY_ESCAPE)
	var kept := menu.visible and get_tree().paused
	Input.joy_connection_changed.emit(0, true)
	await _wait_frames(1)
	var after := menu.visible and get_tree().paused
	_close(park)
	get_tree().paused = false
	if not menu_open:
		return "Escape should open the pause menu"
	if not kept:
		return "while a seat waits, Escape should neither close the pause menu nor set the game running"
	if not after:
		return "with the controller back, the pause menu should still be open, and the game paused"
	return ""


# Step 14: prompts for each seat ----------------------------------------------

const PROMPT_SCENE := "res://shell/prompt_hint.tscn"
const UI_KIT := "res://assets/ui/ui_kit.tres"


func test_s14_a_prompt_for_each_device() -> Variant:
	var hint := (load(PROMPT_SCENE) as PackedScene).instantiate() as Control
	hint.set(&"action", &"action")
	add_child(hint)
	var shown: Array = []
	for device: int in [KEYBOARD, KEY_SET_B, 0]:
		hint.set(&"device", device)
		shown.append([(hint.get_node("Key/KeyName") as Label).text, (hint.get_node("Key") as Control).visible,
				(hint.get_node("Glyph") as Control).visible])
	hint.free()
	if shown[0] != ["F", true, false]:
		return "the keyboard's prompt should show set A's F key: %s" % [shown[0]]
	if shown[1] != ["Right Ctrl", true, false]:
		return "key set B's prompt should show its own key, Right Ctrl: %s" % [shown[1]]
	if shown[2][1] != false or shown[2][2] != true:
		return "a controller's prompt should show its button's glyph: %s" % [shown[2]]
	return ""


# From step 34 only the seat whose go it is has a prompt, to roll.
func test_s14_s33_a_prompt_beside_each_person() -> Variant:
	var park := await _park_with_pads()
	var shown := _seat_prompts(park)
	# A CanvasLayer passes no theme down: each prompt needs the menu theme,
	# or it draws in Godot's own font.
	var course_font := (load(UI_KIT) as Theme).default_font
	var fonts: Array[bool] = []
	for n in 4:
		var text := park.get_node("SeatPrompts/Prompt%d/Text" % (n + 1)) as Label
		fonts.append(text.get_theme_font(&"font") == course_font)
	_close(park)
	if shown != [[16, true], [0, true], [1, true], [NOBODY, false]]:
		return "each person's guest should have a prompt on their own device, a CPU's none: %s" % [shown]
	if fonts != [true, true, true, true]:
		return "every prompt should use the course font, from the menu theme: %s" % [fonts]
	return ""


# From step 34 only the seat whose go it is has a prompt, to roll.
func test_s14_s33_key_set_b_in_the_park() -> Variant:
	await _open_join()
	await _tap_key(KEY_F)
	await _tap_key(KEY_CTRL, KEY_LOCATION_RIGHT)
	await _tap_key(KEY_F)
	await _wait_physics(2)
	var park := get_tree().current_scene
	var shown := _seat_prompts(park)
	var key := (park.get_node("SeatPrompts/Prompt2/Key/KeyName") as Label).text
	_close(park)
	if shown != [[16, true], [KEY_SET_B, true], [NOBODY, false], [NOBODY, false]]:
		return "set A's and set B's guests should each have a prompt: %s" % [shown]
	if key != "Right Ctrl":
		return "set B's prompt should show Right Ctrl, not %s" % key
	return ""


func test_s14_a_prompt_follows_its_guest() -> Variant:
	var park := await _park_with_pads()
	var guest := park.get_node("Guests/Guest1") as Node2D
	var prompt := park.get_node("SeatPrompts/Prompt1") as Control
	var first := prompt.position - guest.get_global_transform_with_canvas().origin
	# Far enough right that no other prompt is in the way.
	guest.position += Vector2(120, -20)
	await _wait_frames(2)
	var then := prompt.position - guest.get_global_transform_with_canvas().origin
	_close(park)
	# 5 px right of the feet at the park's 0.5 zoom, 10 px once step 16's
	# camera zooms in to fit the guests.
	if first.x <= 0.0 or first.x > 12.0 or first.y >= 0.0:
		return "the prompt should sit just right of its guest, above the feet: %s" % first
	if (then - first).length() > 1.0:
		return "the prompt should move with its guest: %s, then %s" % [first, then]
	return ""


# From step 34 one prompt shows at a time, so none need keep apart.
func test_s14_s33_prompts_keep_apart() -> Variant:
	var park := await _park_with_pads()
	# Three guests on one spot, on the grass left of the pond: their prompts
	# would cover each other.
	for n in 3:
		(park.get_node("Guests/Guest%d" % (n + 1)) as Node2D).position = Vector2(200, 200)
	await _wait_frames(2)
	var rects: Array[Rect2] = []
	for n in 3:
		rects.append((park.get_node("SeatPrompts/Prompt%d" % (n + 1)) as Control).get_rect())
	_close(park)
	for i in 3:
		for j in range(i + 1, 3):
			if rects[i].intersects(rects[j]):
				return "prompts %d and %d should keep apart: %s and %s" % [i + 1, j + 1, rects[i], rects[j]]
	return ""


# From step 34 only the seat whose go it is has a prompt, to roll.
func test_s14_s33_a_wave_fades_its_prompt() -> Variant:
	var park := await _park_with_pads()
	await _tap_key(KEY_F)
	var alpha := (park.get_node("SeatPrompts/Prompt1") as Control).modulate.a
	await _wait_fade()
	var shown := _seat_prompts(park)
	_close(park)
	if alpha <= 0.0 or alpha >= 1.0:
		return "just after the wave, Player 1's prompt should be fading: alpha %s" % alpha
	if shown != [[16, false], [0, true], [1, true], [NOBODY, false]]:
		return "Player 1's wave should hide only their own prompt: %s" % [shown]
	return ""


# From step 34 only the seat whose go it is has a prompt, to roll.
func test_s14_s33_a_new_device_shows_the_prompt_again() -> Variant:
	var park := await _park_with_pads()
	await _tap_button(0, JOY_BUTTON_A)
	await _wait_fade()
	var waved: Array = _seat_prompts(park)[1]
	Input.joy_connection_changed.emit(0, false)
	await _wait_frames(1)
	await _tap_key(KEY_CTRL, KEY_LOCATION_RIGHT)
	var taken: Array = _seat_prompts(park)[1]
	taken.append((park.get_node("SeatPrompts/Prompt2") as Control).modulate.a)
	Input.joy_connection_changed.emit(1, false)
	await _wait_frames(1)
	(park.get_node("MissingController/Dim/Panel/Lines/Cpu") as Button).pressed.emit()
	await _wait_frames(1)
	var cpu: Array = _seat_prompts(park)[2]
	_close(park)
	get_tree().paused = false
	if waved != [0, false]:
		return "Player 2's wave should hide their prompt: %s" % [waved]
	if taken != [KEY_SET_B, true, 1.0]:
		return "set B taking seat 2 should show its prompt again, on set B and not faded: %s" % [taken]
	if cpu != [NOBODY, false]:
		return "a CPU taking seat 3 should hide its prompt: %s" % [cpu]
	return ""


# Step 15: moving and shoving ------------------------------------------------

func test_s15_action_shoves_only_its_guest() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, 0, KEY_SET_B])
	await _wait_physics(2)
	var start := guests[1].position
	_button(0, JOY_BUTTON_A, true)
	await _wait_physics(4)
	var shoving: Array[String] = [_body_animation(guests[0]), _body_animation(guests[1]), _body_animation(guests[2])]
	await _let_go()
	_key(KEY_CTRL, true, KEY_LOCATION_RIGHT)
	await _wait_physics(4)
	var by_set_b := _body_animation(guests[2])
	await _let_go()
	await get_tree().create_timer(0.6).timeout
	var dashed := guests[1].position - start
	var after := _body_animation(guests[1])
	_close(park)
	if shoving != ["idle_down", "shove_down", "idle_down"]:
		return "controller 1's action button should make only its guest shove: %s" % [shoving]
	if by_set_b != "shove_down":
		return "Right Ctrl should make set B's guest shove, it plays %s" % by_set_b
	if dashed.y < 20.0 or dashed.y > 40.0 or absf(dashed.x) > 1.0:
		return "the shove should dash about 30 px the way the guest faces: %s" % dashed
	if after != "idle_down":
		return "the shove should end after a moment, the guest still plays %s" % after
	return ""


func test_s15_a_shove_knocks_back() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, NOBODY])
	# The CPU's guest just right of set A's, which faces it.
	guests[1].position = guests[0].position + Vector2(16, 0)
	guests[0].set(&"facing", "right")
	await _wait_physics(2)
	var start := guests[1].position
	_key(KEY_F, true)
	await _wait_physics(6)
	await _let_go()
	var hit := _body_animation(guests[1])
	# A guest's sounds are AudioStreamPlayers until step 41 makes them 2D:
	# get() reads either.
	var sounds: Array[bool] = [guests[0].get_node("ShoveSound").get(&"playing") == true,
			guests[1].get_node("HitSound").get(&"playing") == true]
	await get_tree().create_timer(0.5).timeout
	var pushed := guests[1].position - start
	var gap := guests[1].position.x - guests[0].position.x
	_close(park)
	if hit != "hit_left":
		return "the shoved guest should turn to the shove and stagger: it plays %s" % hit
	if sounds != [true, true]:
		return "the shove and the hit should each play their sound: %s" % [sounds]
	if pushed.x < 25.0 or absf(pushed.y) > 1.0:
		return "the shove should knock the CPU's guest about 38 px right: %s" % pushed
	if gap < 9.0:
		return "the shover should not pass through the other guest: %.1f px apart" % gap
	return ""


func test_s15_shoves_wait_their_turn() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD])
	await _wait_physics(2)
	await _tap_key(KEY_F)
	# The shove is over at 0.42 s; the next may start at 0.6 s.
	await get_tree().create_timer(0.42).timeout
	var first := guests[0].position.y
	await _tap_key(KEY_F)
	await get_tree().create_timer(0.4).timeout
	var too_soon := guests[0].position.y
	await _tap_key(KEY_F)
	await get_tree().create_timer(0.4).timeout
	var again := guests[0].position.y
	_close(park)
	if absf(too_soon - first) > 0.5:
		return "a shove before the cooldown is over should do nothing: it moved %.1f px" % (too_soon - first)
	if again - too_soon < 20.0:
		return "after the cooldown a shove should dash again: it moved %.1f px" % (again - too_soon)
	return ""


func test_s15_guests_bump_into_each_other() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, NOBODY])
	await _wait_physics(2)
	var other := guests[1].position
	_key(KEY_D, true)
	await get_tree().create_timer(0.8).timeout
	await _let_go()
	var gap := guests[1].position.x - guests[0].position.x
	var moved := guests[1].position - other
	_close(park)
	if gap < 9.0:
		return "a guest walking into another should stop against it: %.1f px apart" % gap
	# Each body keeps its safe margin, 0.08 px, clear of the other, so the
	# still one creeps about 2 px a second; a push would carry it 80.
	if moved.length() > 2.0:
		return "walking into a guest should not push it along: it moved %s" % moved
	return ""


# From step 34 the park's prompts read Roll.
func test_s15_s33_prompts_read_shove() -> Variant:
	var park := await _park_with_pads()
	var texts: Array[String] = []
	for n in 4:
		texts.append(str(park.get_node("SeatPrompts/Prompt%d" % (n + 1)).get(&"text")))
	_close(park)
	if texts != ["Shove", "Shove", "Shove", "Shove"]:
		return "the prompts should name the action's new use, Shove: %s" % [texts]
	return ""


# Step 16: one camera for everyone ------------------------------------------

const CAMERA_SCRIPT := "res://scripts/group_camera.gd"
## A window of 1280 by 720: 4 of its pixels for each of the 320 by 180
## screen's, so the zoom steps are 1, 0.75 and 0.5.
const WINDOW := Vector2i(1280, 720)
## Two guests close together, spread across the park's middle, and at
## opposite corners of the path: zooms 1, 0.75 and 0.5 in that window. The
## middle pair's centre falls between two pixels, at x 315.5.
const SPREADS: Array[Array] = [
	[Vector2(300, 264), Vector2(340, 264)],
	[Vector2(151, 200), Vector2(480, 248)],
	[Vector2(72, 72), Vector2(568, 296)],
]


func test_s16_park_camera_follows_the_guests() -> Variant:
	var park := (load(PARK_SCENE) as PackedScene).instantiate()
	var camera := park.get_node("Camera") as Camera2D
	var ground := park.get_node("Ground") as TileMapLayer
	var edges := Rect2i(ground.get_used_rect().position * ground.tile_set.tile_size,
			ground.get_used_rect().size * ground.tile_set.tile_size)
	var script := camera.get_script() as Script
	var follows: bool = camera.get(&"crowd") == park.get_node("Guests")
	var limits := Rect2i(camera.limit_left, camera.limit_top,
			camera.limit_right - camera.limit_left, camera.limit_bottom - camera.limit_top)
	park.free()
	if script == null or script.resource_path != CAMERA_SCRIPT:
		return "Camera needs the script %s" % CAMERA_SCRIPT
	if not follows:
		return "the Camera's Crowd should be Guests"
	if limits != edges:
		return "the Camera's limits should be the park's edges, %s: %s" % [edges, limits]
	return ""


func test_s16_zoom_steps_keep_whole_pixels() -> Variant:
	var camera := (load(CAMERA_SCRIPT) as GDScript).new() as Camera2D
	var found: Array = []
	for window_scale in [1, 2, 3, 4, 6]:
		found.append(camera.call(&"steps_for", window_scale))
	camera.free()
	# A window as big as the screen keeps 0.5 even so: the park must fit.
	var wanted: Array = [[1.0, 0.5], [1.0, 0.5], [1.0, 2.0 / 3.0, 0.5],
			[1.0, 0.75, 0.5], [1.0, 5.0 / 6.0, 4.0 / 6.0, 0.5]]
	for i in wanted.size():
		if not _same_floats(found[i], wanted[i]):
			return "the zoom steps for windows 1, 2, 3, 4 and 6 times the screen should be %s: %s" % [wanted, found]
	return ""


func test_s16_the_zoom_fits_the_guests() -> Variant:
	var old := _set_window(WINDOW)
	var park := await _open_playground()
	var guests := _test_guests(park, [NOBODY, NOBODY])
	var camera := park.get_node("Camera") as Camera2D
	var zooms: Array[float] = []
	var unseen: Array[String] = []
	var whole := true
	for spread in SPREADS:
		for n in 2:
			guests[n].position = spread[n]
		await _wait_zoom()
		zooms.append(camera.zoom.x)
		whole = whole and camera.global_position == camera.global_position.round()
		for guest in guests:
			if not _on_screen(camera, guest):
				unseen.append(str(guest.position))
	_close(park)
	_set_window(old)
	if not _same_floats(zooms, [1.0, 0.75, 0.5]):
		return "the camera should zoom to the closest step that fits the guests, 1, 0.75 and 0.5: %s" % [zooms]
	if not unseen.is_empty():
		return "every guest, head to feet, should be on the screen: %s are not" % [unseen]
	if not whole:
		return "the camera should stand on whole pixels of the park"
	return ""


func test_s16_the_zoom_changes_smoothly() -> Variant:
	var old := _set_window(WINDOW)
	var park := await _open_playground()
	var guests := _test_guests(park, [NOBODY, NOBODY])
	await _wait_zoom()
	var camera := park.get_node("Camera") as Camera2D
	var first := camera.zoom.x
	for n in 2:
		guests[n].position = SPREADS[2][n]
	await _wait_frames(3)
	var during := camera.zoom.x
	await _wait_zoom()
	var after := camera.zoom.x
	_close(park)
	_set_window(old)
	if not is_equal_approx(first, 1.0) or not is_equal_approx(after, 0.5):
		return "the zoom should go from 1 to 0.5 as the guests spread: %.2f, then %.2f" % [first, after]
	if during >= 1.0 or during <= 0.5:
		return "the zoom should move quickly between steps, not jump: %.2f three frames in" % during
	return ""


func test_s16_the_zoom_waits_before_zooming_in() -> Variant:
	var old := _set_window(WINDOW)
	var park := await _open_playground()
	var guests := _test_guests(park, [NOBODY, NOBODY])
	var camera := park.get_node("Camera") as Camera2D
	var zooms: Array[float] = []
	# The guests and the room round them fit 320 px across, zoom 1, while
	# they stand 288 px apart or less; zooming in waits till 256.
	for apart in [350.0, 280.0, 230.0]:
		guests[0].position = Vector2(150, 264)
		guests[1].position = Vector2(150 + apart, 264)
		await _wait_zoom()
		zooms.append(camera.zoom.x)
	_close(park)
	_set_window(old)
	if not _same_floats(zooms, [0.75, 0.75, 1.0]):
		return "the camera should zoom in only once the guests fit with room to spare: %s" % [zooms]
	return ""


func test_s16_the_camera_stays_in_the_park() -> Variant:
	var old := _set_window(WINDOW)
	var park := await _open_playground()
	var guests := _test_guests(park, [NOBODY, NOBODY])
	var camera := park.get_node("Camera") as Camera2D
	var ground := park.get_node("Ground") as TileMapLayer
	var edges := Rect2(Rect2i(ground.get_used_rect().position * ground.tile_set.tile_size,
			ground.get_used_rect().size * ground.tile_set.tile_size))
	var outside: Array[String] = []
	for corner in [[Vector2(72, 72), Vector2(96, 80)], [Vector2(568, 296), Vector2(540, 290)], SPREADS[2]]:
		for n in 2:
			guests[n].position = corner[n]
		await _wait_zoom()
		var screen := _screen(camera)
		if not edges.encloses(screen):
			outside.append(str(screen))
	_close(park)
	_set_window(old)
	if not outside.is_empty():
		return "the camera should show only the park, %s: it showed %s" % [edges, outside]
	return ""


func test_s16_a_prompt_stays_on_the_screen() -> Variant:
	var park := await _park_with_pads()
	var guest := park.get_node("Guests/Guest1") as Node2D
	var prompt := park.get_node("SeatPrompts/Prompt1") as Control
	# By the park's right hedge: the camera can only show it near the
	# screen's right edge, whether it fits the crowd or, from step 34,
	# follows this guest alone.
	guest.position = Vector2(616, 232)
	await _wait_zoom()
	var screen := Rect2(Vector2.ZERO, prompt.get_viewport_rect().size)
	var rect := prompt.get_rect()
	var feet := guest.get_global_transform_with_canvas().origin
	_close(park)
	if not screen.encloses(rect):
		return "a prompt should stay on the screen, %s: %s" % [screen, rect]
	if rect.end.x > feet.x:
		return "at the screen's right edge, a prompt should go on its guest's left: %s, feet at %s" % [rect, feet]
	return ""


# Step 17: falling in -------------------------------------------------------

## A spot on the pond, and seat 1's spot, where its guest comes back.
const POND := Vector2(320, 176)
const SEAT_1 := Vector2(72, 232)
## Falling in, 0.58 s, then a second under before the park brings a guest
## back, then climbing out, 0.63 s.
const FALL_TIME := 0.58
const COMEBACK_TIME := 1.0
const CLIMB_TIME := 0.63


func test_s17_guest_has_a_splash() -> Variant:
	var guest := (load(GUEST_SCENE) as PackedScene).instantiate()
	var splash := guest.get_node_or_null("Splash") as AnimatedSprite2D
	# An AudioStreamPlayer, or from step 41 an AudioStreamPlayer2D.
	var sound := guest.get_node_or_null("SplashSound")
	var frames := splash != null and splash.sprite_frames != null and splash.sprite_frames.has_animation(&"splash")
	var hidden := splash != null and not splash.visible
	var stream := ""
	var bus := &""
	if sound != null:
		var sound_stream := sound.get(&"stream") as AudioStream
		stream = "" if sound_stream == null else sound_stream.resource_path
		bus = sound.get(&"bus")
	guest.free()
	if not frames:
		return "Guest needs an AnimatedSprite2D named Splash with the splash of assets/art/party_effects.tres"
	if not hidden:
		return "Splash should be hidden until a guest falls in"
	if stream != "res://assets/audio/sfx_splash.wav" or bus != &"SFX":
		return "Guest needs a SplashSound playing assets/audio/sfx_splash.wav on the SFX bus"
	return ""


# From step 34 the board walks the guests, on the path, so none fall in.
func test_s17_s33_a_guest_on_the_pond_falls_in() -> Variant:
	var park := await _open_park()
	var guest := park.get_node("Guests/Guest1") as Node2D
	guest.position = POND
	await _wait_physics(3)
	var falling: Array = [guest.get(&"in_water"), _body_animation(guest),
			(guest.get_node("Splash") as AnimatedSprite2D).is_playing(),
			guest.get_node("SplashSound").get(&"playing")]
	_close(park)
	if falling != [true, "fall_down", true, true]:
		return "a guest whose feet are on the pond should fall in with a splash and its sound (in the water, animation, splash, sound): %s" % [falling]
	return ""


func test_s17_s33_a_fallen_guest_goes_under() -> Variant:
	var park := await _open_park()
	var guest := park.get_node("Guests/Guest1") as Node2D
	var went_under: Array[bool] = [false]
	guest.connect(&"fell_in", func() -> void: went_under[0] = true)
	guest.position = Vector2(360, 200)
	await get_tree().create_timer(FALL_TIME + 0.2).timeout
	var under: Array = [went_under[0], guest.visible, (guest.get_node("Shape") as CollisionShape2D).disabled]
	# The other three stand at x 72: the camera's middle, without this one.
	var looks_at := (park.get_node("Camera") as Camera2D).global_position.x
	_close(park)
	if under != [true, false, true]:
		return "after its fall a guest should go under (fell_in, shown, shape off): %s" % [under]
	if looks_at > 100.0:
		return "the camera should leave out a guest under the water: its middle is at x %.0f" % looks_at
	return ""


func test_s17_s33_the_park_brings_a_guest_back() -> Variant:
	var park := await _open_park()
	var guest := park.get_node("Guests/Guest1") as Node2D
	guest.set(&"device", KEYBOARD)
	guest.position = POND
	await get_tree().create_timer(FALL_TIME + COMEBACK_TIME + 0.15).timeout
	var back: Array = [guest.visible, guest.position, _body_animation(guest),
			(guest.get_node("Shape") as CollisionShape2D).disabled]
	await get_tree().create_timer(CLIMB_TIME).timeout
	var after: Array = [guest.get(&"in_water"), _body_animation(guest)]
	var at := guest.position
	_key(KEY_D, true)
	await _wait_physics(12)
	var walked := guest.position.x - at.x
	await _let_go()
	_close(park)
	if back != [true, SEAT_1, "climb_down", false]:
		return "a second after going under, the guest should climb out at its seat's spot (shown, where, animation, shape off): %s" % [back]
	if after != [false, "idle_down"]:
		return "after climbing out, the guest should be out of the water and standing: %s" % [after]
	if walked < 5.0:
		return "after climbing out, the guest should take its player's input again: it moved %.1f px" % walked
	return ""


func test_s17_s33_a_shove_into_the_pond() -> Variant:
	var park := await _open_playground()
	var guests := _test_guests(park, [KEYBOARD, NOBODY])
	# On the path just below the pond: the CPU's guest, and set A's below it,
	# facing it.
	guests[0].position = Vector2(320, 262)
	guests[1].position = Vector2(320, 236)
	guests[0].set(&"facing", "up")
	await _wait_physics(2)
	await _tap_key(KEY_F)
	await get_tree().create_timer(0.5).timeout
	var wet: Array = [guests[0].get(&"in_water"), guests[1].get(&"in_water")]
	_close(park)
	if wet != [false, true]:
		return "a shove should knock the CPU's guest into the pond, and the shover stay on the path: %s" % [wet]
	return ""


func test_s17_s33_a_guest_left_under_is_out() -> Variant:
	var park := await _open_park()
	# A guest of the test's own: the park brings back only its seats' guests,
	# so this one shows what an arena that leaves guests out does.
	var guests := _test_guests(park, [KEYBOARD])
	guests[0].position = POND
	await get_tree().create_timer(FALL_TIME + COMEBACK_TIME + CLIMB_TIME).timeout
	var out: Array = [guests[0].get(&"in_water"), guests[0].visible]
	var at := guests[0].position
	_key(KEY_D, true)
	await _wait_physics(12)
	var moved := guests[0].position.distance_to(at)
	await _let_go()
	_close(park)
	if out != [true, false]:
		return "a guest nobody brings back should stay under the water: %s" % [out]
	if moved > 0.0:
		return "a guest under the water should take no input: it moved %.1f px" % moved
	return ""



# Step 18: a HUD for four ------------------------------------------------------

## The screen, in the art's pixels.
const SCREEN := Rect2(0, 0, 320, 180)
## Where each corner sits: 4 px in from its own corner of the screen.
const CORNER_MARGIN := 4.0


func test_s18_party_tells_when_a_score_changes() -> Variant:
	var party := _party()
	var heard: Array[int] = []
	var hear := func(n: int) -> void: heard.append(n)
	party.connect(&"score_changed", hear)
	party.call(&"add_coins", 2, 5)
	party.call(&"add_trophies", 1, 1)
	party.call(&"add_coins", 3, -4)
	party.disconnect(&"score_changed", hear)
	var scores: Array = [party.call(&"coins", 2), party.call(&"trophies", 1), party.call(&"coins", 3)]
	if heard != [2, 1, 3]:
		return "adding coins or trophies should emit score_changed with the seat: %s" % [heard]
	if scores != [5, 1, 0]:
		return "the seats should hold 5 coins, 1 trophy and no coins (never below none): %s" % [scores]
	return ""


func test_s18_park_has_a_corner_for_each_seat() -> Variant:
	var park := await _park_with_pads()
	var hud := park.get_node_or_null("Hud") as CanvasLayer
	if hud == null:
		_close(park)
		return "the park should have a Hud CanvasLayer"
	var under := hud.layer < (park.get_node("SeatPrompts") as CanvasLayer).layer
	var seats: Array = []
	var edges: Array = []
	var fonts: Array[bool] = []
	var course_font := (load(UI_KIT) as Theme).default_font
	for n in 4:
		var corner := hud.get_node("Screen/Corner%d" % (n + 1)) as Control
		seats.append(corner.get(&"seat"))
		var rect := corner.get_global_rect()
		var x := rect.end.x if n % 2 == 1 else rect.position.x
		var y := rect.end.y if n >= 2 else rect.position.y
		edges.append(Vector2(x, y))
		fonts.append((corner.get_node("Lines/Who/Number") as Label).get_theme_font(&"font") == course_font)
	_close(park)
	if not under:
		return "the HUD should be on a layer under the seats' prompts"
	if seats != [0, 1, 2, 3]:
		return "Corner1 to Corner4 should show seats 0 to 3: %s" % [seats]
	var expected: Array = [Vector2(CORNER_MARGIN, CORNER_MARGIN), Vector2(SCREEN.end.x - CORNER_MARGIN, CORNER_MARGIN),
			Vector2(CORNER_MARGIN, SCREEN.end.y - CORNER_MARGIN), SCREEN.end - Vector2(CORNER_MARGIN, CORNER_MARGIN)]
	if edges != expected:
		return "each corner should sit 4 px in from its own corner of the screen: %s" % [edges]
	if fonts != [true, true, true, true]:
		return "every corner should use the course font, from the menu theme: %s" % [fonts]
	return ""


func test_s18_a_corner_shows_its_seats_device() -> Variant:
	var park := await _park_with_pads()
	var shown := _corner_devices(park)
	_party().call(&"hand_over", 1, NOBODY)
	_party().call(&"hand_over", 3, KEY_SET_B)
	await _wait_physics(1)
	var handed := _corner_devices(park)
	_close(park)
	if shown != [[16, true, false], [0, true, false], [1, true, false], [false, true]]:
		return "each person's corner should show their own device's button, a CPU's the robot: %s" % [shown]
	if handed[1] != [false, true] or handed[3] != [KEY_SET_B, true, false]:
		return "a seat that changes hands should show its new device or the robot: %s" % [handed]
	return ""


func test_s18_a_corner_shows_its_seats_score() -> Variant:
	var park := await _park_with_pads()
	var before := _corner_scores(park)
	_party().call(&"add_coins", 0, 12)
	_party().call(&"add_trophies", 2, 3)
	_party().call(&"add_coins", 3, 105)
	var after := _corner_scores(park)
	_close(park)
	if before != [["0", "0"], ["0", "0"], ["0", "0"], ["0", "0"]]:
		return "a new party's corners should show no coins and no trophies: %s" % [before]
	if after != [["12", "0"], ["0", "0"], ["0", "3"], ["105", "0"]]:
		return "each corner should show its own seat's coins and trophies as they change: %s" % [after]
	return ""


func test_s18_a_corner_wears_its_seats_colour() -> Variant:
	var park := await _park_with_pads()
	var colours := _colours()
	var worn: Array[bool] = []
	for n in 4:
		worn.append((park.get_node("Hud/Screen/Corner%d" % (n + 1)) as CanvasItem).material == _colour_material(colours[n]))
	_close(park)
	if worn != [true, true, true, true]:
		return "each corner should wear its seat's colour: %s" % [worn]
	return ""


func test_s18_corners_keep_apart_at_large_text_and_shrink_back() -> Variant:
	# Set B's key is the widest button: Right Ctrl, on a top corner.
	await _open_join()
	await _tap_key(KEY_CTRL, KEY_LOCATION_RIGHT)
	await _tap_key(KEY_F)
	await _host_starts(KEY_CTRL, KEY_LOCATION_RIGHT)
	await _wait_physics(2)
	var park := get_tree().current_scene
	for n in 4:
		_party().call(&"add_coins", n, 999)
		_party().call(&"add_trophies", n, 99)
	await _wait_physics(2)
	var before := _corner_rects(park)
	var settings := get_tree().root.get_node("Settings")
	settings.set(&"large_text", true)
	settings.call(&"apply")
	await _wait_physics(2)
	var rects := _corner_rects(park)
	var key := (park.get_node("Hud/Screen/Corner1/Lines/Who/Button/Key/KeyName") as Label).text
	settings.set(&"large_text", false)
	settings.call(&"apply")
	await _wait_physics(2)
	var after := _corner_rects(park)
	_close(park)
	if key != "Right Ctrl":
		return "set B's corner should show Right Ctrl, not %s" % key
	for n in 4:
		if not SCREEN.encloses(rects[n]):
			return "at large text, Corner%d should stay on the screen: %s" % [n + 1, rects[n]]
		for m in range(n + 1, 4):
			if rects[n].intersects(rects[m]):
				return "at large text, Corner%d and Corner%d should not overlap: %s, %s" % [n + 1, m + 1, rects[n], rects[m]]
	if after != before:
		return "with large text off again, the corners should be as they were: %s, not %s" % [before, after]
	return ""


# Helpers ---------------------------------------------------------------------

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


# The park's guests are replaced by one guest of our own for each device,
# side by side on the grass, so the test knows where they start.
func _test_guests(park: Node, devices: Array) -> Array[Node2D]:
	var guests := park.get_node("Guests")
	for child in guests.get_children():
		guests.remove_child(child)
		child.queue_free()
	var out: Array[Node2D] = []
	for n in devices.size():
		var guest := (load(GUEST_SCENE) as PackedScene).instantiate() as Node2D
		guest.position = LEFT_SPOT.lerp(RIGHT_SPOT, float(n) / maxf(devices.size() - 1, 1))
		guest.set(&"device", devices[n])
		guests.add_child(guest)
		out.append(guest)
	return out


# The host's Action on the join screen, which starts the party. From step
# 37 it asks how many turns the party plays first, and Action again starts
# it with the first choice, ten.
func _host_starts(physical := KEY_F, side := KEY_LOCATION_UNSPECIFIED) -> void:
	await _tap_key(physical, side)
	var join := get_tree().current_scene
	if join != null and join.has_node("Layout/Lengths") and (join.get_node("Layout/Lengths") as Control).visible:
		await _tap_key(physical, side)


# The join screen, as the current scene, so it can change scenes as it does
# in the game.
func _open_join() -> Node:
	var join := (load(JOIN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(join)
	get_tree().current_scene = join
	await _wait_physics(2)
	return join


# One label's text on each of the four seat cards.
func _card_lines(join: Node, label: String) -> Array[String]:
	var out: Array[String] = []
	for n in 4:
		out.append((join.get_node("Layout/Seats/Seat%d/Lines/%s" % [n + 1, label]) as Label).text)
	return out


# Cast.ALL, reached by its script, so this file never names a class.
func _cast() -> Array:
	return (load(CAST_SCRIPT) as GDScript).get_script_constant_map()["ALL"]


func _characters() -> Array[String]:
	var out: Array[String] = []
	for n in 4:
		out.append(str(_party().call(&"character", n)))
	return out


func _party() -> Node:
	return get_tree().root.get_node("Party")


# Waits out a change of zoom, up to 0.25 s, and a little more.
func _wait_zoom() -> void:
	await get_tree().create_timer(0.4).timeout


# Sets the window's size and returns the size it had. The zoom steps follow
# the window: a headless run's is tiny, 1 of its pixels for each of the
# screen's.
func _set_window(window_size: Vector2i) -> Vector2i:
	var old := get_tree().root.size
	get_tree().root.size = window_size
	return old


# The part of the park the camera shows.
func _screen(camera: Camera2D) -> Rect2:
	var view := camera.get_viewport_rect().size / camera.zoom
	return Rect2(camera.get_screen_center_position() - view / 2.0, view)


# Whether all of a guest, head to feet, is on the camera's screen.
func _on_screen(camera: Camera2D, guest: Node2D) -> bool:
	return _screen(camera).encloses(Rect2(guest.global_position + Vector2(-8, -30), Vector2(16, 30)))


func _same_floats(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if not is_equal_approx(float(a[i]), float(b[i])):
			return false
	return true


# Waits out a prompt's fade, 0.25 s, and a little more.
func _wait_fade() -> void:
	await get_tree().create_timer(0.4).timeout


# Each seat's prompt in the park: the device it shows and whether it shows.
func _seat_prompts(park: Node) -> Array:
	var out: Array = []
	for n in 4:
		var prompt := park.get_node("SeatPrompts/Prompt%d" % (n + 1)) as Control
		out.append([prompt.get(&"device"), prompt.visible])
	return out


# The park with set A in seat 1, controllers 1 and 2 in seats 2 and 3, and a
# CPU in seat 4.
func _park_with_pads() -> Node:
	await _open_join()
	await _tap_key(KEY_F)
	await _tap_button(0, JOY_BUTTON_A)
	await _tap_button(1, JOY_BUTTON_A)
	await _host_starts()
	await _wait_physics(2)
	return get_tree().current_scene


# Each corner of the park's HUD: the device its button shows and whether it
# shows, and whether the robot shows; a CPU's corner, only its button's and
# the robot's.
func _corner_devices(park: Node) -> Array:
	var out: Array = []
	for n in 4:
		var button := park.get_node("Hud/Screen/Corner%d/Lines/Who/Button" % (n + 1)) as Control
		var cpu := park.get_node("Hud/Screen/Corner%d/Lines/Who/Cpu" % (n + 1)) as Control
		if button.visible:
			out.append([button.get(&"device"), true, cpu.visible])
		else:
			out.append([false, cpu.visible])
	return out


# Each corner of the park's HUD, where it is on the screen.
func _corner_rects(park: Node) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for n in 4:
		out.append((park.get_node("Hud/Screen/Corner%d" % (n + 1)) as Control).get_global_rect())
	return out


# Each corner's coins and trophies, as it shows them.
func _corner_scores(park: Node) -> Array:
	var out: Array = []
	for n in 4:
		var lines := "Hud/Screen/Corner%d/Lines/Score/" % (n + 1)
		out.append([(park.get_node(lines + "Coins") as Label).text, (park.get_node(lines + "Trophies") as Label).text])
	return out


func _colours() -> Array[int]:
	var out: Array[int] = []
	for n in 4:
		out.append(int(_party().call(&"colour", n)))
	return out


# SeatColours.material(c), reached by its script, so this file never names a
# class.
func _colour_material(c: int) -> Variant:
	return (load(COLOURS_SCRIPT) as GDScript).call(&"material", c)


func _devices() -> Array:
	var out: Array = []
	for n in 4:
		out.append(_party().call(&"device", n))
	return out


# A key pressed and let go, as a player taps it. Input passes the events on
# once a frame, so the test waits frames, not physics steps: several physics
# steps can run in one frame.
func _tap_key(physical: Key, side := KEY_LOCATION_UNSPECIFIED) -> void:
	_key(physical, true, side)
	await _wait_frames(2)
	await _let_go()
	await _wait_frames(2)


func _tap_button(device: int, button: JoyButton) -> void:
	_button(device, button, true)
	await _wait_frames(2)
	await _let_go()
	await _wait_frames(2)


func _wait_frames(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame


func _body_animation(guest: Node) -> String:
	return str((guest.get_node("Doll/Body") as AnimatedSprite2D).animation)


func _key(physical: Key, pressed: bool, side := KEY_LOCATION_UNSPECIFIED) -> void:
	var event := InputEventKey.new()
	event.device = KEYBOARD
	event.physical_keycode = physical
	event.keycode = physical
	event.location = side
	event.pressed = pressed
	Input.parse_input_event(event)
	if pressed:
		_held_keys.append(Vector2i(physical, side))


func _button(device: int, button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)
	if pressed:
		_held_buttons.append(Vector2i(device, button))


func _stick(device: int, axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	if value != 0.0:
		_held_sticks.append(Vector2i(device, axis))


# Lets go of every key, button and stick sent down, and waits for Input to
# take it in.
func _let_go() -> void:
	for key in _held_keys:
		_key(key.x as Key, false, key.y as KeyLocation)
	for button in _held_buttons:
		_button(button.x, button.y as JoyButton, false)
	for stick in _held_sticks:
		_stick(stick.x, stick.y as JoyAxis, 0.0)
	_held_keys.clear()
	_held_buttons.clear()
	_held_sticks.clear()
	await _wait_physics(2)


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Waits for a process frame first: a press is only read when the next frame
# starts, and several physics steps can run before it does.
func _wait_physics(frames: int) -> void:
	await get_tree().process_frame
	for i in frames:
		await get_tree().physics_frame
