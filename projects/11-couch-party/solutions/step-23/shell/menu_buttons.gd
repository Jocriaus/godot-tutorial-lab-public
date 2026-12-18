# SPDX-License-Identifier: MIT
class_name MenuButtons
extends VBoxContainer
## A column of menu items, buttons and sliders, that the keyboard, a
## controller and the mouse all reach. The focused button slides right (a
## focused slider lights its grabber instead), the mouse moves the focus, and
## the focus wraps from the last item to the first, skipping disabled and
## hidden buttons.
## Other children, such as labels, are left alone. The focus cursor ticks
## when the focus moves, so a menu doesn't.
## While the mouse is in use nothing is picked out for the player: an item
## lights only when the pointer is on it. The first key or controller press
## after that picks out the item the player was on last, or the first item.
## A menu remembers the item the player was on, so that coming back to it
## (focus_last) puts them where they were.

## How far the focused button slides right, in pixels.
const SLIDE := 4.0
## How long the slide takes, in seconds.
const SLIDE_TIME := 0.08

const CONFIRM_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

# True after the mouse was the last thing used, in any menu.
static var _mouse_in_use := false
# The menu the player is in: the one that last took the focus.
static var _current: MenuButtons = null

# Made once the menu is ready, so a menu that never joins the tree makes none.
@onready var _sound := AudioStreamPlayer.new()
var _slides: Dictionary[Control, Tween] = {}
# The item the player was on last, other than Back: where focus_last() goes.
var _last: Control = null


func _ready() -> void:
	_sound.bus = &"SFX"
	add_child(_sound)
	for item in _items():
		_wire(item)
	_link_focus()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		# Every menu hears this: each takes the focus off its own items.
		_mouse_in_use = true
		_drop_focus((event as InputEventMouse).global_position)
		return
	# Only the menu the player is in answers the keyboard or a controller,
	# so the flag the menus share changes once.
	if _current != self or not _mouse_in_use:
		return
	var stick := event as InputEventJoypadMotion
	if not (event is InputEventKey or event is InputEventJoypadButton
			or (stick != null and absf(stick.axis_value) > 0.5)):
		return
	_mouse_in_use = false
	# Back on the keyboard or a controller with nothing picked out: this
	# press picks out the item the player was on and does nothing else.
	if is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null and event.is_pressed():
		focus_last()
		get_viewport().set_input_as_handled()


## Makes this the menu the player is in, and focuses its first item that
## isn't disabled. While the mouse is in use it focuses nothing.
func focus_first() -> void:
	_current = self
	if _mouse_in_use:
		_drop_focus(get_global_mouse_position())
		return
	for item in _items():
		if not _is_disabled(item):
			item.grab_focus()
			return


## Like focus_first(), but focuses the item the player was on when they
## last left this menu, if it can still take the focus. Back isn't
## remembered: a player who left by Back comes back to the item before it.
func focus_last() -> void:
	if _last != null and not _is_disabled(_last) and not _mouse_in_use:
		_current = self
		_last.grab_focus()
	else:
		focus_first()


# Takes the focus off this menu's items, unless the pointer, which is at
# `pointer`, is on one.
func _drop_focus(pointer: Vector2) -> void:
	for item in _items():
		if item.has_focus() and not item.get_global_rect().has_point(pointer):
			item.release_focus()


## Adds a button to the menu after it is ready, before `before` if given,
## or at the end: it slides, sounds and takes the focus as the others do.
func add_button(button: BaseButton, before: Control = null) -> void:
	add_child(button)
	if before != null:
		move_child(button, before.get_index())
	_wire(button)
	_link_focus()


## Enables or disables a button, and adds it to or takes it out of the focus
## chain.
func set_button_enabled(button: BaseButton, enabled: bool) -> void:
	button.disabled = not enabled
	_link_focus()
	if not enabled and button.has_focus():
		focus_first()


## Shows or hides a button, and adds it to or takes it out of the focus
## chain.
func set_button_shown(button: BaseButton, shown: bool) -> void:
	button.visible = shown
	_link_focus()
	if not shown and button.has_focus():
		focus_first()


# Hooks an item up: it takes the focus from the mouse, and a button slides
# while focused and sounds when pressed.
func _wire(item: Control) -> void:
	item.focus_entered.connect(_on_focus_entered.bind(item))
	item.mouse_entered.connect(_on_mouse_entered.bind(item))
	if item is BaseButton:
		item.offset_transform_enabled = true
		item.focus_exited.connect(_slide.bind(item, 0.0))
		(item as BaseButton).pressed.connect(_on_pressed.bind(item))


# The children the player can focus: buttons of every kind, and sliders.
func _items() -> Array[Control]:
	var items: Array[Control] = []
	for child in get_children():
		if child is BaseButton or child is Range:
			items.append(child)
	return items


# A hidden item, or a disabled button, can't take the focus.
func _is_disabled(item: Control) -> bool:
	return not item.visible or (item is BaseButton and (item as BaseButton).disabled)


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
	_current = self
	if item.name != "Back":
		_last = item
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
