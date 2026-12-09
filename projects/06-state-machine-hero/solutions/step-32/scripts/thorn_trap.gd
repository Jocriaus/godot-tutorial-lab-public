# SPDX-License-Identifier: MIT
class_name ThornTrap
extends Node2D
## A thorn trap whose states are rows of data. It shows each row of
## `phases` for the row's time, with the thorns hurting only in a row that
## says so and the row's sound as it begins, then moves to the next row,
## and after the last back to the first. The code never names a state: a
## new kind of trap is a new list.

## The rows, in order. The same row files serve every trap.
@export var phases: Array[TrapPhase] = []
## How many seconds into its round the trap starts, so that traps side by
## side take turns.
@export var start_offset := 0.0

## The row the trap is in, and how long it has been there.
var phase_index := 0
var time_in_phase := 0.0
## Each row's longest stay, for the bot: a row's limit is its own time.
var record := StateRecord.new("")

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hitbox: Area2D = $Hitbox
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	add_to_group(&"recorded")
	record.title = name
	_enter(0)
	_run(start_offset)


func _physics_process(delta: float) -> void:
	_run(delta)
	record.note(phase().name, time_in_phase, phase().time)


## The row the trap is in.
func phase() -> TrapPhase:
	return phases[phase_index]


# Moves the trap's clock on by `seconds`, through as many rows as that takes.
func _run(seconds: float) -> void:
	time_in_phase += seconds
	while time_in_phase >= phase().time:
		time_in_phase -= phase().time
		_enter((phase_index + 1) % phases.size())


func _enter(index: int) -> void:
	phase_index = index
	_sprite.play(phase().animation)
	_hitbox.set_deferred(&"monitoring", phase().hurts)
	if phase().sound != null:
		_sound.stream = phase().sound
		_sound.play()
