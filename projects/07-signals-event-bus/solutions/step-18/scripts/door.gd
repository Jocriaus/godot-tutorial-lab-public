# SPDX-License-Identifier: MIT
class_name Door
extends StaticBody2D
## A door in the archway of a north wall. Closed, it fills the arch; open,
## the way through is free. It shuts a moment after it is told to close, so
## there is time to get through.

## Whether the door is open, or opening.
var is_open := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _close_timer: Timer = $CloseTimer
@onready var _sound: AudioStreamPlayer2D = $Sound


## Opens the door, or keeps it open if it was about to shut.
func open() -> void:
	_close_timer.stop()
	if is_open:
		return
	is_open = true
	# A switch's signal arrives while physics reports the step onto it, when a
	# shape can't be switched off, so it is switched off just after.
	_shape.set_deferred(&"disabled", true)
	_sprite.play(&"opening")
	_sound.play()


## Shuts the door when CloseTimer runs out, unless open() comes first.
func close() -> void:
	if is_open:
		_close_timer.start()


## Opens the door when on is true and closes it when on is false. It takes
## what a switch's toggled signal sends, so the two can be connected.
func set_open(on: bool) -> void:
	if on:
		open()
	else:
		close()


# Connected in the Signals dock: CloseTimer's timeout.
func _on_close_timer_timeout() -> void:
	is_open = false
	_shape.set_deferred(&"disabled", false)
	_sprite.play_backwards(&"opening")
	_sound.play()


# Connected in the Signals dock: the Sprite's animation_finished. Opening
# ends with the leaves folded back, and open shows the empty arch; closing
# (opening played backwards) ends on closed.
func _on_sprite_animation_finished() -> void:
	_sprite.play(&"open" if is_open else &"closed")
