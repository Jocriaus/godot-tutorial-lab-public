# SPDX-License-Identifier: MIT
class_name Blob
extends CharacterBody3D
## The mire blob, the first foe. Its Machine decides what it does: wander
## near home, chase the nearest hero along the navigation mesh, lunge when
## near, and flinch when hit, thrown back, or burst on its last hit. Its Bite
## is a Hitbox that reaches the heroes' hurtboxes; the sword reaches its
## Hurtbox.

## Emitted when the blob bursts, just before it is gone. Its Hurt state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")
## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.15
## How fast a hit throws the blob back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 8.0
const KNOCKBACK_DRAG := 30.0

## Hits it takes to burst.
@export var health := 3
## Speeds, in metres a second: hopping about, and after a hero.
@export var wander_speed := 0.8
@export var chase_speed := 2.0
## How near a hero must come for the blob to give chase, and how far away
## they must get for it to give up, in metres.
@export var sight := 4.0
@export var give_up := 6.0
## How near it must be to lunge, in metres.
@export var lunge_range := 1.6

## Where it wanders about: where it started.
var home := Vector3.ZERO
## The way and speed the last hit threw the blob; the Hurt state spends it.
var knockback := Vector3.ZERO

@onready var agent: NavigationAgent3D = $Agent
@onready var _picture: AnimatedSprite3D = $Picture
@onready var _material := ShaderMaterial.new()
@onready var _machine: StateMachine = $Machine
@onready var _bite: Hitbox = $Bite
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	home = global_position
	# The flash shader, as on the hero's doll: a material of its own, which
	# _process() hands the frame's sheet.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))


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


## Hops towards `point` along the navigation mesh at `speed`. Returns true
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


## Turns left or right: the sheet's blob looks right, so left is flipped.
func face(way: Vector3) -> void:
	if absf(way.x) > 0.01:
		_picture.flip_h = way.x < 0.0


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	_picture.play(action)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(action):
		total += frames.get_frame_duration(action, i)
	return total / frames.get_animation_speed(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()


## Slides the way the last hit threw the blob, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the blob.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


# A hit reached the blob's hurtbox: it loses health, flashes and flinches,
# thrown away from where the hit came, or bursts. A blob already bursting
# takes no more.
func _on_hit(damage: int, from: Vector3) -> void:
	if health <= 0:
		return
	health -= damage
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")


func _flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)
