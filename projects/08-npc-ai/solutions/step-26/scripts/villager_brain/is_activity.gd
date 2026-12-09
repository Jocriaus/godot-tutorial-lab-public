# SPDX-License-Identifier: MIT
class_name IsActivity
extends VillagerLeaf
## A condition: SUCCESS when the villager's schedule entry is one of
## `activities`.

@export var activities := PackedStringArray()


func tick(_delta: float) -> Status:
	return Status.SUCCESS if villager.entry.activity in activities else Status.FAILURE
