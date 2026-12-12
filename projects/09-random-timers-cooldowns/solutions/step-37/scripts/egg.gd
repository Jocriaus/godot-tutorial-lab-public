# SPDX-License-Identifier: MIT
class_name Egg
extends Node2D
## An egg in the yard, laid this morning. Interact picks it up.

## The hen that laid it: the egg's key in Game's save.
var hen := ""

@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	Game.take_egg(hen)
	Events.item_gained.emit("egg", 1)
	Events.stat_added.emit(&"eggs_gathered", 1)
	# Gone at once, but freed only once its sound has played.
	hide()
	($Reach as Area2D).set_deferred(&"monitoring", false)
	_sound.play()
	await _sound.finished
	queue_free()
