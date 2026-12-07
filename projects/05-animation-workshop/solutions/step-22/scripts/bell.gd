# SPDX-License-Identifier: MIT
class_name Bell
extends Area2D
## The bell at the top of the workshop. The runner reaching it rings it, and
## that ends the run.

## Sent once, when the runner rings it.
signal rung

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_sprite.play(&"still")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Runner or _sprite.animation == &"ring":
		return
	_sprite.play(&"ring")
	_sound.play()
	rung.emit()
