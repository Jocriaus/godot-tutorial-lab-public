# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings. Quality, Button prompts and Menu confirm each step
## through their choices when pressed.

signal closed

## The Button prompts choices, in the order of Prompts.Brand.
const PROMPT_STYLES: Array[String] = ["Auto", "Xbox", "PlayStation", "Nintendo"]
## The Menu confirm choices, in the order of Settings.Confirm.
const CONFIRMS: Array[String] = ["Auto", "Bottom", "Right"]

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _quality: Button = $Panel/Scroll/Menu/Quality
@onready var _prompt_style: Button = $Panel/Scroll/Menu/PromptStyle
@onready var _menu_confirm: Button = $Panel/Scroll/Menu/MenuConfirm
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
	_quality.pressed.connect(_on_quality_pressed)
	_prompt_style.pressed.connect(_on_prompt_style_pressed)
	_menu_confirm.pressed.connect(_on_menu_confirm_pressed)
	_controls_button.pressed.connect(_controls.open)
	_controls.closed.connect(_menu.focus_last)
	_back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the screen with the current options and focuses the item the
## player was on when they last left it.
func open() -> void:
	_master.set_value_no_signal(Settings.volumes[&"Master"])
	_music.set_value_no_signal(Settings.volumes[&"Music"])
	_sfx.set_value_no_signal(Settings.volumes[&"SFX"])
	_fullscreen.set_pressed_no_signal(Settings.fullscreen)
	_large_text.set_pressed_no_signal(Settings.large_text)
	_show_choices()
	show()
	_menu.focus_last()


## Saves the options and hides the screen. A new menu confirm button takes
## over only now: swapping it under the player's thumb, while they press it,
## would lose them in the menu.
func close() -> void:
	Settings.save_settings()
	Prompts.bindings_changed()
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


# Low, Medium, High, then Low again. The game shows the new quality at once,
# behind the menu.
func _on_quality_pressed() -> void:
	Settings.quality = (Settings.current_quality() + 1) % Settings.QUALITY_NAMES.size()
	Settings.apply()
	_show_choices()


func _on_prompt_style_pressed() -> void:
	Settings.prompt_style = (Settings.prompt_style + 1) % PROMPT_STYLES.size()
	# The prompts change at once; the menus' buttons when the screen closes.
	Prompts.changed.emit()
	_show_choices()


func _on_menu_confirm_pressed() -> void:
	Settings.menu_confirm = ((Settings.menu_confirm + 1) % CONFIRMS.size()) as Settings.Confirm
	_show_choices()


# Shows each choice on its button. Auto says which button it comes to.
func _show_choices() -> void:
	_quality.text = "Quality: %s" % Settings.QUALITY_NAMES[Settings.current_quality()]
	_prompt_style.text = "Button prompts: %s" % PROMPT_STYLES[Settings.prompt_style]
	var confirm := "Menu confirm: %s" % CONFIRMS[Settings.menu_confirm]
	if Settings.menu_confirm == Settings.Confirm.AUTO:
		confirm += " (right)" if Prompts.confirm_button() == JOY_BUTTON_B else " (bottom)"
	_menu_confirm.text = confirm
