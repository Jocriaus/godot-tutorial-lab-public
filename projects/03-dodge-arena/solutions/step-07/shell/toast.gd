# SPDX-License-Identifier: MIT
extends CanvasLayer
## A short message at the bottom of the screen, such as "Controller
## connected", that fades away by itself. An autoload scene, reached as Toast,
## so it shows over every scene. Its Process Mode is Always, so it also shows
## and fades while the game is paused.

## How long a message stays, in seconds, before it fades.
const SHOW_TIME := 2.5
## How long the fade takes, in seconds.
const FADE_TIME := 0.5

# The running fade, so a new message can stop the last one's.
var _tween: Tween = null

@onready var _row: HBoxContainer = $Row
@onready var _message: Label = $Row/Panel/Message
@onready var _chime: AudioStreamPlayer = $Chime


func _ready() -> void:
	hide()


## Shows a message with a chime, then fades it out.
func show_message(text: String) -> void:
	_message.text = text
	_row.modulate.a = 1.0
	show()
	_chime.play()
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(SHOW_TIME)
	_tween.tween_property(_row, "modulate:a", 0.0, FADE_TIME)
	_tween.tween_callback(hide)
