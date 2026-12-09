# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area2D
## The part of a body that can be hurt. It only reports the hit: what a hit
## does is up to its owner, which connects to the signal.

## Emitted when a hitbox hits this hurtbox: how much it hurts, and where the
## hit came from.
signal hit(damage: int, from: Vector2)


## Called by the hitbox that hits.
func take_hit(damage: int, from: Vector2) -> void:
	hit.emit(damage, from)
