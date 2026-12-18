# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, the prompts, and the
## keys and controller buttons bound to each action. They are saved in
## settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.
##
## The file is written safely: to settings.cfg.tmp first, then renamed over
## settings.cfg, with the good file it replaces kept as settings.cfg.bak. A
## missing or broken file loads the .bak, and a value that is missing or of
## the wrong kind keeps its default without losing the others.
##
## It owns the sound's volumes, so it also stops every sound before the game
## quits: quit_game(), and the window's X.

## The file's format. Files from before the version was added have none and
## read the same way.
const VERSION := 1

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"move_up": "Move up",
	&"move_down": "Move down",
	&"action": "Action",
	&"pause": "Pause",
	&"b_move_left": "Move left (B)",
	&"b_move_right": "Move right (B)",
	&"b_move_up": "Move up (B)",
	&"b_move_down": "Move down (B)",
	&"b_action": "Action (B)",
	&"b_pause": "Pause (B)",
}
## The device an Input Map event names to mean every keyboard and every
## controller, as the project's own bindings do.
const ALL_DEVICES := -1

## Where the options are saved: user://settings.cfg, or beside a portable
## build's .exe (UserFolder). The tests point it at a file of their own.
var path := UserFolder.path("settings.cfg")
## Each bus's volume, from 0.0 (silent) to 1.0 (full).
var volumes: Dictionary[StringName, float] = {&"Master": 1.0, &"Music": 0.8, &"SFX": 0.8}
var fullscreen := false
var large_text := false
## Which buttons the prompts show: 0 the controller's own (Auto), or a
## brand's, numbered as Prompts.Brand numbers them (1 Xbox, 2 PlayStation,
## 3 Nintendo).
var prompt_style := 0
## Which button confirms in menus: on Auto the right one when Nintendo
## glyphs show, else the bottom one.
enum Confirm { AUTO, BOTTOM, RIGHT }
var menu_confirm := Confirm.AUTO

# The menus' shared theme: large text doubles its font size. (A const can't
# be changed, so this is a var.)
var _theme: Theme = preload("res://assets/ui/ui_kit.tres")


func _ready() -> void:
	load_settings()
	apply()


# The window's X, or Alt+F4: the game quits at once (or, during a run, once
# the pause menu has saved), so the sounds stop now.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		stop_sounds()


## Reads the saved options, from the .bak if settings.cfg is missing or
## broken. A missing value, or one of the wrong kind, keeps the default, and
## an action with no good saved keys or buttons keeps the project's own.
func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK and config.load(path + ".bak") != OK:
		return
	for bus in BUSES:
		volumes[bus] = clampf(_read(config, "audio", bus, volumes[bus]), 0.0, 1.0)
	fullscreen = _read(config, "display", "fullscreen", fullscreen)
	large_text = _read(config, "display", "large_text", large_text)
	prompt_style = clampi(_read(config, "prompts", "style", prompt_style), 0, 3)
	menu_confirm = clampi(_read(config, "prompts", "confirm", menu_confirm), 0, 2) as Confirm
	for action in REMAPPABLE:
		var keys := _read_codes(config, "keys", action)
		# Which side of the keyboard each key is on, for a key that is there
		# twice, such as Ctrl. A file from before sides were kept has none.
		var sides := _read_codes(config, "key_sides", action)
		if not keys.is_empty():
			var events: Array[InputEvent] = []
			for n in keys.size():
				var side := sides[n] if sides.size() == keys.size() else KEY_LOCATION_UNSPECIFIED
				events.append(make_key(keys[n] as Key, side as KeyLocation))
			_replace(action, false, events)
		# Buttons are saved by their place on the pad (JOY_BUTTON_A is the
		# bottom one), so a remap made on one brand of pad works on any.
		var buttons := _read_codes(config, "pad", action)
		if not buttons.is_empty():
			var events: Array[InputEvent] = []
			for index in buttons:
				events.append(make_button(index as JoyButton))
			_replace(action, true, events)


## Writes the options, keeping any other sections already in the file. Each
## action's keys are saved as physical key codes, with the side of the
## keyboard of each (key_sides), and its controller buttons as button
## numbers. The file is written to .tmp first and then renamed, so
## a crash mid-write can't leave a half-written settings.cfg.
func save_settings() -> Error:
	var config := ConfigFile.new()
	var good := config.load(path) == OK
	config.set_value("meta", "version", VERSION)
	for bus in BUSES:
		config.set_value("audio", bus, volumes[bus])
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "large_text", large_text)
	config.set_value("prompts", "style", prompt_style)
	config.set_value("prompts", "confirm", menu_confirm)
	for action in REMAPPABLE:
		var keys: Array[int] = []
		var sides: Array[int] = []
		for key in bindings(action, false):
			keys.append((key as InputEventKey).physical_keycode)
			sides.append((key as InputEventKey).location)
		config.set_value("keys", action, keys)
		config.set_value("key_sides", action, sides)
		var buttons: Array[int] = []
		for button in bindings(action, true):
			buttons.append((button as InputEventJoypadButton).button_index)
		config.set_value("pad", action, buttons)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var error := config.save(path + ".tmp")
	if error != OK:
		return error
	# Only a good file becomes the backup; a broken one is just replaced.
	if good:
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".tmp", path)


## Applies the options to the audio buses, the window and the menu theme.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT


## Stops every sound, then quits. A sound still playing as the game quits is
## reported at exit as leaked, a warning and an error in the player's log.
## The title's Quit and the pause menu's close quit with it.
func quit_game() -> void:
	stop_sounds()
	get_tree().quit()


## Stops every sound in the game.
func stop_sounds() -> void:
	for type: String in ["AudioStreamPlayer", "AudioStreamPlayer2D", "AudioStreamPlayer3D"]:
		for player in get_tree().root.find_children("*", type, true, false):
			player.call(&"stop")


## An action's keys (pad false) or its controller buttons (pad true). The
## stick isn't listed: the player can't bind it again.
func bindings(action: StringName, pad: bool) -> Array[InputEvent]:
	var found: Array[InputEvent] = []
	for event in InputMap.action_get_events(action):
		if (pad and event is InputEventJoypadButton) or (not pad and event is InputEventKey):
			found.append(event)
	return found


## Binds an action to one key or one controller button, in place of all its
## keys or all its buttons. A stick bound to the action still works. A key
## that is on the keyboard twice, such as Ctrl, keeps its side.
func rebind(action: StringName, event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		_replace(action, false, [make_key(key.physical_keycode, key.location)])
	elif event is InputEventJoypadButton:
		_replace(action, true, [make_button((event as InputEventJoypadButton).button_index)])


## The other action, of those the player can bind, that already uses this
## key or controller button, or &"" if none does.
func action_using(event: InputEvent, except: StringName) -> StringName:
	for action in REMAPPABLE:
		if action == except:
			continue
		for bound in bindings(action, event is InputEventJoypadButton):
			if _same(bound, event):
				return action
	return &""


## Binds an action to this key or button, and gives the other action that
## used it the keys or buttons the first one had: the two swap.
func swap(action: StringName, other: StringName, event: InputEvent) -> void:
	var pad := event is InputEventJoypadButton
	var old := bindings(action, pad)
	rebind(action, event)
	_replace(other, pad, old)


## Puts every action back as the project's Input Map has it.
func reset_bindings() -> void:
	InputMap.load_from_project_settings()


## True if the project's Input Map binds the action to a controller at all.
## An action with none, such as a second key set's, takes keys only:
## Options > Controls gives it no controller button.
func uses_pad(action: StringName) -> bool:
	var setting: Dictionary = ProjectSettings.get_setting("input/" + action, {})
	for event: InputEvent in setting.get("events", []):
		if event is InputEventJoypadButton or event is InputEventJoypadMotion:
			return true
	return false


## A binding for the key in this place on the keyboard, on every keyboard.
## With a side, KEY_LOCATION_LEFT or KEY_LOCATION_RIGHT, it is only that
## one of a key the keyboard has twice, such as Right Ctrl.
func make_key(code: Key, side := KEY_LOCATION_UNSPECIFIED) -> InputEventKey:
	var key := InputEventKey.new()
	key.device = ALL_DEVICES
	key.physical_keycode = code
	key.location = side
	return key


## A binding for this button, on every controller.
func make_button(index: JoyButton) -> InputEventJoypadButton:
	var button := InputEventJoypadButton.new()
	button.device = ALL_DEVICES
	button.button_index = index
	return button


# True if two bindings are the same key, or the same controller button. Ctrl
# with no side is the same key as Right Ctrl; Left Ctrl is not.
func _same(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		var one := a as InputEventKey
		var other := b as InputEventKey
		return one.physical_keycode == other.physical_keycode and (one.location == other.location
				or one.location == KEY_LOCATION_UNSPECIFIED or other.location == KEY_LOCATION_UNSPECIFIED)
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return (a as InputEventJoypadButton).button_index == (b as InputEventJoypadButton).button_index
	return false


# Takes away an action's keys or buttons and binds it to these instead.
func _replace(action: StringName, pad: bool, events: Array[InputEvent]) -> void:
	for old in bindings(action, pad):
		InputMap.action_erase_event(action, old)
	for event in events:
		InputMap.action_add_event(action, event)


# A saved value, or `default` if it is missing or of another kind: a volume
# saved as text doesn't stop the rest of the file loading.
func _read(config: ConfigFile, section: String, key: String, default: Variant) -> Variant:
	var value: Variant = config.get_value(section, key, default)
	if typeof(value) == typeof(default):
		return value
	if typeof(default) == TYPE_FLOAT and typeof(value) == TYPE_INT:
		return float(value)
	return default


# A saved list of key codes or button numbers, or [] if it is missing or
# isn't a list of whole numbers.
func _read_codes(config: ConfigFile, section: String, action: StringName) -> Array[int]:
	var codes: Array[int] = []
	var value: Variant = config.get_value(section, action, [])
	if not value is Array:
		return codes
	for code: Variant in value:
		if not code is int:
			return []
		codes.append(code)
	return codes
