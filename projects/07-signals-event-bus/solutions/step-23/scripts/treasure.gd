# SPDX-License-Identifier: MIT
class_name Treasure
extends StaticBody2D
## The big chest in the vault, at the end of the dungeon. It opens once, and
## opening it wins the run.

## Whether the lid is up, or going up.
var is_open := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _lid: AudioStreamPlayer2D = $Lid


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	if is_open:
		return
	is_open = true
	_sprite.play(&"opening")
	_lid.play()
	await _sprite.animation_finished
	_sprite.play(&"open")
	# The end of the run matters to the dungeon, a scene the vault knows
	# nothing about: the news goes on the bus.
	Events.treasure_found.emit()
