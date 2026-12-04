# SPDX-License-Identifier: MIT
extends Control
## The end of the day: whether every parcel was delivered in time, and the
## way back to the title. The save is left as it was, so Continue goes on
## from the last time the run was saved.

const TITLE_SCENE := "res://scenes/title.tscn"

@onready var _menu: MenuButtons = $Menu
@onready var _heading: Label = $Menu/Heading
@onready var _message: Label = $Menu/Message
@onready var _to_title: Button = $Menu/ToTitle


func _ready() -> void:
	var result := Game.day_result
	if result.get("won", false):
		_heading.text = "All delivered!"
		_message.text = "Every parcel is home, with %s to spare." % Hud.clock_text(result["time_left"])
	else:
		_heading.text = "The day is over"
		_message.text = "%d of %d parcels delivered." % [result.get("delivered", 0), result.get("total", 0)]
	_to_title.pressed.connect(_on_to_title_pressed)
	_menu.focus_first()


func _on_to_title_pressed() -> void:
	get_tree().change_scene_to_file(TITLE_SCENE)
