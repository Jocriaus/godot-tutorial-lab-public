# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings.

signal closed

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _show_fps: CheckButton = $Panel/Scroll/Menu/ShowFps
@onready var _vsync: Button = $Panel/Scroll/Menu/VSync
@onready var _quality: Button = $Panel/Scroll/Menu/Quality
# The check button for each effect in Settings.EFFECTS.
@onready var _effect_buttons: Dictionary[StringName, CheckButton] = {
	&"water": $Panel/Scroll/Menu/WaterFx,
	&"sway": $Panel/Scroll/Menu/SwayFx,
	&"ripple": $Panel/Scroll/Menu/RippleFx,
	&"darkness": $Panel/Scroll/Menu/DarknessFx,
}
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
	_show_fps.toggled.connect(_on_show_fps_toggled)
	_vsync.pressed.connect(_on_vsync_pressed)
	_quality.pressed.connect(_on_quality_pressed)
	for effect in _effect_buttons:
		_effect_buttons[effect].text = Settings.EFFECTS[effect]
		_effect_buttons[effect].toggled.connect(_on_effect_toggled.bind(effect))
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
	_show_graphics()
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


func _on_show_fps_toggled(on: bool) -> void:
	Settings.show_fps = on
	Settings.apply()


func _on_effect_toggled(on: bool, effect: StringName) -> void:
	Settings.effects[effect] = on
	Settings.apply()
	_show_graphics()


# Each press moves on to the next V-Sync mode, and round to the first.
func _on_vsync_pressed() -> void:
	var modes := Settings.VSYNC_MODES.keys()
	Settings.vsync = modes[(modes.find(Settings.vsync) + 1) % modes.size()]
	Settings.apply()
	_show_graphics()


# Each press moves on to the next preset. From Custom, the first press goes
# to the first preset.
func _on_quality_pressed() -> void:
	var presets := Settings.PRESETS.keys()
	Settings.use_preset(presets[(presets.find(Settings.preset()) + 1) % presets.size()])
	Settings.apply()
	_show_graphics()


# Writes the V-Sync mode and the preset on their buttons, and ticks Show
# FPS and the effects that are on.
func _show_graphics() -> void:
	_show_fps.set_pressed_no_signal(Settings.show_fps)
	_vsync.text = "V-Sync: " + Settings.vsync
	_quality.text = "Quality: " + Settings.preset()
	for effect in _effect_buttons:
		_effect_buttons[effect].set_pressed_no_signal(Settings.effects[effect])
