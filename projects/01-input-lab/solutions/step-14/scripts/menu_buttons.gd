# SPDX-License-Identifier: MIT
class_name MenuButtons
extends VBoxContainer
## A column of menu items, buttons and sliders, that the keyboard, a
## controller and the mouse all reach. The focused button slides right (a
## focused slider lights its grabber instead), the mouse moves the focus, and
## the focus wraps from the last item to the first, skipping disabled buttons.
## Other children, such as labels, are left alone.

## How far the focused button slides right, in pixels.
const SLIDE := 4.0
## How long the slide takes, in seconds.
const SLIDE_TIME := 0.08

const MOVE_SOUND: AudioStream = preload("res://assets/audio/ui_move.wav")
const CONFIRM_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

# Made once the menu is ready, so a menu that never joins the tree makes none.
@onready var _sound := AudioStreamPlayer.new()
var _focused: Control = null
var _slides: Dictionary[Control, Tween] = {}


func _ready() -> void:
	_sound.bus = &"SFX"
	add_child(_sound)
	for item in _items():
		item.focus_entered.connect(_on_focus_entered.bind(item))
		item.mouse_entered.connect(_on_mouse_entered.bind(item))
		if item is BaseButton:
			item.offset_transform_enabled = true
			item.focus_exited.connect(_slide.bind(item, 0.0))
			(item as BaseButton).pressed.connect(_on_pressed.bind(item))
	_link_focus()


## Focuses the first item that isn't disabled, without the move sound.
func focus_first() -> void:
	_focused = null
	for item in _items():
		if not _is_disabled(item):
			item.grab_focus()
			return


## Enables or disables a button, and adds it to or takes it out of the focus
## chain.
func set_button_enabled(button: BaseButton, enabled: bool) -> void:
	button.disabled = not enabled
	_link_focus()
	if not enabled and button.has_focus():
		focus_first()


# The children the player can focus: buttons of every kind, and sliders.
func _items() -> Array[Control]:
	var items: Array[Control] = []
	for child in get_children():
		if child is BaseButton or child is Range:
			items.append(child)
	return items


func _is_disabled(item: Control) -> bool:
	return item is BaseButton and (item as BaseButton).disabled


# Down from the last enabled item goes to the first, and up from the first
# to the last. A disabled button can't take the focus at all.
func _link_focus() -> void:
	var enabled: Array[Control] = []
	for item in _items():
		item.focus_mode = Control.FOCUS_NONE if _is_disabled(item) else Control.FOCUS_ALL
		if not _is_disabled(item):
			enabled.append(item)
	for i in enabled.size():
		var item := enabled[i]
		item.focus_neighbor_top = item.get_path_to(enabled[i - 1])
		item.focus_neighbor_bottom = item.get_path_to(enabled[(i + 1) % enabled.size()])


func _on_focus_entered(item: Control) -> void:
	if _focused != null and _focused != item:
		_play(MOVE_SOUND)
	_focused = item
	if item is BaseButton:
		_slide(item, SLIDE)


func _on_mouse_entered(item: Control) -> void:
	if not _is_disabled(item):
		item.grab_focus()


# A button named Back plays the back sound; every other button confirms.
func _on_pressed(button: BaseButton) -> void:
	_play(BACK_SOUND if button.name == "Back" else CONFIRM_SOUND)


func _slide(item: Control, to: float) -> void:
	if _slides.has(item):
		_slides[item].kill()
	var tween := create_tween()
	tween.tween_property(item, "offset_transform_position:x", to, SLIDE_TIME)
	_slides[item] = tween


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
