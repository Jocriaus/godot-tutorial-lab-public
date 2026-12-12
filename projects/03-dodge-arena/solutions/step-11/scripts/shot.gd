# SPDX-License-Identifier: MIT
class_name Shot
extends Area2D
## A turret's shot. It flies in a straight line and bursts on the first wall
## it touches.

const EFFECT := preload("res://scenes/effect.tscn")

## Flying speed, in pixels per second.
@export var speed := 90.0
## Seconds before a shot that has hit nothing is removed.
@export var life := 6.0

## Where the shot is heading, in pixels per second.
var velocity := Vector2.ZERO


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Sends the shot off in a direction.
func launch(direction: Vector2) -> void:
	velocity = direction.normalized() * speed


func _physics_process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


# Walls, pillars and crates are bodies on the walls layer.
func _on_body_entered(_body: Node2D) -> void:
	# Touching two things in one frame sends two signals: only the first
	# counts, and the shot is already on its way out for the second.
	if is_queued_for_deletion():
		return
	burst()


## Leaves a spark where the shot is, and removes the shot.
func burst() -> void:
	var spark := EFFECT.instantiate() as Effect
	spark.position = position
	get_parent().add_child(spark)
	spark.start(&"spark")
	queue_free()
