# SPDX-License-Identifier: MIT
class_name FallingLog
extends AnimatableBody2D
## A log that gives way. The hero lands on it, it shakes, it drops, and a
## while later it grows back where it was. Five states and no input: the
## whole machine is an enum and a match in this one script.

enum LogState { STILL, SHAKING, FALLING, GONE, BACK }

## How long the log shakes before it drops, in seconds.
const SHAKE_TIME := 0.5
## How far it falls before it is gone, in pixels.
const FALL_DEPTH := 200.0
const GRAVITY := 700.0
## How long it stays gone, and how long it takes to grow back.
const GONE_TIME := 2.0
const BACK_TIME := 0.3
const CREAK_SOUND := preload("res://assets/audio/sfx_log_creak.wav")
const FALL_SOUND := preload("res://assets/audio/sfx_log_fall.wav")
## How long each state may last, in seconds, for the record: Still may last
## for ever, and a fall of FALL_DEPTH takes about 0.75 s.
const LIMITS := {
	LogState.SHAKING: SHAKE_TIME,
	LogState.FALLING: 1.0,
	LogState.GONE: GONE_TIME,
	LogState.BACK: BACK_TIME,
}

var state := LogState.STILL
var time_in_state := 0.0
## Each state's longest stay, for the bot.
var record := StateRecord.new("")

# Where it grows back.
var _start := Vector2.ZERO
var _fall_speed := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _top: Area2D = $Top
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_start = position
	add_to_group(&"recorded")
	record.title = name


## The state's name, as "Shaking".
func state_name() -> StringName:
	return StringName(String(LogState.keys()[state]).capitalize())


func _physics_process(delta: float) -> void:
	time_in_state += delta
	record.note(state_name(), time_in_state, LIMITS.get(state, 0.0))
	match state:
		LogState.STILL:
			if _hero_on_top():
				_change(LogState.SHAKING)
		LogState.SHAKING:
			if time_in_state >= SHAKE_TIME:
				_change(LogState.FALLING)
		LogState.FALLING:
			_fall_speed += GRAVITY * delta
			position.y += _fall_speed * delta
			if position.y - _start.y >= FALL_DEPTH:
				_change(LogState.GONE)
		LogState.GONE:
			if time_in_state >= GONE_TIME:
				_change(LogState.BACK)
		LogState.BACK:
			if time_in_state >= BACK_TIME:
				_change(LogState.STILL)


# Leaves the state it is in and sets up the next one: everything that
# happens once, on the way in, is here.
func _change(next: LogState) -> void:
	state = next
	time_in_state = 0.0
	match next:
		LogState.STILL:
			_shape.set_deferred(&"disabled", false)
			_sprite.play(&"still")
		LogState.SHAKING:
			_sprite.play(&"shaking")
			_play(CREAK_SOUND)
		LogState.FALLING:
			# No longer solid: the hero drops on their own, not with it.
			_shape.set_deferred(&"disabled", true)
			_fall_speed = 0.0
			_sprite.play(&"falling")
			_play(FALL_SOUND)
		LogState.GONE:
			visible = false
			position = _start
		LogState.BACK:
			visible = true
			_sprite.play(&"regrow")


# Standing on it, not jumping up through it.
func _hero_on_top() -> bool:
	for body in _top.get_overlapping_bodies():
		if body is CharacterBody2D and (body as CharacterBody2D).is_on_floor():
			return true
	return false


func _play(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()
