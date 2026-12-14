# SPDX-License-Identifier: MIT
class_name Archer
extends Foe
## The bone archer. Its Machine decides what it does: watch the nearest
## hero, back away from one who comes too near, and aim at one it can see,
## its bow glinting before it shoots. Sight, a RayCast3D, says whether a wall
## or a pillar is in the way. What every foe does is in Foe.

const ARROW := preload("res://scenes/arrow.tscn")
## How far in front of the archer an arrow starts, in metres.
const MUZZLE := 0.4

## How fast it backs away, in metres a second.
@export var walk_speed := 2.2
## Nearer than this, in metres, and it backs away.
@export var keep_away := 3.0
## How far it shoots, in metres.
@export var reach := 7.0

## The way it aims, along the ground. Aim sets it; Shoot shoots along it.
var aim_way := Vector3.BACK

@onready var _doll: Doll = $Doll
@onready var _sight: RayCast3D = $Sight
@onready var _glint: AnimatedSprite3D = $Glint


## True if nothing of the world stands between the archer's eye and `hero`:
## Sight is pointed at them, at the eye's height, and asked at once.
func can_see(hero: Node3D) -> bool:
	var chest := hero.global_position + Vector3.UP * _sight.position.y
	_sight.target_position = _sight.to_local(chest)
	_sight.force_raycast_update()
	return not _sight.is_colliding()


## Turns towards `hero` and aims there.
func aim_at(hero: Node3D) -> void:
	aim_way = way_to(hero)
	face(aim_way)


## Where an arrow starts and the bow glints, from the archer's feet: at the
## eye's height, a little along the aim.
func muzzle() -> Vector3:
	return Vector3.UP * _sight.position.y + aim_way * MUZZLE


## Shows the glint at the bow: the warning that a shot is coming.
func glint() -> void:
	_glint.position = muzzle()
	_glint.show()
	_glint.play(&"glint")


func hide_glint() -> void:
	_glint.hide()


## Shoots an arrow along `aim_way`. It flies in the archer's parent, the
## room, so it flies on when the archer moves or falls.
func loose() -> void:
	var arrow := ARROW.instantiate() as Arrow
	arrow.launch(position + muzzle(), aim_way)
	add_sibling(arrow)


func face(way: Vector3) -> void:
	if way.length_squared() > 0.0:
		_doll.heading = way


func flash(amount: float) -> void:
	_doll.flash(amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)
