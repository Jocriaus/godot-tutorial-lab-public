# SPDX-License-Identifier: MIT
class_name VillagerLeaf
extends BTNode
## A leaf of a villager's brain, a condition or an action, that knows the
## villager: its owner, the root of villager.tscn.

@onready var villager := owner as Villager
