# SPDX-License-Identifier: MIT
class_name Guest
extends CharacterBody2D
## A guest at the party, seen from above: a paper doll that walks in any
## direction and faces the way it last walked, in one of four facings.

## Walking speed, in pixels a second.
const SPEED := 80.0

## Which way the guest faces: "down", "up", "right" or "left", as the
## animations are named.
var facing := "down"

@onready var _doll: Node2D = $Doll


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer of the doll. Each starts it on the same
# frame, so the layers stay together.
func _play(animation: String) -> void:
	for layer: AnimatedSprite2D in _doll.get_children():
		layer.play(animation)
