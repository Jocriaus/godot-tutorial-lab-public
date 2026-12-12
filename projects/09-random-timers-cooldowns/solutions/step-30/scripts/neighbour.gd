# SPDX-License-Identifier: MIT
extends StaticBody2D
## The neighbour, at home from 09:00 to 17:00 (their door keeps the hours).
## Interact for the day's gift: one a day, drawn by Game from the
## neighbour's own table.

@onready var _sound: AudioStreamPlayer = $GiftSound


func _ready() -> void:
	for layer: AnimatedSprite2D in [$Body, $Frock, $Hair]:
		layer.play(&"idle_down")


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	var gift := Game.take_gift()
	if gift.is_empty():
		Toast.show_message("That's all for today. Come back tomorrow!")
		return
	var item: ItemData = gift["item"]
	Toast.show_message("A gift from next door: %s x %d" % [item.display_name, gift["count"]])
	_sound.play()
