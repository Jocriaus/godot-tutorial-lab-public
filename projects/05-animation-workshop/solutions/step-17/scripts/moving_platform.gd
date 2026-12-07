# SPDX-License-Identifier: MIT
class_name MovingPlatform
extends AnimatableBody2D
## A platform that travels to a point and back for ever, pausing at each
## end. A Tween moves it, and an AnimatableBody2D carries whatever stands on
## it.

## How far it travels from where it starts, in pixels.
@export var travel := Vector2(96, 0)
## How long one way takes, and the pause at each end, in seconds.
@export var duration := 2.0
@export var pause := 0.5
## The shape of its speed: Sine starts and stops gently, Linear doesn't.
@export var transition := Tween.TRANS_SINE


func _ready() -> void:
	var start := position
	# Moving a body is physics work, so the tween steps with the physics.
	var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position", start + travel, duration) \
			.set_trans(transition).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(pause)
	tween.tween_property(self, "position", start, duration) \
			.set_trans(transition).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(pause)
