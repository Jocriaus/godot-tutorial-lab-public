# SPDX-License-Identifier: MIT
class_name Reach
extends Area3D
## The space round something a hero can use, such as a chest or a locked
## door: a hero inside it who presses interact, on their own device, uses
## it. It watches the heroes' layer only. Its verb, what using it does, is
## what a hero inside is offered on their prompt. Every Reach is in the
## group "reaches", so a hero can find the ones round them.

## A hero inside pressed interact.
signal used(hero: Node3D)

## What a hero does with it, such as "Open", shown on their prompt; empty
## while there is nothing to do, such as at an open chest.
@export var verb := ""


func _ready() -> void:
	add_to_group(&"reaches")


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		var hero := body as Hero
		if hero != null and hero.input.is_action_just_pressed(&"interact"):
			used.emit(hero)
			return
