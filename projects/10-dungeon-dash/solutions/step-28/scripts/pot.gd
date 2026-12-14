# SPDX-License-Identifier: MIT
extends StaticBody3D
## A pot that breaks at the first hit: it flashes white for a moment, then
## falls to shards and stops blocking the way. Each one broken counts
## towards Pot Smasher.

## Emitted once, when the pot breaks.
signal broken

## How long the pot shows white before it breaks, in seconds.
const FLASH_TIME := 0.08

@onready var _picture: Sprite3D = $Picture
@onready var _break: AnimatedSprite3D = $Break
@onready var _shape: CollisionShape3D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	_hurtbox.hit.connect(_on_hit)


func _on_hit(_damage: int, _from: Vector3) -> void:
	# One break only: the pot can't be hit again, and no longer blocks.
	_hurtbox.set_deferred(&"monitorable", false)
	_shape.set_deferred(&"disabled", true)
	_voice.play()
	(_picture.material_override as ShaderMaterial).set_shader_parameter(&"flash", 1.0)
	# Counted in physics frames, as the game's clock is.
	await get_tree().create_timer(FLASH_TIME, false, true).timeout
	_picture.hide()
	_break.show()
	_break.play()
	broken.emit()
	Events.stat_added.emit(&"pots_broken", 1)
