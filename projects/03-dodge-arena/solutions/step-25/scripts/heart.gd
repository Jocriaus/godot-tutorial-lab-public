# SPDX-License-Identifier: MIT
extends Area2D
## A heart. It masks the fighter layer, so the only body that can enter it
## is the fighter, who gets one health back.

const EFFECT := preload("res://scenes/effect.tscn")

## The health it gives.
@export var health := 1


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Fighter:
		(body as Fighter).heal(health)
		var sparkle := EFFECT.instantiate() as Effect
		sparkle.position = position
		get_parent().add_child(sparkle)
		sparkle.start(&"sparkle")
		queue_free()
