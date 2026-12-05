# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, the display, text size, and the keys and
## controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Emitted by apply(), after the options have taken effect.
signal applied

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Cart left",
	&"move_right": "Cart right",
	&"aim_up": "Aim up",
	&"aim_down": "Aim down",
	&"fire": "Fire",
	&"next_ammo": "Next ball",
	&"camera": "Camera",
	&"pause": "Pause",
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
## V-Sync: one of DisplayServer.VSYNC_DISABLED, VSYNC_ENABLED or
## VSYNC_ADAPTIVE.
var vsync: int = DisplayServer.VSYNC_ENABLED
## The most frames drawn in a second, or 0 for no limit.
var max_fps := 0
## Whether the frames-per-second counter shows.
var show_fps := false
## How much of the window's resolution the 3D view is drawn at, from 0.5 to
## 1.0, and whether it is scaled up with square pixels (Nearest) or
## smoothly (Bilinear).
var render_scale := 1.0
var scaling_nearest := false
## The part of the screen's width and height kept clear at each edge, from
## 0.0 to 0.1: 0.05 keeps 5% clear all round.
var screen_margin := 0.0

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
	vsync = clampi(config.get_value("display", "vsync", vsync), DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ADAPTIVE)
	max_fps = maxi(config.get_value("display", "max_fps", max_fps), 0)
	show_fps = config.get_value("display", "show_fps", show_fps)
	render_scale = clampf(config.get_value("display", "render_scale", render_scale), 0.5, 1.0)
	scaling_nearest = config.get_value("display", "scaling_nearest", scaling_nearest)
	screen_margin = clampf(config.get_value("display", "screen_margin", screen_margin), 0.0, 0.1)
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
	config.set_value("display", "max_fps", max_fps)
	config.set_value("display", "show_fps", show_fps)
	config.set_value("display", "render_scale", render_scale)
	config.set_value("display", "scaling_nearest", scaling_nearest)
	config.set_value("display", "screen_margin", screen_margin)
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


## Applies the options to the audio buses, the window and the menu theme.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		# Fullscreen fills the screen the window is on now: drag the window
		# to the TV first, and the game goes fullscreen there.
		DisplayServer.window_set_current_screen(DisplayServer.window_get_current_screen())
		DisplayServer.window_set_mode(mode)
	if DisplayServer.window_get_vsync_mode() != vsync:
		DisplayServer.window_set_vsync_mode(vsync as DisplayServer.VSyncMode)
	Engine.max_fps = max_fps
	# Only the 3D view is drawn smaller and scaled up; menus and the HUD are
	# 2D and stay at the window's own resolution.
	var view := get_tree().root
	view.scaling_3d_scale = render_scale
	view.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST if scaling_nearest else Viewport.SCALING_3D_MODE_BILINEAR
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT
	applied.emit()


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
