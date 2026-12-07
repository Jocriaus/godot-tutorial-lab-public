# SPDX-License-Identifier: MIT
class_name FloorSwitch
extends Area2D
## A switch in the floor that only something heavy presses: a crate. The
## crate drops into it and stays, and the switch stays down.

## Sent once, when a crate first presses the switch.
signal pressed

const UP := Rect2(192, 0, 48, 48)
const DOWN := Rect2(240, 0, 48, 48)

var is_pressed := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Crate or is_pressed:
		return
	is_pressed = true
	(body as Crate).settle_at(global_position.x)
	_sprite.region_rect = DOWN
	_sound.play()
	pressed.emit()
