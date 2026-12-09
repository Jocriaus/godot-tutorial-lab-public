# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody2D
## A chest. It can wait hidden until its room shows it.

## Hidden, and not in the way, until appear() is called.
@export var hidden_at_start := false

@onready var _shape: CollisionShape2D = $Shape
@onready var _poof: AnimatedSprite2D = $Poof
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	# A signal can be connected to any method of any object, a built-in one
	# included: when the puff of dust has played, it hides itself.
	_poof.animation_finished.connect(_poof.hide)
	if hidden_at_start:
		hide()
		_shape.disabled = true


## Shows the chest in a puff of dust, with a jingle.
func appear() -> void:
	show()
	# This may run while physics is reporting a touch (the last coin's), when
	# a shape can't be switched on, so it is switched on just after.
	_shape.set_deferred(&"disabled", false)
	_poof.show()
	_poof.play(&"poof")
	_sound.play()
