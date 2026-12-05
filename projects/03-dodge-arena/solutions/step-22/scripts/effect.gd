# SPDX-License-Identifier: MIT
class_name Effect
extends AnimatedSprite2D
## A one-off effect: it plays one animation from arena_effects.tres, then
## frees itself.


func _ready() -> void:
	animation_finished.connect(queue_free)


## Plays the animation with this name, such as &"spark".
func start(effect: StringName) -> void:
	play(effect)
