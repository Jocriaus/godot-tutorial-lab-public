# SPDX-License-Identifier: MIT
class_name Wisp
extends Area2D
## What a defeated spirit leaves behind. The lantern-bearer collects it by
## walking into it.

## Sent when the lantern-bearer collects the wisp.
signal collected(wisp: Wisp)

## The number of the spirit that left this wisp, or -1.
var number := -1

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_sprite.play(&"wisp")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Bearer:
		return
	collected.emit(self)
	# Out of sight and out of reach at once, and freed when its sound is over.
	hide()
	set_deferred(&"monitoring", false)
	_sound.play()
	await get_tree().create_timer(_sound.stream.get_length()).timeout
	queue_free()
