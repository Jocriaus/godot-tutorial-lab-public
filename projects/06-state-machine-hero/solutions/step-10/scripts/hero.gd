# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero as a state machine. It is in exactly one state at a time; each
## state's function says what the hero does in it and when it changes to
## another, and change_state() runs the code for leaving one state and
## entering the next.

enum State { IDLE, RUN, JUMP, FALL, ATTACK }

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
## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1
## How long a swing lasts, in seconds: the attack animation's length.
const SWING_TIME := 0.35

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## The state the hero is in.
var state := State.IDLE

# FALL's: the time left to jump after running off a ledge, and the time left
# on a jump pressed just before landing.
var _coyote := 0.0
var _jump_buffer := 0.0
# ATTACK's: the time left in the swing.
var _swing := 0.0

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator
@onready var _label: Label = $StateLabel


func _ready() -> void:
	change_state(State.IDLE)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	match state:
		State.IDLE:
			_idle(delta)
		State.RUN:
			_run(delta)
		State.JUMP:
			_jump(delta)
		State.FALL:
			_fall(delta)
		State.ATTACK:
			_attack(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Leaves the state the hero is in and enters another.
func change_state(new_state: State) -> void:
	var old_state := state
	# Leaving: FALL's timers end with it.
	if old_state == State.FALL:
		_coyote = 0.0
		_jump_buffer = 0.0
	state = new_state
	_label.text = State.keys()[state]
	# Entering: each state starts its animation and anything it needs.
	match state:
		State.IDLE:
			_animator.play(&"idle")
		State.RUN:
			_animator.play(&"run")
		State.JUMP:
			velocity.y = -JUMP_SPEED
			_animator.play(&"jump")
		State.FALL:
			# Running off a ledge leaves a moment to jump; jumping doesn't.
			if old_state == State.IDLE or old_state == State.RUN:
				_coyote = COYOTE_TIME
			_animator.play(&"fall")
		State.ATTACK:
			_swing = SWING_TIME
			_animator.play(&"attack")


func _idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	if not is_on_floor():
		change_state(State.FALL)
	elif Input.is_action_just_pressed(&"jump"):
		change_state(State.JUMP)
	elif Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif _direction() != 0.0:
		change_state(State.RUN)


func _run(delta: float) -> void:
	_steer(delta)
	if not is_on_floor():
		change_state(State.FALL)
	elif Input.is_action_just_pressed(&"jump"):
		change_state(State.JUMP)
	elif Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif _direction() == 0.0:
		change_state(State.IDLE)


func _jump(delta: float) -> void:
	_steer(delta)
	velocity.y += GRAVITY * delta
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)
	if Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif velocity.y >= 0.0:
		change_state(State.FALL)


func _fall(delta: float) -> void:
	_steer(delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_coyote -= delta
	_jump_buffer -= delta
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			change_state(State.JUMP)
			return
		_jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif is_on_floor():
		if _jump_buffer > 0.0:
			change_state(State.JUMP)
		elif _direction() != 0.0:
			change_state(State.RUN)
		else:
			change_state(State.IDLE)


func _attack(delta: float) -> void:
	# Feet planted on the ground; in the air, the hero keeps falling. The
	# swing never reads the stick, so the hero can't turn round in it.
	if is_on_floor():
		velocity.x = 0.0
	else:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_swing -= delta
	if _swing > 0.0:
		return
	if not is_on_floor():
		change_state(State.FALL)
	elif _direction() != 0.0:
		change_state(State.RUN)
	else:
		change_state(State.IDLE)


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func _direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func _steer(delta: float) -> void:
	var direction := _direction()
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
