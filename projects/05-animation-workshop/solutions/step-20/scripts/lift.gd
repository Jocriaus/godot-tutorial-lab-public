# SPDX-License-Identifier: MIT
class_name Lift
extends AnimatableBody2D
## A lift. It waits at the bottom until the runner steps on, rises, waits at
## the top until they step off, and comes down again. One Tween runs it all,
## pausing on the two signals with tween_await.

## Sent when the runner steps onto the deck, and when they step off.
signal boarded
signal stepped_off

## How far it rises, in pixels, and how long the ride takes, in seconds.
@export var rise := 64.0
@export var duration := 1.5

var _rider_on := false

@onready var _deck: Area2D = $Deck
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_deck.body_entered.connect(_on_deck.bind(true))
	_deck.body_exited.connect(_on_deck.bind(false))
	var start := position
	var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	# The tween stops here until boarded is sent, however long that takes.
	tween.tween_await(boarded)
	tween.tween_interval(0.3)
	tween.tween_callback(_sound.play)
	tween.tween_property(self, "position", start + Vector2(0, -rise), duration) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_go_down_if_left)
	tween.tween_await(stepped_off)
	tween.tween_interval(0.5)
	tween.tween_callback(_sound.play)
	tween.tween_property(self, "position", start, duration) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_go_again_if_aboard)


func _on_deck(body: Node2D, on: bool) -> void:
	if body is not Runner:
		return
	_rider_on = on
	if on:
		boarded.emit()
	else:
		stepped_off.emit()


# Someone who stepped on while the lift was coming down is still aboard at
# the bottom. The tween starts its next round, and its wait for boarded, only
# after this callback, so the signal is sent a moment later.
func _go_again_if_aboard() -> void:
	if _rider_on:
		boarded.emit.call_deferred()


# The mirror of that: someone who stepped off during the wait or the ride up
# has gone before the tween waits for stepped_off, so it is sent again.
func _go_down_if_left() -> void:
	if not _rider_on:
		stepped_off.emit.call_deferred()
