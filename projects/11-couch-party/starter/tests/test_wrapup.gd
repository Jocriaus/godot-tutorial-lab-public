# SPDX-License-Identifier: MIT
# Tests for the wrap-up (steps 42 to 44): four players with one controller,
# the export, and the art and sounds. They reach the game only through
# paths, node names and dynamic calls, so this file loads in the project as
# it stands after any step.
extends Node

const JOIN_SCENE := "res://scenes/join.tscn"
const PARK_SCENE := "res://scenes/park.tscn"
const BALLOON_PUMP := "res://scenes/minigames/balloon_pump.tscn"
## Key set A's device, and key set B's.
const KEY_SET_A := 16
const KEY_SET_B := 17
## The pretend controller's device: Pad 4, clear of the first real ones.
const PRETEND := 3
## How long a minigame takes from the last person ready to Go!.
const TO_GO := 0.4 + 4 * 0.6

var _held_keys: Array[Vector2i] = []
var _held_buttons: Array[Vector2i] = []
# Each joy_connection_changed the game heard: [device, connected].
var _connections: Array = []


# Step 42: four players with one controller ----------------------------------


# F9 shows the debug panel, even with the game paused; its button plugs in a
# pretend Pad 4, which the game hears as a controller connecting. While it's
# in, I, J, K and L are its stick, U its A button, O its B and P its Start;
# unplugged, it lets go of all of them and the keys do nothing.
func test_s42_a_pretend_controller() -> Variant:
	var pads := get_tree().root.get_node_or_null("DebugPads")
	if pads == null:
		return "the game needs an autoload named DebugPads"
	var panel := pads.get_node_or_null("Panel") as Control
	var plug := pads.get_node_or_null("Panel/Lines/Plug") as Button
	if panel == null or plug == null:
		return "DebugPads needs a Panel with a Plug button in Panel/Lines"
	if panel.visible:
		return "the debug panel should start hidden"
	if plug.focus_mode != Control.FOCUS_NONE:
		return "the Plug button's Focus Mode should be None, so only the mouse presses it"
	# Paused, as when Controller Missing shows: the panel must work then too.
	get_tree().paused = true
	await _tap_key(KEY_F9)
	var shown := panel.visible
	Input.joy_connection_changed.connect(_on_connection)
	plug.pressed.emit()
	await _wait_frames(2)
	var plugged := _connections.duplicate()
	_key(KEY_L, true)
	_key(KEY_I, true)
	_key(KEY_U, true)
	await _wait_frames(3)
	var held := [Input.get_joy_axis(PRETEND, JOY_AXIS_LEFT_X), Input.get_joy_axis(PRETEND, JOY_AXIS_LEFT_Y),
			Input.is_joy_button_pressed(PRETEND, JOY_BUTTON_A)]
	_key(KEY_I, false)
	_key(KEY_U, false)
	_key(KEY_P, true)
	await _wait_frames(3)
	var later := [Input.get_joy_axis(PRETEND, JOY_AXIS_LEFT_X), Input.get_joy_axis(PRETEND, JOY_AXIS_LEFT_Y),
			Input.is_joy_button_pressed(PRETEND, JOY_BUTTON_A), Input.is_joy_button_pressed(PRETEND, JOY_BUTTON_START)]
	plug.pressed.emit()
	await _wait_frames(3)
	var unplugged := [_connections.duplicate(), Input.get_joy_axis(PRETEND, JOY_AXIS_LEFT_X),
			Input.is_joy_button_pressed(PRETEND, JOY_BUTTON_START)]
	_key(KEY_K, true)
	await _wait_frames(3)
	var ignored := Input.get_joy_axis(PRETEND, JOY_AXIS_LEFT_Y)
	await _let_go()
	await _tap_key(KEY_F9)
	var hidden := not panel.visible
	get_tree().paused = false
	Input.joy_connection_changed.disconnect(_on_connection)
	if not shown or not hidden:
		return "F9 should show the debug panel and hide it again, even with the game paused"
	if plugged != [[PRETEND, true]]:
		return "the Plug button should connect Pad 4 (device 3): %s" % [plugged]
	if held != [1.0, -1.0, true]:
		return "L and I should push the stick right and up, U press A: %s" % [held]
	if later != [1.0, 0.0, false, true]:
		return "letting go of I and U, and pressing P, should leave the stick right and press Start: %s" % [later]
	if unplugged != [[[PRETEND, true], [PRETEND, false]], 0.0, false]:
		return "the Plug button again should disconnect Pad 4 and let go of everything: %s" % [unplugged]
	if ignored != 0.0:
		return "the keys should do nothing with the pretend controller unplugged"
	return ""


# With one real controller, four people can still join: key set A, key set
# B, Pad 1 and the pretend Pad 4, each in the next seat.
func test_s42_four_seats_with_one_controller() -> Variant:
	var plug := get_tree().root.get_node_or_null("DebugPads/Panel/Lines/Plug") as Button
	if plug == null:
		return "the game needs the DebugPads autoload, with its Plug button"
	plug.pressed.emit()
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_key(KEY_CTRL, KEY_LOCATION_RIGHT)
	await _tap_button(0, JOY_BUTTON_A)
	await _tap_key(KEY_U)
	var devices := (_party().get(&"devices") as Array).duplicate()
	var names := []
	for card in join.get_node("Layout/Seats").get_children():
		names.append((card.get_node("Lines/Who") as Label).text)
	_close(join)
	plug.pressed.emit()
	await _wait_frames(2)
	if devices != [KEY_SET_A, KEY_SET_B, 0, PRETEND]:
		return "key set A, key set B, Pad 1 and the pretend pad should take the four seats: %s" % [devices]
	if names[3] != "Pad 4":
		return "the fourth card should name Pad 4, not '%s'" % names[3]
	return ""


# Four simulated controllers, Pads 1 to 4, join on the join screen and the
# host's starts the party; then they play Balloon Pump: each ready at the
# rules card, then pumping, Pad 4 most, and Pad 4 comes first.
func test_s42_four_controllers_join_and_play() -> Variant:
	var join := await _open_join()
	for device in 4:
		await _tap_button(device, JOY_BUTTON_A)
	var devices := (_party().get(&"devices") as Array).duplicate()
	await _tap_button(0, JOY_BUTTON_A)
	if get_tree().current_scene == join:
		await _tap_button(0, JOY_BUTTON_A)
	await _wait_frames(4)
	var started := get_tree().current_scene != join and get_tree().current_scene != null \
			and get_tree().current_scene.scene_file_path == PARK_SCENE
	_close(get_tree().current_scene)
	_close(join)
	if devices != [0, 1, 2, 3]:
		return "Pads 1 to 4 should take the four seats in turn: %s" % [devices]
	if not started:
		return "Pad 1, the host, should start the party"
	var minigame := await _open(BALLOON_PUMP)
	var carded := await _wait_for(func() -> bool: return (minigame.get_node("RulesCard") as CanvasLayer).visible, 2.0)
	for device in 4:
		await _tap_button(device, JOY_BUTTON_A)
	var playing := await _wait_for(func() -> bool: return minigame.get(&"playing") == true, TO_GO + 1.0)
	for device in 4:
		for i in device + 1:
			await _tap_button(device, JOY_BUTTON_A)
	var scores := (minigame.get(&"scores") as Array).duplicate()
	minigame.call(&"end")
	var places := (minigame.get(&"places") as Array).duplicate()
	_close(minigame)
	if not carded or not playing:
		return "Balloon Pump should start once all four are ready: rules card %s, playing %s" % [carded, playing]
	if scores != [1, 2, 3, 4]:
		return "each pad's presses should pump its own balloon: %s" % [scores]
	if places[3] != 1:
		return "Pad 4, with the most pumps, should come first: %s" % [places]
	return ""


# A controller unplugged in the middle of a minigame pauses it and names
# its seat; plugged back in, the minigame carries on.
func test_s42_a_controller_unplugged_mid_minigame() -> Variant:
	var party := _party()
	party.call(&"free_all_seats")
	for device in 4:
		party.call(&"join", device)
	party.call(&"start")
	var minigame := await _open(BALLOON_PUMP)
	await _wait_for(func() -> bool: return (minigame.get_node("RulesCard") as CanvasLayer).visible, 2.0)
	for device in 4:
		await _tap_button(device, JOY_BUTTON_A)
	var playing := await _wait_for(func() -> bool: return minigame.get(&"playing") == true, TO_GO + 1.0)
	var panel := minigame.get_node("MissingController") as CanvasLayer
	Input.joy_connection_changed.emit(2, false)
	await _wait_frames(1)
	var paused := [get_tree().paused, panel.visible,
			(panel.get_node("Dim/Panel/Lines/Message") as Label).text]
	Input.joy_connection_changed.emit(2, true)
	await _wait_frames(1)
	var after := [get_tree().paused, panel.visible, minigame.get(&"playing")]
	_close(minigame)
	get_tree().paused = false
	if not playing:
		return "Balloon Pump should start once all four are ready"
	if paused != [true, true, "Player 3: Pad 3"]:
		return "unplugging Pad 3 should pause the minigame and name its seat: %s" % [paused]
	if after != [false, false, true]:
		return "plugging it back in should carry on with the minigame: %s" % [after]
	return ""


# Step 43: a Windows export --------------------------------------------------

const ICON := "res://assets/ui/app_icon.png"
const PRESETS := "res://export_presets.cfg"
const TITLE_SCENE := "res://shell/title.tscn"
const PRODUCT := "Couch Party"
const EXPORT_PATH := "build/Couch Party.exe"
## The export preset's Icon Interpolation: Nearest, so the icon's pixels stay
## square at every size.
const NEAREST := 0


# The project has a version, such as 1.0.0, and the game's own 16 x 16 icon.
func test_s43_version_and_icon() -> Variant:
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	if RegEx.create_from_string("^\\d+\\.\\d+\\.\\d+$").search(version) == null:
		return "Application > Config > Version should be three numbers such as 1.0.0, not '%s'" % version
	var icon := str(ProjectSettings.get_setting("application/config/icon", ""))
	if icon != ICON:
		return "Application > Config > Icon should be %s, not '%s'" % [ICON, icon]
	var texture := load(ICON) as Texture2D
	if texture == null or texture.get_size() != Vector2(16, 16):
		return "%s should load as a 16 x 16 picture" % ICON
	return ""


# The title shows the version in its corner, from the project's setting.
func test_s43_the_title_shows_the_version() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	add_child(title)
	await get_tree().process_frame
	var label := title.get_node_or_null("Version") as Label
	var text := label.text if label != null else "(no Label named Version)"
	var shown := label != null and label.is_visible_in_tree()
	title.free()
	var want := "v%s" % ProjectSettings.get_setting("application/config/version", "")
	if text != want or not shown:
		return "the title's Version label should show %s, not '%s' (shown %s)" % [want, text, shown]
	return ""


# A Windows Desktop preset for the release: the .exe in build/ with the game
# packed inside it and the tests left out; the icon scaled with Nearest; the
# product's name and description; the versions left empty, so the export
# takes the project's.
func test_s43_a_windows_release_preset() -> Variant:
	var presets := ConfigFile.new()
	if presets.load(PRESETS) != OK:
		return "the project needs export_presets.cfg: Project > Export > Add... > Windows Desktop"
	var preset := ""
	for section in presets.get_sections():
		if not section.ends_with(".options") and presets.get_value(section, "platform", "") == "Windows Desktop":
			preset = section
	if preset == "":
		return "export_presets.cfg should hold a Windows Desktop preset"
	var options := preset + ".options"
	var found := {
		"Export Path": presets.get_value(preset, "export_path", ""),
		"Embed PCK": presets.get_value(options, "binary_format/embed_pck", false),
		"Icon": presets.get_value(options, "application/icon", ""),
		"Icon Interpolation": presets.get_value(options, "application/icon_interpolation", -1),
		"Product Name": presets.get_value(options, "application/product_name", ""),
		"File Description": presets.get_value(options, "application/file_description", ""),
		"File Version": presets.get_value(options, "application/file_version", ""),
		"Product Version": presets.get_value(options, "application/product_version", ""),
	}
	var want := {
		"Export Path": EXPORT_PATH,
		"Embed PCK": true,
		"Icon": ICON,
		"Icon Interpolation": NEAREST,
		"Product Name": PRODUCT,
		"File Description": PRODUCT,
		"File Version": "",
		"Product Version": "",
	}
	for key: String in want:
		if typeof(found[key]) != typeof(want[key]) or found[key] != want[key]:
			return "the Windows Desktop preset's %s should be %s, not %s" % [key, want[key], found[key]]
	if not "tests/*" in str(presets.get_value(preset, "exclude_filter", "")):
		return "the preset should leave the tests out: tests/* in its Resources tab's exclude filter"
	return ""


# Step 44: how the art and sounds were made ----------------------------------

# The kinds of file in assets/ that Godot imports (each has a .import file
# beside it), and the importers that leave a file to another one: the
# font's picture can be read by the font itself, course_font.fnt.
const IMPORTED_KINDS: Array[String] = ["png", "wav", "fnt"]
const LEFT_ALONE: Array[String] = ["skip", "keep"]


# Every picture, sound, font and resource in assets/ loads, and every JSON
# file beside them parses: whatever rebuilt them (the scripts, or a copy of
# starter/) left nothing half-written.
func test_s44_every_asset_loads() -> Variant:
	var checked := 0
	for file in _files_in("res://assets"):
		var kind := file.get_extension()
		if kind == "json":
			if JSON.parse_string(FileAccess.get_file_as_string(file)) == null:
				return "%s isn't JSON Godot can read" % file
			checked += 1
			continue
		if kind != "tres" and kind not in IMPORTED_KINDS:
			continue
		if kind in IMPORTED_KINDS:
			var imported := ConfigFile.new()
			if imported.load(file + ".import") != OK:
				return "%s has no .import file: open the project in the editor to import it" % file
			if str(imported.get_value("remap", "importer", "")) in LEFT_ALONE:
				continue
		if ResourceLoader.load(file) == null:
			# A file whose import failed stays marked as failed, even once
			# a good copy replaces it, until it is imported again.
			if kind in IMPORTED_KINDS:
				return "%s doesn't load: copy it from starter/ again, select it in the FileSystem dock and click Reimport in the Import dock" % file
			return "%s doesn't load: copy it from starter/ again" % file
		checked += 1
	if checked < 100:
		return "only %d files in assets/ load: copy starter/assets/ in again" % checked
	return ""


# Helpers ---------------------------------------------------------------------


# Every file under `dir`, in its subfolders too, but not Godot's .import and
# .uid files beside them.
func _files_in(dir: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() not in ["import", "uid"]:
			found.append(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_files_in(dir.path_join(sub)))
	return found


func _party() -> Node:
	return get_tree().root.get_node("Party")


func _on_connection(device: int, connected: bool) -> void:
	_connections.append([device, connected])


# A scene, opened as the current scene.
func _open(path: String) -> Node:
	var scene := (load(path) as PackedScene).instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await _wait_frames(2)
	return scene


# The join screen, as the current scene, so it can change scenes as it does
# in the game.
func _open_join() -> Node:
	return await _open(JOIN_SCENE)


# Frees a node the test opened, unless the game has freed it already, as a
# change of scene does.
func _close(node: Variant) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		(node as Node).free()


func _key(physical: Key, pressed: bool, side := KEY_LOCATION_UNSPECIFIED) -> void:
	var event := InputEventKey.new()
	event.device = KEY_SET_A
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


# Lets go of every key and button sent down, and waits for Input to take it
# in.
func _let_go() -> void:
	for key in _held_keys:
		_key(key.x as Key, false, key.y as KeyLocation)
	for button in _held_buttons:
		_button(button.x, button.y as JoyButton, false)
	_held_keys.clear()
	_held_buttons.clear()
	await _wait_physics(2)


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


func _wait_physics(steps: int) -> void:
	for i in steps:
		await get_tree().physics_frame


# Waits until a condition holds, for at most a given time; says whether it
# came true.
func _wait_for(condition: Callable, seconds: float) -> bool:
	var timer := get_tree().create_timer(seconds)
	while not condition.call():
		if timer.time_left <= 0.0:
			return false
		await get_tree().process_frame
	return true
