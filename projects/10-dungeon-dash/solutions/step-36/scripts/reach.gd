# SPDX-License-Identifier: MIT
class_name Reach
extends Area3D
## The space round something a hero can use, such as a chest or a locked
## door: a hero inside it who presses interact, on their own device, uses
## it. It watches the heroes' layer only.

## A hero inside pressed interact.
signal used(hero: Node3D)


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		var hero := body as Hero
		if hero != null and hero.input.is_action_just_pressed(&"interact"):
			used.emit(hero)
			return
