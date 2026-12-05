# SPDX-License-Identifier: MIT
class_name Turret
extends StaticBody2D
## A turret. Its head follows the fighter, and each time its timer runs out
## it fires a shot at them.

const SHOT := preload("res://scenes/shot.tscn")
## How far from the turret's middle a shot starts, in pixels.
const MUZZLE_DISTANCE := 8.0

# The way the head points.
var _aim := Vector2.DOWN

@onready var _head: AnimatedSprite2D = $Head
@onready var _flash: AnimatedSprite2D = $Flash
@onready var _muzzle: Marker2D = $Muzzle
@onready var _fire_timer: Timer = $FireTimer
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound


func _ready() -> void:
	_fire_timer.timeout.connect(fire)
	_flash.animation_finished.connect(_flash.hide)


func _physics_process(_delta: float) -> void:
	# The fighter is found by their group, not by a path into the arena.
	var fighter := get_tree().get_first_node_in_group(&"fighter") as Node2D
	if fighter != null:
		aim_at(fighter.global_position)


## Turns the head towards a point.
func aim_at(point: Vector2) -> void:
	_aim = global_position.direction_to(point)
	# Eight head frames, east first and then clockwise: one every 45 degrees.
	_head.frame = posmod(roundi(_aim.angle() / (TAU / 8.0)), 8)
	_muzzle.position = _aim * MUZZLE_DISTANCE


## Fires one shot the way the head points.
func fire() -> void:
	var shots := get_tree().get_first_node_in_group(&"shots")
	if shots == null:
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
