# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings.

signal closed

## The V-Sync button's steps and their names.
const VSYNC_STEPS: Array[int] = [DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE, DisplayServer.VSYNC_DISABLED]
const VSYNC_NAMES: Dictionary[int, String] = {
	DisplayServer.VSYNC_ENABLED: "On", DisplayServer.VSYNC_ADAPTIVE: "Adaptive", DisplayServer.VSYNC_DISABLED: "Off",
}
## The Frame limit button's steps: frames a second, or 0 for no limit.
const FPS_STEPS: Array[int] = [0, 30, 60, 120]

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _vsync: Button = $Panel/Scroll/Menu/VSync
@onready var _frame_limit: Button = $Panel/Scroll/Menu/FrameLimit
@onready var _show_fps: CheckButton = $Panel/Scroll/Menu/ShowFps
@onready var _render_scale_label: Label = $Panel/Scroll/Menu/RenderScaleLabel
@onready var _render_scale: HSlider = $Panel/Scroll/Menu/RenderScale
@onready var _scaling: Button = $Panel/Scroll/Menu/Scaling
@onready var _margin_label: Label = $Panel/Scroll/Menu/ScreenMarginLabel
@onready var _margin: HSlider = $Panel/Scroll/Menu/ScreenMargin
@onready var _margin_guide: Control = $MarginGuide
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
	_vsync.pressed.connect(_on_vsync_pressed)
	_frame_limit.pressed.connect(_on_frame_limit_pressed)
	_show_fps.toggled.connect(_on_show_fps_toggled)
	_render_scale.value_changed.connect(_on_render_scale_changed)
	_scaling.pressed.connect(_on_scaling_pressed)
	_margin.value_changed.connect(_on_margin_changed)
	# The corner brackets show while the margin's slider has the focus.
	_margin.focus_entered.connect(_margin_guide.show)
	_margin.focus_exited.connect(_margin_guide.hide)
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
	_show_fps.set_pressed_no_signal(Settings.show_fps)
	_render_scale.set_value_no_signal(Settings.render_scale)
	_margin.set_value_no_signal(Settings.screen_margin)
	_margin_guide.hide()
	_show_display()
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


# Each press moves V-Sync on to its next step, and round again.
func _on_vsync_pressed() -> void:
	var at := VSYNC_STEPS.find(Settings.vsync)
	Settings.vsync = VSYNC_STEPS[(at + 1) % VSYNC_STEPS.size()]
	Settings.apply()
	_show_display()


func _on_frame_limit_pressed() -> void:
	var at := FPS_STEPS.find(Settings.max_fps)
	Settings.max_fps = FPS_STEPS[(at + 1) % FPS_STEPS.size()]
	Settings.apply()
	_show_display()


func _on_show_fps_toggled(on: bool) -> void:
	Settings.show_fps = on
	Settings.apply()


func _on_render_scale_changed(value: float) -> void:
	Settings.render_scale = value
	Settings.apply()
	_show_display()


func _on_scaling_pressed() -> void:
	Settings.scaling_nearest = not Settings.scaling_nearest
	Settings.apply()
	_show_display()


func _on_margin_changed(value: float) -> void:
	Settings.screen_margin = value
	Settings.apply()
	_show_display()


# Writes the display buttons' texts from the settings.
func _show_display() -> void:
	_vsync.text = "V-Sync: %s" % VSYNC_NAMES.get(Settings.vsync, "On")
	_frame_limit.text = "Frame limit: %s" % ("None" if Settings.max_fps == 0 else str(Settings.max_fps))
	_render_scale_label.text = "3D scale: %d%%" % roundi(Settings.render_scale * 100.0)
	_scaling.text = "Scaling: %s" % ("Nearest" if Settings.scaling_nearest else "Bilinear")
	_margin_label.text = "Screen margin: %d%%" % roundi(Settings.screen_margin * 100.0)
