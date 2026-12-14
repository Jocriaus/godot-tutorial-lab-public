# SPDX-License-Identifier: MIT
class_name Reach
extends Area3D
## The space round something a hero can use, such as a chest or a locked
## door: a hero inside it who presses interact uses it. It watches the
## heroes' layer only.

## A hero inside pressed interact.
signal used(hero: Node3D)


func _physics_process(_delta: float) -> void:
	if not Input.is_action_just_pressed(&"interact"):
		return
	for body in get_overlapping_bodies():
		if body.is_in_group(&"heroes"):
			used.emit(body)
			return
