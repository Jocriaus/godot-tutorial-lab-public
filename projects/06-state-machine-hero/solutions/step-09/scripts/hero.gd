# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero, now with a sword swing, kept track of with two true-or-false
## flags. This version is wrong on purpose: play it and find its three bugs.
## The next step replaces it.

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a log three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the hero falls.
const MAX_FALL := 360.0

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## True from pressing attack until the swing's animation ends.
var is_attacking := false
## True from a jump until the hero lands again.
var is_jumping := false

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator


func _ready() -> void:
	_animator.animation_finished.connect(_on_animator_animation_finished)


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")

	if Input.is_action_just_pressed(&"attack") and not is_attacking:
		is_attacking = true
		_animator.play(&"attack")

	if is_attacking:
		# Stand still while the sword swings.
		velocity = Vector2.ZERO
	else:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
		if not is_on_floor():
			velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		# Letting go of jump early cuts the rise short.
		if velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
			velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)

	if is_on_floor() and Input.is_action_just_pressed(&"jump"):
		velocity.y = -JUMP_SPEED
		is_jumping = true
		_animator.play(&"jump")

	move_and_slide()
	if is_on_floor():
		is_jumping = false

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing
	# The swing plays to its end before anything else plays.
	if not is_attacking:
		_animator.play(_animation())


## The animation for what the hero is doing: rising or falling in the air,
## running or standing on the ground.
func _animation() -> StringName:
	if is_jumping:
		return &"jump" if velocity.y < 0.0 else &"fall"
	if not is_on_floor():
		return &"fall"
	if velocity.x != 0.0:
		return &"run"
	return &"idle"


func _on_animator_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"attack":
		is_attacking = false
