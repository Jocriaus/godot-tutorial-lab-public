# SPDX-License-Identifier: MIT
class_name CheckpointFlag
extends Area2D
## A checkpoint. It hangs limp until the runner reaches it, then waves for
## good; the save records it, and Continue starts in its room.

## Sent the first time the runner reaches it, with its number.
signal reached(number: int)

## The checkpoint's number: the room it stands in, counting the first as 0.
@export var number := 1

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	# A checkpoint the save already has stays raised.
	_sprite.play(&"wave" if Game.checkpoint() >= number else &"down")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Runner or _sprite.animation == &"wave":
		return
	_sprite.play(&"wave")
	_sound.play()
	reached.emit(number)
