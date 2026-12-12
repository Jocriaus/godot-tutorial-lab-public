# SPDX-License-Identifier: MIT
class_name Shot
extends Area2D
## A turret's shot. It flies in a straight line and bursts on the first wall
## or hurtbox it touches. Knocked back by the fighter's swing, it changes
## sides: it stops looking for the fighter and looks for turrets.

const EFFECT := preload("res://scenes/effect.tscn")

## Flying speed, in pixels per second.
@export var speed := 90.0
## Seconds before a shot that has hit nothing is removed.
@export var life := 6.0
## The health a hit takes.
@export var damage := 1
## How much faster a knocked-back shot flies.
@export var knock_back_boost := 1.6

## Where the shot is heading, in pixels per second.
var velocity := Vector2.ZERO

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


## Sends the shot off in a direction.
func launch(direction: Vector2) -> void:
	velocity = direction.normalized() * speed


## Sends the shot the given way, faster, and moves it from the enemy's side
## to the player's: off layer 7 (enemy_shot) and on to 8 (player_shot); its
## mask drops 5 (player_hurt) and takes 6 (enemy_hurt).
func knock_back(direction: Vector2) -> void:
	velocity = direction.normalized() * speed * knock_back_boost
	set_collision_layer_value(7, false)
	set_collision_layer_value(8, true)
	set_collision_mask_value(5, false)
	set_collision_mask_value(6, true)
	_sprite.play(&"player")


func _physics_process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


# Walls, pillars and crates are bodies on the walls layer. A crate takes
# the hit.
func _on_body_entered(body: Node2D) -> void:
	# Touching two things in one frame sends two signals: only the first
	# counts, and the shot is already on its way out for the second.
	if is_queued_for_deletion():
		return
	if body is Breakable:
		(body as Breakable).take_hit(damage)
	burst()


# A hurtbox is an area: the shot tells it about the hit.
func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion():
		return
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
