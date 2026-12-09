# SPDX-License-Identifier: MIT
class_name SpeechBubble
extends Node2D
## A speech bubble over someone's head. say() types a line out a letter at
## a time, with a blip every other letter; done() tells when all of it
## shows, and the arrow in the corner says another line follows.

## How fast the letters appear.
const LETTERS_PER_SECOND := 30.0

# Letters shown so far, with the part of the next one.
var _typed := 0.0
var _more := false

@onready var _text: Label = $Panel/Text
@onready var _arrow: Sprite2D = $More
@onready var _blip: AudioStreamPlayer = $Blip


func _ready() -> void:
	hide()


## Shows `line`, typed out from its first letter. `more` shows the arrow
## once the line is all there.
func say(line: String, more := false) -> void:
	_text.text = line
	_text.visible_characters = 0
	_typed = 0.0
	_more = more
	_arrow.hide()
	show()


## True once the whole line shows.
func done() -> bool:
	return _text.visible_characters >= _text.get_total_character_count()


func close() -> void:
	hide()


func _process(delta: float) -> void:
	if not visible or done():
		return
	_typed += LETTERS_PER_SECOND * delta
	var letters := mini(int(_typed), _text.get_total_character_count())
	if letters > _text.visible_characters:
		# A voice: a blip every other letter, never twice at the same pitch.
		if letters % 2 == 0:
			_blip.pitch_scale = randf_range(0.9, 1.3)
			_blip.play()
		_text.visible_characters = letters
	if done():
		_arrow.visible = _more
