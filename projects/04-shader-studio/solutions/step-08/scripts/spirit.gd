# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. For now it drifts on the spot, and flashes white when the
## lantern-bearer touches it.

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	_sprite.play(&"drift")
	body_entered.connect(_on_body_entered)


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	var sprite_material := _sprite.material as ShaderMaterial
	sprite_material.set_shader_parameter(&"flash", 1.0)
	# A shader's uniforms are properties of its material, named
	# shader_parameter/<uniform>, so a tween can run one like any other.
	var tween := create_tween()
	tween.tween_property(sprite_material, "shader_parameter/flash", 0.0, FLASH_TIME)


func _on_body_entered(body: Node2D) -> void:
	if body is Bearer:
		flash()
