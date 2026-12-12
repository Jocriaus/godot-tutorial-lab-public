# SPDX-License-Identifier: MIT
class_name Pot
extends StaticBody2D
## A clay pot. Walking into it smashes it; it says where it broke, and its
## room decides what was inside.

## Emitted as the pot breaks, with where it stood in its room.
signal broken(at: Vector2)

## Seconds from breaking to being freed: the length of the crack, which
## lasts longer than the shards and would be cut short if the pot went first.
const GONE_AFTER := 0.6

@onready var _shadow: Sprite2D = $Shadow
@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _bump: Area2D = $Bump
@onready var _shards: AnimatedSprite2D = $Shards
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: Bump's body_entered. Bump reaches a little
# past the pot's base, so walking into the pot touches it.
func _on_bump_body_entered(_body: Node2D) -> void:
	# Physics is reporting the touch: both changes wait until it has finished.
	_bump.set_deferred(&"monitoring", false)
	_shape.set_deferred(&"disabled", true)
	_shadow.hide()
	_sprite.hide()
	_shards.show()
	_shards.play(&"shards")
	_sound.play()
	broken.emit(position)
	# A one-off timer from the scene tree, connected straight to the pot's
	# own queue_free. false: it stops while the game is paused, as the
	# crack's sound does, so a pause can't cut the sound short.
	get_tree().create_timer(GONE_AFTER, false).timeout.connect(queue_free)


# Connected in the Signals dock: Shards' animation_finished.
func _on_shards_animation_finished() -> void:
	_shards.hide()
