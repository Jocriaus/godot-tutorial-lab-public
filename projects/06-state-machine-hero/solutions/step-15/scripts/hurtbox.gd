# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area2D
## The part of a body that can be hurt. It only reports the hit: what a hit
## does is up to its owner, which connects to the signal.

## Emitted when a hitbox hits this hurtbox: how much it hurts, where the hit
## came from, and whether it is a heavy hit.
signal hit(damage: int, from: Vector2, heavy: bool)


## Called by the hitbox that hits.
func take_hit(damage: int, from: Vector2, heavy := false) -> void:
	hit.emit(damage, from, heavy)
