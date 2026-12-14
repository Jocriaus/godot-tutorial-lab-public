# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area3D
## Where a body can be hurt. A Hitbox's strike calls take_hit(); the body
## listens to `hit` and decides what the hit does to it.

## Emitted for every hit, with its damage in half hearts and where it came
## from.
signal hit(damage: int, from: Vector3)


func take_hit(damage: int, from: Vector3) -> void:
	hit.emit(damage, from)
