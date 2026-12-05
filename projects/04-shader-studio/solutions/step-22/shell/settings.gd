# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, V-Sync, text size, which
## effects are on, and the keys and controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Sent after apply() has put the options to work, for scenes that have
## something of their own to switch.
signal applied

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
	&"zap": "Zap",
	&"next_target": "Next target",
	&"pause": "Pause",
}
## The effects the player can switch off, in the order Options shows them,
## each with the name it has there.
const EFFECTS: Dictionary[StringName, String] = {
	&"water": "Water ripples",
	&"sway": "Swaying reeds",
	&"ripple": "Zap ripple",
	&"darkness": "Darkness",
}
## The quality presets, in the order Options steps through them: the effects
## each one has on. Any other mix of effects is called "Custom".
const PRESETS: Dictionary[String, Array] = {
	"Low": [],
	"Medium": [&"water", &"sway"],
	"High": [&"water", &"sway", &"ripple", &"darkness"],
}
## The V-Sync modes, by their names in Options.
const VSYNC_MODES: Dictionary[String, DisplayServer.VSyncMode] = {
	"Off": DisplayServer.VSYNC_DISABLED,
	"On": DisplayServer.VSYNC_ENABLED,
	"Adaptive": DisplayServer.VSYNC_ADAPTIVE,
}
## The device an Input Map event names to mean every keyboard and every
## controller, as the project's own bindings do.
const ALL_DEVICES := -1

## Where the options are saved. The tests point it at a file of their own.
var path := "user://settings.cfg"
## Each bus's volume, from 0.0 (silent) to 1.0 (full).
var volumes: Dictionary[StringName, float] = {&"Master": 1.0, &"Music": 0.8, &"SFX": 0.8}
var fullscreen := false
var large_text := false
## The V-Sync mode, by its name in VSYNC_MODES.
var vsync := "On"
## Whether the game shows its frame rate.
var show_fps := false
## Whether each effect is on.
var effects: Dictionary[StringName, bool] = {
	&"water": true, &"sway": true, &"ripple": true, &"darkness": true,
}

# The menus' shared theme: large text doubles its font size. (A const can't
# be changed, so this is a var.)
var _theme: Theme = preload("res://assets/ui/ui_kit.tres")


func _ready() -> void:
	load_settings()
	apply()


## Reads the saved options. A missing file or value keeps the default, and an
## action with no saved keys or buttons keeps the project's own.
func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	for bus in BUSES:
		volumes[bus] = clampf(config.get_value("audio", bus, volumes[bus]), 0.0, 1.0)
	fullscreen = config.get_value("display", "fullscreen", fullscreen)
	large_text = config.get_value("display", "large_text", large_text)
	show_fps = config.get_value("display", "show_fps", show_fps)
	var saved_vsync: String = config.get_value("display", "vsync", vsync)
	if VSYNC_MODES.has(saved_vsync):
		vsync = saved_vsync
	for effect in EFFECTS:
		effects[effect] = config.get_value("effects", effect, effects[effect])
	for action in REMAPPABLE:
		if config.has_section_key("keys", action):
			var keys: Array[InputEvent] = []
			for code: int in config.get_value("keys", action):
				keys.append(make_key(code as Key))
			_replace(action, false, keys)
		if config.has_section_key("pad", action):
			var buttons: Array[InputEvent] = []
			for index: int in config.get_value("pad", action):
				buttons.append(make_button(index as JoyButton))
			_replace(action, true, buttons)


## Writes the options, keeping any other sections already in the file. Each
## action's keys are saved as physical key codes and its controller buttons
## as button numbers.
func save_settings() -> void:
	var config := ConfigFile.new()
	config.load(path)
	for bus in BUSES:
		config.set_value("audio", bus, volumes[bus])
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "large_text", large_text)
	config.set_value("display", "vsync", vsync)
	config.set_value("display", "show_fps", show_fps)
	for effect in EFFECTS:
		config.set_value("effects", effect, effects[effect])
	for action in REMAPPABLE:
		var keys: Array[int] = []
		for key in bindings(action, false):
			keys.append((key as InputEventKey).physical_keycode)
		config.set_value("keys", action, keys)
		var buttons: Array[int] = []
		for button in bindings(action, true):
			buttons.append((button as InputEventJoypadButton).button_index)
		config.set_value("pad", action, buttons)
	config.save(path)


## Applies the options to the audio buses, the window, the menu theme and
## the shaders' global uniforms, then says so.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	if DisplayServer.window_get_vsync_mode() != VSYNC_MODES[vsync]:
		DisplayServer.window_set_vsync_mode(VSYNC_MODES[vsync])
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT
	# A global uniform has one value for every shader that declares it.
	RenderingServer.global_shader_parameter_set(&"fx_water", effects[&"water"])
	RenderingServer.global_shader_parameter_set(&"fx_sway", effects[&"sway"])
	applied.emit()


## The name of the preset the effects now match, or "Custom" if none does.
func preset() -> String:
	for preset_name in PRESETS:
		var matches := true
		for effect in EFFECTS:
			if effects[effect] != (effect in PRESETS[preset_name]):
				matches = false
		if matches:
			return preset_name
	return "Custom"


## Switches every effect on or off as a preset has it. apply() puts it to
## work.
func use_preset(preset_name: String) -> void:
	for effect in EFFECTS:
		effects[effect] = effect in PRESETS[preset_name]


## An action's keys (pad false) or its controller buttons (pad true). The
## stick isn't listed: the player can't bind it again.
func bindings(action: StringName, pad: bool) -> Array[InputEvent]:
	var found: Array[InputEvent] = []
	for event in InputMap.action_get_events(action):
		if (pad and event is InputEventJoypadButton) or (not pad and event is InputEventKey):
			found.append(event)
	return found


## Binds an action to one key or one controller button, in place of all its
## keys or all its buttons. A stick bound to the action still works.
func rebind(action: StringName, event: InputEvent) -> void:
	if event is InputEventKey:
		_replace(action, false, [make_key((event as InputEventKey).physical_keycode)])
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


## A binding for the key in this place on the keyboard, on every keyboard.
func make_key(code: Key) -> InputEventKey:
	var key := InputEventKey.new()
	key.device = ALL_DEVICES
	key.physical_keycode = code
	return key


## A binding for this button, on every controller.
func make_button(index: JoyButton) -> InputEventJoypadButton:
	var button := InputEventJoypadButton.new()
	button.device = ALL_DEVICES
	button.button_index = index
	return button


# True if two bindings are the same key, or the same controller button.
func _same(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		return (a as InputEventKey).physical_keycode == (b as InputEventKey).physical_keycode
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return (a as InputEventJoypadButton).button_index == (b as InputEventJoypadButton).button_index
	return false


# Takes away an action's keys or buttons and binds it to these instead.
func _replace(action: StringName, pad: bool, events: Array[InputEvent]) -> void:
	for old in bindings(action, pad):
		InputMap.action_erase_event(action, old)
	for event in events:
		InputMap.action_add_event(action, event)
