# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin on the ground, picked up by the first guest who walks over it.
## It comes down onto its spot first, falling from the sky or tossed by a
## guest, and can't be picked up until it lands. If nobody takes it, it
## fades away.

## A guest walked over the coin: it is theirs, and the coin is gone.
signal picked(guest: Guest)

## How long a coin lies on the ground before it starts to fade, in seconds.
const LIFETIME := 4.0
## How long it takes to fade away, in seconds.
const FADE_TIME := 1.0

# True once a guest has it: two guests can reach it on the same step.
var _taken := false

@onready var _picture: AnimatedSprite2D = $Picture


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Brings the coin down onto its spot: its picture starts at from, an
## offset from the spot, and reaches the spot in time seconds. Then the
## coin can be picked up, and fades away after LIFETIME.
func land(from: Vector2, time: float) -> void:
	_picture.position = from
	var tween := create_tween()
	# Faster and faster, as a thing that falls.
	var fall := tween.tween_property(_picture, "position", Vector2.ZERO, time)
	fall.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_landed)
	tween.tween_interval(LIFETIME)
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(queue_free)


func _landed() -> void:
	monitoring = true


func _on_body_entered(body: Node2D) -> void:
	if body is Guest and not _taken:
		_taken = true
		picked.emit(body as Guest)
		queue_free()
