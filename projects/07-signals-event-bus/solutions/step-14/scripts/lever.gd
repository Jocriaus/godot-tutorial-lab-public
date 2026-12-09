# SPDX-License-Identifier: MIT
class_name Lever
extends StaticBody2D
## A lever on the floor. Using it pulls it over, one way or the other.

## Emitted each time the lever is pulled: on is true when it is now on.
signal toggled(on: bool)

## Whether the lever is on.
var is_on := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	is_on = not is_on
	_sprite.play(&"on" if is_on else &"off")
	_sound.play()
	toggled.emit(is_on)
