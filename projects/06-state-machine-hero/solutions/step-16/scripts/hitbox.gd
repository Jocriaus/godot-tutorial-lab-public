# SPDX-License-Identifier: MIT
class_name Hitbox
extends Area2D
## The part of a sword or a stick that hurts. While it is switched on
## (Monitoring), it hits each hurtbox that comes into it, once.

## The health a hit takes.
@export var damage := 1
## A heavy hit stuns instead of only hurting.
@export var heavy := false


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage, global_position, heavy)
