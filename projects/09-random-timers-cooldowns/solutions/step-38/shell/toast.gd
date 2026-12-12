# SPDX-License-Identifier: MIT
extends CanvasLayer
## A short message at the bottom of the screen, such as "Controller
## connected", that fades away by itself, with an icon if it is given one.
## A message that comes while another shows waits its turn, so none is lost:
## an achievement isn't wiped by the find that earned it.
## An autoload scene, reached as Toast,
## so it shows over every scene. Its Process Mode is Always, so it also shows
## and fades while the game is paused.

## How long a message stays, in seconds, before it fades.
const SHOW_TIME := 2.5
## How long a message stays at least, in seconds, when another waits.
const SHORT_TIME := 1.0
## How long the fade takes, in seconds.
const FADE_TIME := 0.5

# The running wait or fade.
var _tween: Tween = null
# The messages waiting their turn, oldest first: [text, icon, sound] each.
var _waiting: Array[Array] = []
# True once the message on screen has shown for SHORT_TIME.
var _shown_enough := false

@onready var _row: HBoxContainer = $Row
@onready var _message: Label = $Row/Panel/Line/Message
@onready var _icon: TextureRect = $Row/Panel/Line/Icon
@onready var _chime: AudioStreamPlayer = $Chime
# The chime the scene gives the Chime player, played when no sound is given.
@onready var _usual_chime: AudioStream = _chime.stream


func _ready() -> void:
	hide()


## Shows a message with a chime, then fades it out. An icon, if given, shows
## before the words; a sound, if given, plays instead of the chime. While
## another message shows, this one waits; the same words again, while they
## show or wait, add nothing.
func show_message(text: String, icon: Texture2D = null, sound: AudioStream = null) -> void:
	if (visible and text == _message.text) or (not _waiting.is_empty() and str(_waiting[-1][0]) == text):
		return
	_waiting.append([text, icon, sound])
	if not visible:
		_show_next()
	elif _shown_enough:
		_fade()


## Takes the message off the screen at once, and drops any that wait.
func clear() -> void:
	_waiting.clear()
	if _tween != null:
		_tween.kill()
	_shown_enough = false
	hide()


# Shows the oldest waiting message, or hides the toast when none is left.
func _show_next() -> void:
	if _waiting.is_empty():
		hide()
		return
	var next: Array = _waiting.pop_front()
	var icon := next[1] as Texture2D
	var sound := next[2] as AudioStream
	_message.text = str(next[0])
	_icon.texture = icon
	_icon.visible = icon != null
	_chime.stream = sound if sound != null else _usual_chime
	_row.modulate.a = 1.0
	show()
	_chime.play()
	_shown_enough = false
	_restart_tween().tween_interval(SHORT_TIME)
	_tween.tween_callback(_on_shown_enough)


# After SHORT_TIME a message gives way to one that waits, or else stays the
# rest of SHOW_TIME.
func _on_shown_enough() -> void:
	_shown_enough = true
	if _waiting.is_empty():
		_restart_tween().tween_interval(SHOW_TIME - SHORT_TIME)
		_tween.tween_callback(_fade)
	else:
		_fade()


func _fade() -> void:
	_shown_enough = false
	_restart_tween().tween_property(_row, "modulate:a", 0.0, FADE_TIME)
	_tween.tween_callback(_show_next)


# Stops the running wait or fade, and starts a new tween in its place.
func _restart_tween() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	return _tween
