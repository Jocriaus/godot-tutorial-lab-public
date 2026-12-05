# SPDX-License-Identifier: MIT
class_name Shot
extends Area2D
## A turret's shot. It flies in a straight line and bursts on the first wall
## or hurtbox it touches.

const EFFECT := preload("res://scenes/effect.tscn")

## Flying speed, in pixels per second.
@export var speed := 90.0
## Seconds before a shot that has hit nothing is removed.
@export var life := 6.0
## The health a hit takes.
@export var damage := 1

## Where the shot is heading, in pixels per second.
var velocity := Vector2.ZERO


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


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
	burst()


# A hurtbox is an area: the shot tells it about the hit.
func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage)
		burst()


## Leaves a spark where the shot is, and removes the shot.
func burst() -> void:
	var spark := EFFECT.instantiate() as Effect
	spark.position = position
	get_parent().add_child(spark)
	spark.start(&"spark")
	queue_free()
