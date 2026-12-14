# SPDX-License-Identifier: MIT
class_name FlashSprite
extends AnimatedSprite3D
## A foe's picture: an AnimatedSprite3D that can flash white for a hit, and
## plays an action from its first frame. It draws with the flash shader, in a
## material of its own, and hands the shader each frame's sheet: the shader
## draws the texture it is given, not the sprite's. The blob, the bat and the
## Warden share it; the hero's and the archer's dolls flash every layer
## themselves.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")

var _material := ShaderMaterial.new()


func _ready() -> void:
	_material.shader = FLASH_SHADER
	material_override = _material


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture", sprite_frames.get_frame_texture(animation, frame))


## Whitens the picture: 1 all white, 0 as drawn.
func flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)


## Plays an action from its first frame, and returns how long it takes, in
## seconds.
func play_action(action: StringName) -> float:
	play(action)
	set_frame_and_progress(0, 0.0)
	var total := 0.0
	for i in sprite_frames.get_frame_count(action):
		total += sprite_frames.get_frame_duration(action, i)
	return total / sprite_frames.get_animation_speed(action)
