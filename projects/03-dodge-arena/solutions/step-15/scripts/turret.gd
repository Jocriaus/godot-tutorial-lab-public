# SPDX-License-Identifier: MIT
class_name Turret
extends StaticBody2D
## A turret. Its head follows the fighter, and each time its timer runs out
## it fires a shot at them, if a shot would get there. Knocked-back shots
## that reach its hurtbox damage it, and after enough of them it blows up and
## leaves a wreck.

## Emitted once, when the turret is destroyed.
signal destroyed

const SHOT := preload("res://scenes/shot.tscn")
const EFFECT := preload("res://scenes/effect.tscn")
## How far from the turret's middle a shot starts, in pixels.
const MUZZLE_DISTANCE := 8.0
## The base's frames in its "base" animation.
const BASE_INTACT := 0
const BASE_CRACKED := 1
const BASE_WRECK := 2

## The hits it takes to destroy the turret.
@export var hits := 3

# The way the head points.
var _aim := Vector2.DOWN
# Hits left before the turret is destroyed.
var _hits_left := 0

@onready var _base: AnimatedSprite2D = $Base
@onready var _head: AnimatedSprite2D = $Head
@onready var _flash: AnimatedSprite2D = $Flash
@onready var _muzzle: Marker2D = $Muzzle
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sight: RayCast2D = $Sight
@onready var _fit: ShapeCast2D = $Fit
@onready var _fire_timer: Timer = $FireTimer
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _down_sound: AudioStreamPlayer = $DownSound


func _ready() -> void:
	_hits_left = hits
	_fire_timer.timeout.connect(_on_fire_timer_timeout)
	_flash.animation_finished.connect(_flash.hide)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(_delta: float) -> void:
	if is_destroyed():
		return
	# The fighter is found by their group, not by a path into the arena.
	var fighter := get_tree().get_first_node_in_group(&"fighter") as Node2D
	if fighter != null:
		aim_at(fighter.global_position)


## True once the turret has blown up.
func is_destroyed() -> bool:
	return _hits_left <= 0


## Turns the head towards a point.
func aim_at(point: Vector2) -> void:
	_aim = global_position.direction_to(point)
	# Eight head frames, east first and then clockwise: one every 45 degrees.
	_head.frame = posmod(roundi(_aim.angle() / (TAU / 8.0)), 8)
	_muzzle.position = _aim * MUZZLE_DISTANCE
	# Both casts reach from the turret to the point.
	_sight.target_position = to_local(point)
	_fit.target_position = to_local(point)


## True if no wall is on the straight line to the point the turret aims at.
## A line has no width, so this alone would let a shot clip a corner.
func can_see() -> bool:
	_sight.force_raycast_update()
	return not _sight.is_colliding()


## True if a shot, a circle 6 pixels across, would reach the point the
## turret aims at without touching a wall.
func shot_fits() -> bool:
	_fit.force_shapecast_update()
	return not _fit.is_colliding()


func _on_fire_timer_timeout() -> void:
	if shot_fits():
		fire()


## Fires one shot the way the head points.
func fire() -> void:
	var shots := get_tree().get_first_node_in_group(&"shots")
	if shots == null or is_destroyed():
		return
	var shot := SHOT.instantiate() as Shot
	shots.add_child(shot)
	shot.global_position = _muzzle.global_position
	shot.launch(_aim)
	# The flash is drawn at the barrel's tip, 11 pixels above the ground.
	_flash.position = Vector2(_aim.x * 11.0, _aim.y * 9.0 - 11.0)
	_flash.show()
	_flash.play(&"flash")
	_shoot_sound.play()


func _on_hurtbox_hit(damage: int) -> void:
	if is_destroyed():
		return
	_hits_left -= damage
	if _hits_left > 0:
		_base.frame = BASE_CRACKED
		_hit_sound.play()
	else:
		_blow_up()


# Leaves a wreck that nothing collides with.
func _blow_up() -> void:
	_fire_timer.stop()
	_base.frame = BASE_WRECK
	_head.hide()
	_flash.hide()
	# Shapes can't be switched off in the middle of a physics step.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	var blast := EFFECT.instantiate() as Effect
	blast.position = position
	get_parent().add_child(blast)
	blast.start(&"explosion")
	_down_sound.play()
	destroyed.emit()
