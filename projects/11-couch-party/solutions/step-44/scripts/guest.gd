# SPDX-License-Identifier: MIT
class_name Guest
extends CharacterBody2D
## A guest at the party, seen from above: a paper doll that walks in any
## direction and faces the way it last walked, in one of four facings. Only
## its own player's device moves it. Their action button shoves: a short
## dash the way the guest faces that knocks back any guest it runs into,
## then a moment before the next. Guests bump into each other. A guest the
## arena finds on water falls in with a splash and goes under; the arena
## says whether it climbs out. Its character says what the doll wears, and
## its seat's colour is on the doll's tee and hat. Its sounds come from
## where it stands: left of the screen, louder on the left.

## The guest's player pressed Action, and the guest shoved.
signal shoved
## Another guest's shove knocked this one back.
signal knocked
## This guest's shove knocked `other` back.
signal knocked_back(other: Guest)
## The guest fell into water and has gone under. The arena says what comes
## next: climb_out() somewhere, or nothing, and the guest is out.
signal fell_in

## Walking speed, in pixels a second.
const SPEED := 80.0
## The shove's dash: its speed at first, in pixels a second, and how fast it
## slows, in pixels a second each second. It stops after 0.2 s and 30 px.
const SHOVE_SPEED := 300.0
const SHOVE_FRICTION := 1500.0
## How long a shove takes, taking no input: the shove animation, 0.42 s.
const SHOVE_TIME := 0.42
## How long from one shove until the next can start, in seconds.
const SHOVE_COOLDOWN := 0.6
## A knocked guest's speed at first, and how fast it slows: it stops after
## about 0.29 s and 38 px.
const KNOCK_SPEED := 260.0
const KNOCK_FRICTION := 900.0
## How long a knocked guest staggers, taking no input: the hit animation.
const HIT_TIME := 0.34
## How long falling in takes: the fall animation, 0.58 s.
const FALL_TIME := 0.58
## How long climbing out takes: the climb animation, 0.63 s.
const CLIMB_TIME := 0.63
## The frame of carry a guest holds while it stands carrying: the passing
## frame, its feet together.
const CARRY_STILL := 2

## The device this guest's player plays with. All Devices takes them all,
## for one player alone.
@export_enum("All Devices:-1", "Key Set A:16", "Key Set B:17", "Controller 1:0",
		"Controller 2:1", "Controller 3:2", "Controller 4:3") var device := PlayerInput.ALL_DEVICES:
	set(value):
		device = value
		if input != null:
			input.device = value
## Who the guest is: the sheets its doll wears. Empty keeps the doll's own.
@export var character: Character:
	set(value):
		character = value
		if _doll != null:
			_doll.character = value
## The seat's colour, from 0, as SeatColours numbers them.
@export_range(0, 5) var colour := 0:
	set(value):
		colour = value
		if _doll != null:
			_doll.colour = value

## Which way the guest faces: "down", "up", "right" or "left", as the
## animations are named.
var facing := "down"
## True from a fall into water until the guest climbs out: it takes no
## input, nothing knocks it, and it can't fall in again.
var in_water := false
## True while the guest carries something in both hands, as Hot Potato's
## parcel: it walks with carry for walk, and stands holding carry's passing
## frame.
var carrying := false

# How long the shove, the stagger, the fall, the climb or the daze has still
# to run, in seconds. Until then, the guest moves as it was pushed and takes
# no input.
var _busy := 0.0
# The push it moves with while busy, and how fast the push slows.
var _push := Vector2.ZERO
var _friction := 0.0
# True while the busy time is a shove of its own, not a stagger.
var _shoving := false
# How long until the next shove can start.
var _cooldown := 0.0
# The guests this shove has knocked already: each only once.
var _knocked: Array[Guest] = []

## The guest's player's actions, from their device only.
@onready var input: PlayerInput = $PlayerInput
@onready var _doll: Doll = $Doll
@onready var _shove_sound: AudioStreamPlayer2D = $ShoveSound
@onready var _hit_sound: AudioStreamPlayer2D = $HitSound
@onready var _shape: CollisionShape2D = $Shape
@onready var _splash: AnimatedSprite2D = $Splash
@onready var _splash_sound: AudioStreamPlayer2D = $SplashSound
@onready var _stars: AnimatedSprite2D = $Stars


func _ready() -> void:
	input.device = device
	_doll.colour = colour
	if character != null:
		_doll.character = character
	_splash.animation_finished.connect(_splash.hide)


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _busy > 0.0:
		_busy = maxf(_busy - delta, 0.0)
		velocity = _push
		_push = _push.move_toward(Vector2.ZERO, _friction * delta)
		move_and_slide()
		if _shoving:
			_knock_back_others()
		if _busy == 0.0:
			_stars.hide()
			if in_water:
				_go_under()
		return
	_shoving = false
	if in_water:
		return
	if input.is_action_just_pressed(&"action") and _cooldown == 0.0:
		_shove()
		return
	var direction := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_doll.play(("carry_" if carrying else "walk_") + facing)
	elif carrying:
		_doll.hold("carry_" + facing, CARRY_STILL)
	else:
		_doll.play("idle_" + facing)


## Knocks the guest back along a direction, as a shove that hit it: it
## turns to face the shove and staggers, taking no input for a moment.
func knock(direction: Vector2) -> void:
	if in_water:
		return
	_shoving = false
	_busy = HIT_TIME
	_push = direction * KNOCK_SPEED
	_friction = KNOCK_FRICTION
	facing = _facing_for(-direction)
	_doll.play("hit_" + facing)
	_hit_sound.play()
	knocked.emit()


## Falls into water: the guest stops, falls and splashes, then goes under,
## hidden and out of everyone's way, and fell_in is emitted.
func fall_in() -> void:
	in_water = true
	_shoving = false
	_busy = FALL_TIME
	_push = Vector2.ZERO
	_doll.play("fall_down")
	_splash.show()
	_splash.play("splash")
	_splash_sound.play()


## Climbs out of the water at a spot in the arena, facing down, and takes
## no input until the climb is over.
func climb_out(at: Vector2) -> void:
	position = at
	show()
	_shape.set_deferred(&"disabled", false)
	in_water = false
	facing = "down"
	_busy = CLIMB_TIME
	_push = Vector2.ZERO
	_doll.play("climb_down")


## Stuns the guest where it stands: it sways, dazed, with stars going round
## its head, and takes no input for a time in seconds.
func stun(seconds: float) -> void:
	_shoving = false
	_busy = seconds
	_push = Vector2.ZERO
	_doll.play("stunned_down")
	_stars.show()
	_stars.play(&"stars")


## True while the guest takes no input: shoving, knocked back, falling in,
## climbing out or stunned.
func is_busy() -> bool:
	return _busy > 0.0


## Puts something in the guest's hands on its doll's Tool layer, such as
## Fruit Basket's basket, or null to take it away. A guest holding something
## carries.
func hold_tool(frames: SpriteFrames) -> void:
	_doll.tool = frames
	carrying = frames != null


## Plays one of the doll's animations as a pose, from its first frame, even
## if it is playing already, for a minigame whose guests stand still: it
## turns the guest's own physics step off, which would play walk or idle
## over the pose.
func pose(animation: StringName) -> void:
	_doll.play(animation, true)


## Holds one frame of one of the doll's animations as a pose, for a
## minigame whose guests stand still: Tug of War's guests stand braced on
## the rope, and lean back on each pull.
func hold_pose(animation: StringName, frame: int) -> void:
	_doll.hold(animation, frame)


func _shove() -> void:
	_shoving = true
	_busy = SHOVE_TIME
	_cooldown = SHOVE_COOLDOWN
	_push = _facing_direction() * SHOVE_SPEED
	_friction = SHOVE_FRICTION
	_knocked.clear()
	_doll.play("shove_" + facing)
	_shove_sound.play()
	shoved.emit()


# Under the water the guest is hidden, which the camera leaves out, and its
# shape is off, so nobody bumps into it.
func _go_under() -> void:
	hide()
	_shape.set_deferred(&"disabled", true)
	fell_in.emit()


# Every guest the dash ran into this frame is knocked back, the way the
# shove goes, once a shove.
func _knock_back_others() -> void:
	for i in get_slide_collision_count():
		var other := get_slide_collision(i).get_collider() as Guest
		if other != null and not other.in_water and not _knocked.has(other):
			_knocked.append(other)
			other.knock(_facing_direction())
			knocked_back.emit(other)


# The way the guest faces, as a direction.
func _facing_direction() -> Vector2:
	match facing:
		"up":
			return Vector2.UP
		"right":
			return Vector2.RIGHT
		"left":
			return Vector2.LEFT
	return Vector2.DOWN


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
