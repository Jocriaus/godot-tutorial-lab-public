# SPDX-License-Identifier: MIT
class_name Arrow
extends Area3D
## An arrow: it flies straight along the ground until it meets a hero's
## hurtbox, which it hurts, or a wall, and then it is gone. Its Collision Mask
## is the world and the heroes' hurtboxes, so it passes over foes.

## How fast it flies, in metres a second.
const SPEED := 7.0
## How long it may fly before it is gone anyway, in seconds.
const LIFETIME := 3.0
## The camera looks down at 30°, so a step towards it shows on screen at
## half its length: sin 30°.
const SQUASH := 0.5

## How many half hearts it takes.
@export var damage := 1

var _way := Vector3.RIGHT
var _flown := 0.0


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += _way * SPEED * delta
	_flown += delta
	if _flown >= LIFETIME:
		queue_free()


## Sets the arrow off from `from`, in its parent's space, flying along the
## ground the way `way` points. Call it before adding the arrow to the tree.
func launch(from: Vector3, way: Vector3) -> void:
	position = from
	_way = Vector3(way.x, 0.0, way.z).normalized()
	($Picture as Sprite3D).frame = frame_for(_way)


## The sheet's frame for an arrow flying `way`: frame 0 points right, and
## each next frame an eighth of a turn further round, clockwise on screen.
## The angle is measured as the screen shows it, depth squashed.
static func frame_for(way: Vector3) -> int:
	var angle := atan2(way.z * SQUASH, way.x)
	return posmod(roundi(angle / (PI / 4.0)), 8)


func _on_area_entered(area: Area3D) -> void:
	var hurtbox := area as Hurtbox
	if hurtbox != null:
		hurtbox.take_hit(damage, global_position)
		queue_free()


func _on_body_entered(_body: Node3D) -> void:
	queue_free()
