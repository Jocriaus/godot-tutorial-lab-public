# SPDX-License-Identifier: MIT
class_name Shockwave
extends Hitbox
## A shockwave from the Warden's slam. It runs along the floor, away from
## the Warden, and hurts each hero it reaches, once, as their hurtbox enters
## it; a hero dodging is not hurt. Then it dies away.

## How fast it runs, in metres a second, and for how long, in seconds: it
## reaches 4 m.
const SPEED := 5.0
const LIFE := 0.8

## The way it runs along the ground, one metre long.
var direction := Vector3.BACK

var _age := 0.0


func _ready() -> void:
	# Its box lies across the way it runs.
	rotation.y = atan2(direction.x, direction.z)
	area_entered.connect(_on_area_entered)
	($Picture as AnimatedSprite3D).play(&"shockwave")


func _physics_process(delta: float) -> void:
	position += direction * SPEED * delta
	_age += delta
	if _age >= LIFE:
		queue_free()


func _on_area_entered(area: Area3D) -> void:
	var hurtbox := area as Hurtbox
	if hurtbox != null:
		hurtbox.take_hit(damage, global_position)
