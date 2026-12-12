# SPDX-License-Identifier: MIT
class_name Thornback
extends CharacterBody2D
## A forest beast that patrols, notices the hero and charges. Its states are
## nodes under Machine, run by the same StateMachine and State classes as
## the hero's. This script holds what they share: moving, turning, what it
## sees and feels, and what a hit does.

## Emitted once, when the third hit beats it.
@warning_ignore("unused_signal")
signal beaten

const GRAVITY := 700.0
const MAX_HEALTH := 3
const CLANK_SOUND := preload("res://assets/audio/sfx_guard.wav")

## Which way it faces at the start: 1 right, -1 left.
@export_enum("Left:-1", "Right:1") var facing := -1

var health := MAX_HEALTH
## 1 when the last hit came from the left, -1 from the right.
var knock_direction := 1.0

@onready var _machine: StateMachine = $Machine
@onready var _flip: Node2D = $Flip
@onready var _sprite: AnimatedSprite2D = $Flip/Sprite
@onready var _sight: RayCast2D = $Flip/Sight
@onready var _ledge: RayCast2D = $Flip/Ledge
@onready var _horns: Area2D = $Flip/Horns
@onready var _effect: AnimatedSprite2D = $Effect
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_flip.scale.x = facing
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_effect.animation_finished.connect(_effect.hide)


func _physics_process(delta: float) -> void:
	# The machine runs the current state; then the body moves.
	_machine.physics_update(delta)
	velocity.y += GRAVITY * delta
	move_and_slide()


## Walks the way it faces at `speed` pixels per second; 0 stands still.
func walk(speed: float) -> void:
	velocity.x = facing * speed


## Turns round. Everything under Flip, the eyes and horns too, turns with it.
func turn() -> void:
	facing = -facing
	_flip.scale.x = facing


## The hero is in front, in sight, with no wall between.
func sees_hero() -> bool:
	return _sight.is_colliding() and _sight.get_collider() is Hero


## The ground ends just ahead.
func at_ledge() -> bool:
	return is_on_floor() and not _ledge.is_colliding()


## It has run into something solid ahead.
func at_wall() -> bool:
	return is_on_wall() and signf(get_wall_normal().x) == -facing


func play(animation: StringName) -> void:
	_sprite.play(animation)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## Switches the horns' hitbox on for a charge, off after it.
func horns(on: bool) -> void:
	_horns.set_deferred(&"monitoring", on)


## Shows one of forest_effects' animations over its back: a looping one,
## such as stars, until hide_effect(); any other once.
func show_effect(animation: StringName) -> void:
	_effect.show()
	_effect.play(animation)


func hide_effect() -> void:
	_effect.hide()


func _on_hurtbox_hit(damage: int, from: Vector2, _heavy: bool) -> void:
	if _machine.state.name == &"Dead":
		return
	# The state decides, as the hero's Guard does: the thorns turn the sword
	# aside in every state but Dazed.
	if (_machine.state as ThornbackState).block(from):
		play_sound(CLANK_SOUND)
		show_effect(&"clank")
		return
	health -= damage
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	_machine.transition_to(&"Dead" if health <= 0 else &"Hurt")
