# SPDX-License-Identifier: MIT
class_name Door
extends StaticBody2D
## A door. It stands shut and solid until the runner, standing by it,
## presses the use action, or, if it needs a switch, until something calls
## open(); then it plays its open animation, which itself
## lets the runner through half way and plays the door's sounds.

## Sent when the door has opened.
signal opened

## Whether only a switch can open it: then the use action does nothing.
@export var needs_switch := false

var is_open := false

var _runner_near := false

@onready var _player: AnimationPlayer = $Player
@onready var _shape: CollisionShape2D = $Shape
@onready var _reach: Area2D = $Reach


func _ready() -> void:
	_reach.body_entered.connect(_on_reach.bind(true))
	_reach.body_exited.connect(_on_reach.bind(false))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and _runner_near and not needs_switch:
		open()


## Opens the door, once.
func open() -> void:
	if is_open:
		return
	is_open = true
	_player.play(&"open")


# Called by the open animation's method track, at the moment the door has
# swung far enough to pass. Shapes change between physics frames, so the
# change is deferred.
func _let_through() -> void:
	_shape.set_deferred(&"disabled", true)
	opened.emit()


func _on_reach(body: Node2D, near: bool) -> void:
	if body is Runner:
		_runner_near = near
