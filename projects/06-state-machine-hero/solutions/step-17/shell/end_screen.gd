# SPDX-License-Identifier: MIT
class_name EndScreen
extends CanvasLayer
## The end of a level or of the game: a heading, a message, and the way on.
## Put one in the game's scene and open it when play ends. The game pauses
## while it shows. Title goes back to the title screen. The other button is
## the game's: it says what open() is given, such as "Next" or "Retry", and
## emits next_pressed. Given "", it hides, leaving only Title. The game can
## also give it a control of its own to show under the message.

signal next_pressed

const TITLE_SCENE := "res://shell/title.tscn"

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _heading: Label = $Dim/Panel/Menu/Heading
@onready var _message: Label = $Dim/Panel/Menu/Message
@onready var _next: Button = $Dim/Panel/Menu/Next
@onready var _to_title: Button = $Dim/Panel/Menu/ToTitle


func _ready() -> void:
	hide()
	_next.pressed.connect(_on_next_pressed)
	_to_title.pressed.connect(_on_to_title_pressed)


## Pauses the game and shows the screen. next_text is the other button's
## text, or "" for no other button. extra, if given, is the game's own
## control, such as a row of stars; it goes under the message.
func open(heading: String, message: String, next_text := "", extra: Control = null) -> void:
	_heading.text = heading
	_message.text = message
	_next.text = next_text
	_menu.set_button_shown(_next, next_text != "")
	if extra != null:
		_menu.add_child(extra)
		_menu.move_child(extra, _message.get_index() + 1)
	show()
	get_tree().paused = true
	_menu.focus_first()


func _on_next_pressed() -> void:
	hide()
	get_tree().paused = false
	next_pressed.emit()


func _on_to_title_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
