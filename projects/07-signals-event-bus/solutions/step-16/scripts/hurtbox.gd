# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area2D
## The part of something that a sword can hit. It only reports the hit: what
## a hit does is up to its owner, which connects to the signal.

## Emitted when something hits this hurtbox.
signal hit(damage: int)


## Called by whatever hits this hurtbox, such as the adventurer's sword.
func take_hit(damage: int) -> void:
	hit.emit(damage)
