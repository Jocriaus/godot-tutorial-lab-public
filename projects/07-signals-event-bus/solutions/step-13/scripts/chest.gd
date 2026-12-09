# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody2D
## A chest. Using it lifts the lid, and using it again shuts it. It can wait
## hidden until its room shows it.

## Emitted each time the lid is lifted.
signal opened

## Hidden, and not in the way, until appear() is called.
@export var hidden_at_start := false

## Whether the lid is up, or going up.
var is_open := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _poof: AnimatedSprite2D = $Poof
@onready var _sound: AudioStreamPlayer2D = $Sound
@onready var _lid: AudioStreamPlayer2D = $Lid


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


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	# A chest still waiting to appear can't be used.
	if not visible:
		return
	is_open = not is_open
	if is_open:
		_sprite.play(&"opening")
	else:
		_sprite.play_backwards(&"opening")
	_lid.play()
	if is_open:
		opened.emit()


# Connected in the Signals dock: the Sprite's animation_finished.
func _on_sprite_animation_finished() -> void:
	_sprite.play(&"open" if is_open else &"closed")
