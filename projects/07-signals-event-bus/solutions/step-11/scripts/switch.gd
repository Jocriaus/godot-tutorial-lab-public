# SPDX-License-Identifier: MIT
class_name Switch
extends Area2D
## A floor switch. It is down while anything stands on it, and says so when
## that changes.

## Emitted when the first body steps on (on is true) and when the last one
## steps off (on is false).
signal toggled(on: bool)

## How many bodies stand on the switch.
var _bodies := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: the Switch's own body_entered.
func _on_body_entered(_body: Node2D) -> void:
	_bodies += 1
	# Only the first body presses the switch; a second one changes nothing.
	if _bodies == 1:
		_press(true)


# Connected in the Signals dock: the Switch's own body_exited.
func _on_body_exited(_body: Node2D) -> void:
	_bodies -= 1
	# Only the last body to step off lets it up.
	if _bodies == 0:
		_press(false)


func _press(down: bool) -> void:
	_sprite.play(&"down" if down else &"up")
	_sound.play()
	toggled.emit(down)
