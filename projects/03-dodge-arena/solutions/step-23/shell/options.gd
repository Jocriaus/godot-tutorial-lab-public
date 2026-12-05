# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings. Rumble steps through Full, Off and Low, and Test rumble
## tries it; both are greyed out when no connected controller can rumble.

signal closed

## The Rumble button's steps, in the order a press goes through them.
const RUMBLE_STEPS: Array[float] = [1.0, 0.0, 0.5]
const RUMBLE_NAMES: Dictionary[float, String] = {1.0: "Full", 0.0: "Off", 0.5: "Low"}

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _rumble: Button = $Panel/Scroll/Menu/Rumble
@onready var _rumble_test: Button = $Panel/Scroll/Menu/RumbleTest
@onready var _controls_button: Button = $Panel/Scroll/Menu/Controls
@onready var _back: Button = $Panel/Scroll/Menu/Back
@onready var _controls: ControlsScreen = $Controls


func _ready() -> void:
	hide()
	_master.value_changed.connect(_on_volume_changed.bind(&"Master"))
	_music.value_changed.connect(_on_volume_changed.bind(&"Music"))
	_sfx.value_changed.connect(_on_volume_changed.bind(&"SFX"))
	_fullscreen.toggled.connect(_on_fullscreen_toggled)
	_large_text.toggled.connect(_on_large_text_toggled)
	_rumble.pressed.connect(_on_rumble_pressed)
	_rumble_test.pressed.connect(Rumble.test)
	_controls_button.pressed.connect(_controls.open)
	_controls.closed.connect(_controls_button.grab_focus)
	_back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the screen with the current options and focuses its first item.
func open() -> void:
	_master.set_value_no_signal(Settings.volumes[&"Master"])
	_music.set_value_no_signal(Settings.volumes[&"Music"])
	_sfx.set_value_no_signal(Settings.volumes[&"SFX"])
	_fullscreen.set_pressed_no_signal(Settings.fullscreen)
	_large_text.set_pressed_no_signal(Settings.large_text)
	_show_rumble()
	show()
	_menu.focus_first()


## Saves the options and hides the screen.
func close() -> void:
	Settings.save_settings()
	hide()
	closed.emit()


func _on_volume_changed(value: float, bus: StringName) -> void:
	Settings.volumes[bus] = value
	Settings.apply()


func _on_fullscreen_toggled(on: bool) -> void:
	Settings.fullscreen = on
	Settings.apply()


func _on_large_text_toggled(on: bool) -> void:
	Settings.large_text = on
	Settings.apply()


# Each press moves on to the next step, and round again.
func _on_rumble_pressed() -> void:
	var at := RUMBLE_STEPS.find(Settings.rumble)
	Settings.rumble = RUMBLE_STEPS[(at + 1) % RUMBLE_STEPS.size()]
	_show_rumble()


# Shows the Rumble setting, and greys both rumble buttons out when no
# connected controller has rumble motors.
func _show_rumble() -> void:
	_rumble.text = "Rumble: %s" % RUMBLE_NAMES.get(Settings.rumble, "Full")
	var can := Rumble.can_rumble()
	_menu.set_button_enabled(_rumble, can)
	_menu.set_button_enabled(_rumble_test, can and Settings.rumble > 0.0)
