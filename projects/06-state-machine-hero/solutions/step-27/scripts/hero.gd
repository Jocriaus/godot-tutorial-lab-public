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
## An afterimage's colour, and how long it takes to fade away, in seconds.
const AFTERIMAGE_TINT := Color(0.55, 0.8, 1.0, 0.6)
const AFTERIMAGE_FADE := 0.25
## The physics layer of the logs the hero can drop through, and how long
## they are ignored after a drop, in seconds: long enough to fall clear.
const PLATFORM_LAYER := 6
const DROP_TIME := 0.25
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


## Takes the hero out of the player's hands while a level walks them in or
## out: the machines stop, and the doll faces right, the way the forest
## runs, playing `animation_name` wherever the level moves it. release()
## gives the hero back.
func hold(animation_name: StringName) -> void:
	set_physics_process(false)
	velocity = Vector2.ZERO
	facing = 1
	_doll.scale.x = facing
	_playback.start(animation_name)


## Gives the hero back to the player after hold(), showing their state's
## animation again.
func release() -> void:
	set_physics_process(true)
	_playback.start((_machine.state as HeroState).animation)


## Whether the hero stands on a log they can drop through: without the
## platforms layer, would they fall?
func on_platform() -> bool:
	if not is_on_floor():
		return false
	set_collision_mask_value(PLATFORM_LAYER, false)
	var held := test_move(global_transform, Vector2(0.0, 1.0))
	set_collision_mask_value(PLATFORM_LAYER, true)
	return not held


## Drops through the log underfoot: the hero stops seeing the platforms
## layer, falls, and sees it again a moment later.
func drop_through() -> void:
	set_collision_mask_value(PLATFORM_LAYER, false)
	# A timer that runs in physics frames and stops while the game is paused.
	var timer := get_tree().create_timer(DROP_TIME, false, true)
	timer.timeout.connect(set_collision_mask_value.bind(PLATFORM_LAYER, true))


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


## The frame of `animation_name` on show, counting from 0: the column of
## the doll's sheet. -1 while the tree plays any other animation.
func frame_of(animation_name: StringName) -> int:
	if _playback.get_current_node() != animation_name:
		return -1
	return _doll.cell.x


## Leaves a tinted copy of the doll where it is now, behind the hero; the
## copy fades away and is freed.
func leave_afterimage() -> void:
	var copy := _doll.duplicate() as Doll
	# Only the pictures: not the sword's hitbox. The copy shows even if the
	# doll is blinking.
	copy.get_node("SwordHitbox").free()
	copy.visible = true
	copy.modulate = AFTERIMAGE_TINT
	get_parent().add_child(copy)
	get_parent().move_child(copy, get_index())
	copy.global_position = _doll.global_position
	var tween := copy.create_tween()
	tween.tween_property(copy, "modulate:a", 0.0, AFTERIMAGE_FADE)
	tween.tween_callback(copy.queue_free)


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
	# The state may stop the hit: Guard does, from the front.
	if (_machine.state as HeroState).block(from):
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
