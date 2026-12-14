# SPDX-License-Identifier: MIT
class_name Foe
extends CharacterBody3D
## What every foe shares: health, a Machine of states, a Hurtbox that takes
## hits and a Hurt state they send it to, knockback, a Voice, and finding
## heroes and walking to them along the navigation mesh with its Agent. Each
## kind of foe extends this with its own picture and its own moves.

## Emitted when the foe falls to its last hit, just before it is gone. Its
## Hurt state emits it, not this script: the @warning_ignore tells the
## editor that is meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.15
## How fast a hit throws a foe back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 8.0
const KNOCKBACK_DRAG := 30.0

## Hits it takes to fall.
@export var health := 3

## The way and speed the last hit threw the foe; its Hurt state spends it.
var knockback := Vector3.ZERO

@onready var agent: NavigationAgent3D = $Agent
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The nearest hero, or null if there is none.
func nearest_hero() -> Node3D:
	var nearest: Node3D = null
	for hero: Node3D in get_tree().get_nodes_in_group(&"heroes"):
		if nearest == null or distance_to(hero) < distance_to(nearest):
			nearest = hero
	return nearest


## How far away `other` is along the ground, in metres.
func distance_to(other: Node3D) -> float:
	var gap := other.global_position - global_position
	return Vector2(gap.x, gap.z).length()


## The way to `other` along the ground, one metre long.
func way_to(other: Node3D) -> Vector3:
	var gap := other.global_position - global_position
	return Vector3(gap.x, 0.0, gap.z).normalized()


## Walks towards `point` along the navigation mesh at `speed`. Returns true
## once it is there, or as near as the mesh lets it go.
func go_to(point: Vector3, speed: float) -> bool:
	agent.target_position = point
	if agent.is_navigation_finished():
		stop()
		return true
	var way := agent.get_next_path_position() - global_position
	way.y = 0.0
	walk(way.normalized(), speed)
	return false


## Moves the way `direction` points at `speed`, facing it.
func walk(direction: Vector3, speed: float) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	face(direction)


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns the foe's picture to face a way along the ground. Each kind of foe
## does it its own way.
func face(_way: Vector3) -> void:
	pass


## Turns the foe's picture towards white: 0 as it is, 1 all white. Each kind
## of foe does it its own way.
func flash(_amount: float) -> void:
	pass


## Slides the way the last hit threw the foe, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the foe.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


# A hit reached the foe's hurtbox: it loses health, flashes, and goes to its
# Hurt state, thrown away from where the hit came. A foe already falling
# takes no more.
func _on_hit(damage: int, from: Vector3) -> void:
	if health <= 0:
		return
	health -= damage
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")
