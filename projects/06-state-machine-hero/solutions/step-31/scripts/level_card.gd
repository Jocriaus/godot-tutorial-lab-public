# SPDX-License-Identifier: MIT
class_name LevelCard
extends CanvasLayer
## A level's title card: its number and name in a frame at the top of the
## screen, faded in with a sting, and out again.

## How long a fade takes, in seconds.
const FADE_TIME := 0.3

var _tween: Tween

@onready var _panel: Control = $Panel
@onready var _number: Label = $Panel/Lines/Number
@onready var _title: Label = $Panel/Lines/Title
@onready var _sting: AudioStreamPlayer = $Sting


func _ready() -> void:
	hide()


## Shows level `number`, called `title`.
func open(number: int, title: String) -> void:
	_number.text = "Forest %d" % number
	_title.text = title
	_panel.modulate.a = 0.0
	show()
	_fade_to(1.0)
	_sting.play()


func close() -> void:
	_fade_to(0.0)
	_tween.tween_callback(hide)


func _fade_to(alpha: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_panel, ^"modulate:a", alpha, FADE_TIME)
