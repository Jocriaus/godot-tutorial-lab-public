# SPDX-License-Identifier: MIT
extends AnimatableBody2D
## A turnstile gate: a one-way bar that turns a quarter turn every few
## seconds. Its arrows show the way through.

## Seconds from the start of one turn to the start of the next.
@export var turn_every := 4.0
## Seconds a quarter turn takes.
@export var turn_time := 0.5


func _ready() -> void:
	# The Tween runs in step with physics, so the bar moves once per physics
	# frame, as the physics engine expects of an AnimatableBody2D.
	var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(turn_every - turn_time)
	tween.tween_property(self, "rotation", TAU / 4.0, turn_time).as_relative() \
			.set_trans(Tween.TRANS_SINE)
