# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that two state machines drive. Machine says what the
## hero is doing, one state at a time; Invincibility, beside it, says only
## whether hits can hurt. This script keeps what the states share: running,
## falling, facing, sounds and hits, and it shows each state's animation.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
## How long hits can't hurt after coming back from a fall, in seconds.
const RESPAWN_INVINCIBLE_TIME := 1.5
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0

@onready var _doll: Doll = $Doll
# The AnimationTree's state machine: what it plays, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine
@onready var _invincibility: StateMachine = $Invincibility
@onready var _invincible: InvincibleState = $Invincibility/Invincible


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	# Each machine runs its current state; then the hero moves.
	_machine.physics_update(delta)
	_invincibility.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Asks for `seconds` in which hits can't hurt; a longer time than what is
## left makes it last longer.
func make_invincible(seconds: float) -> void:
	_invincible.ask(seconds)


func is_invincible() -> bool:
	return _invincibility.state == _invincible


## Brings the hero back to `at` after a fall out of the forest: a heart
## lighter, with a moment in which hits can't hurt.
func respawn(at: Vector2) -> void:
	if _machine.state.name == &"Dead":
		return
	position = at
	velocity = Vector2.ZERO
	Game.set_health(Game.health() - 1)
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	else:
		make_invincible(RESPAWN_INVINCIBLE_TIME)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if _machine.state.name == &"Dead" or is_invincible():
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	elif heavy:
		_machine.transition_to(&"Stun")
	else:
		_machine.transition_to(&"Hurt")


# The code decides and the tree only shows: each state names its animation,
# and the hero sends the tree there.
func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
	var state := _machine.state as HeroState
	if state.cuts_in:
		_playback.start(state.animation)
	else:
		_playback.travel(state.animation)
