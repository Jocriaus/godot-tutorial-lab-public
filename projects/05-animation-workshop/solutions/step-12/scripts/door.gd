# SPDX-License-Identifier: MIT
class_name Door
extends StaticBody2D
## A door. It stands shut and solid until the runner, standing by it,
## presses the use action; then it plays its open animation, and once it
## is open the runner can walk through.

## Sent when the door has opened.
signal opened

var is_open := false

var _runner_near := false

@onready var _player: AnimationPlayer = $Player
@onready var _shape: CollisionShape2D = $Shape
@onready var _reach: Area2D = $Reach


func _ready() -> void:
	_reach.body_entered.connect(_on_reach.bind(true))
	_reach.body_exited.connect(_on_reach.bind(false))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and _runner_near:
		open()


## Opens the door, once.
func open() -> void:
	if is_open:
		return
	is_open = true
	_player.play(&"open")
	await _player.animation_finished
	# Shapes change between physics frames, so the change is deferred.
	_shape.set_deferred(&"disabled", true)
	opened.emit()


func _on_reach(body: Node2D, near: bool) -> void:
	if body is Runner:
		_runner_near = near
