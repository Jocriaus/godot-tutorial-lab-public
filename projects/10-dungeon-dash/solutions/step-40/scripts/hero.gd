# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## Their sword's reach is a Hitbox, and hits reach them through a Hurtbox.
## A blow that lands, either way, brings a hit-stop and a shake, and a hit
## throws them back.
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera. Their PlayerInput says
## what their player presses, on their own device. While two play, a leash
## holds them within `leash` metres of their partner. offer() says what they
## can do where they stand, for their prompt.

## Emitted once the hero has fallen, out of hearts: alone, the run is lost;
## with a partner standing, they lie until helped up. The Down state emits
## it, not this script: the @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.2
## How long a blow that lands holds the game still: a twentieth of a second.
const HIT_STOP := 0.05
## How far the camera shakes, in texels: for a blow the hero lands, and for
## one they take.
const SHAKE_DEALT := 2.0
const SHAKE_TAKEN := 4.0
## How fast a hit throws the hero back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 6.0
const KNOCKBACK_DRAG := 30.0
## How near a hero must stand to help their fallen partner up, in metres,
## and what their prompt says there.
const HELP_REACH := 1.2
const HELP_VERB := "Help up"

## Walking speed, in metres a second.
@export var speed := 3.0
## Whose hero this is: Player 1 or Player 2. Their hearts are that player's.
@export_range(1, 2) var player := 1
## How far the hero may walk from their partner, in metres.
@export var leash := 8.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false
## The way and speed the last hit threw the hero; the Hurt state spends it.
var knockback := Vector3.ZERO
## The other player's hero while two play, or null.
var partner: Hero = null

## What this hero's player presses: their states and anything the hero
## uses ask it, never Input.
@onready var input: PlayerInput = $PlayerInput
@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _sword: Hitbox = $SwordHit
@onready var _grace: Timer = $Grace


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	# The sword's reach turns with the hero, so it is in front of them by the
	# time a swing strikes.
	_sword.rotation.y = atan2(heading().x, heading().z)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	_keep_near_partner(delta)
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var way := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(way)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, or backwards from the frame it is
## on, and returns how long it takes, in seconds.
func show_action(action: String, backwards := false) -> float:
	_doll.start(action, backwards)
	return _doll.length(action)


## Swings the sword's reach: hurts whatever is in front of the hero now. A
## blow that lands holds the game still a moment and shakes the camera.
func strike() -> void:
	if _sword.strike() > 0:
		Feel.hit_stop(HIT_STOP)
		Feel.shake(SHAKE_DEALT)


## Slides the way the last hit threw the hero, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## True while the hero lies fallen, out of hearts.
func is_down() -> bool:
	return _machine.state != null and _machine.state.name == &"Down"


## Helps a fallen hero up, with a heart to go on with. A hero on their feet
## stays as they are.
func revive() -> void:
	if is_down():
		_machine.transition_to(&"Rise")


## True while this hero, on their feet, stands near enough to their fallen
## partner to help them up.
func can_help_partner() -> bool:
	return partner != null and partner.is_down() and not is_down() \
			and global_position.distance_to(partner.global_position) <= HELP_REACH


## What this hero can do where they stand, for their prompt: help their
## fallen partner up, or else what a Reach round them offers, such as
## "Open" by a closed chest. "" for nothing, and always while they are down.
func offer() -> String:
	if is_down():
		return ""
	if can_help_partner():
		return HELP_VERB
	for reach: Reach in get_tree().get_nodes_in_group(&"reaches"):
		if reach.verb != "" and reach.overlaps_body(self):
			return reach.verb
	return ""


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# The leash: of the hero's speed away from their partner, only as much is
# kept as takes them to `leash` metres from them this step, so they stop
# there. Speed round the partner or towards them is kept whole. A hit-stop
# holds time still (delta is 0): nothing moves, so nothing to hold.
func _keep_near_partner(delta: float) -> void:
	if partner == null or delta == 0.0:
		return
	var away := global_position - partner.global_position
	away.y = 0.0
	var out := away.normalized()
	var outward := velocity.dot(out)
	var room := maxf(leash - away.length(), 0.0) / delta
	if outward > room:
		velocity -= out * (outward - room)


# A hit reached the hero's hurtbox. During a dodge, for a moment after the
# last hit, or once fallen, it does nothing; else it takes its half hearts,
# flashes the hero white, holds the game still, shakes the camera and sends
# them reeling away from where it came.
func _on_hit(damage: int, from: Vector3) -> void:
	if invulnerable or not _grace.is_stopped() or _machine.state.name == &"Down":
		return
	Game.add_hearts(-damage, player)
	_grace.start()
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_doll.flash, 1.0, 0.0, FLASH_TIME)
	Feel.hit_stop(HIT_STOP)
	Feel.shake(SHAKE_TAKEN)
	_machine.transition_to(&"Hurt")


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(way: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(way.x, 0.0, way.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * way.x + back * way.y
