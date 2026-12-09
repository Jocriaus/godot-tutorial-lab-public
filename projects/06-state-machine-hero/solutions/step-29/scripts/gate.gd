# SPDX-License-Identifier: MIT
class_name Gate
extends StaticBody2D
## The way out of a level: a fence of stakes, shut until open() is called,
## when it sinks into the ground. Then its Way area tells, with the entered
## signal, when the hero walks through. It knows nothing of levels: a
## level connects its cleared signal to open(), and entered to its leave().

## Emitted when the hero walks into the open gate.
signal entered

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _way: Area2D = $Way
@onready var _sound: AudioStreamPlayer2D = $Sound
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_way.body_entered.connect(_on_way_body_entered)


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)


## Opens the gate, if it is shut.
func open() -> void:
	_machine.transition_to(&"Opening")


## Open: no body in the way, and the Way watching for the hero. Shut: solid.
func set_open(on: bool) -> void:
	_shape.set_deferred(&"disabled", on)
	_way.set_deferred(&"monitoring", on)


func play_sound() -> void:
	_sound.play()


func _on_way_body_entered(body: Node2D) -> void:
	if body is Hero:
		entered.emit()
