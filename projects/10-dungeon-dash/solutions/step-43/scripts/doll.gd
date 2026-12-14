# SPDX-License-Identifier: MIT
class_name Doll
extends Node3D
## A paper doll in the 3D dungeon. Its children are AnimatedSprite3D layers,
## one per picture (body, tunic, hair, helm, sword), each a billboard that
## turns to face the camera. The doll plays one animation on every layer at
## once, and picks the facing row (down, up, right or left) from where it is
## heading and where the camera looks. Every layer draws with the flash
## shader, so the whole doll can flash white for a hit.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")

## What the doll is doing, as the animations are named before the facing:
## "idle", "walk", "attack_1" to "attack_3", "dodge", "hurt" and "down".
var action := "idle"
## The way the doll faces in the world, along the ground.
var heading := Vector3.BACK
## The facing row on screen: "down", "up", "right" or "left".
var facing := "down"

var _layers: Array[AnimatedSprite3D] = []
var _playing := &""
var _backwards := false


func _ready() -> void:
	for child in get_children():
		if child is AnimatedSprite3D:
			var layer := child as AnimatedSprite3D
			# Each layer its own material: each shows a picture of its own.
			var material := ShaderMaterial.new()
			material.shader = FLASH_SHADER
			layer.material_override = material
			_layers.append(layer)
	_show()


func _process(_delta: float) -> void:
	_show()
	# Godot gives the layer's own material its picture, but not ours: hand
	# each layer's material the sheet its frame is on.
	for layer in _layers:
		(layer.material_override as ShaderMaterial).set_shader_parameter(&"sprite_texture",
				layer.sprite_frames.get_frame_texture(layer.animation, layer.frame))


## Turns every layer towards white: 0 shows the doll as it is, 1 all white.
func flash(amount: float) -> void:
	for layer in _layers:
		(layer.material_override as ShaderMaterial).set_shader_parameter(&"flash", amount)


## Shows `new_action` from its first frame, even when it is showing already:
## a second hurt starts the hurt again. Backwards, it plays from the frame it
## is on back to the first: getting up is the fall played backwards.
func start(new_action: String, backwards := false) -> void:
	action = new_action
	_backwards = backwards
	_playing = &""
	_show()


## How long `of_action` takes to play once, in seconds: its frames' times
## added up, facing down, on the first layer. Every facing and layer has the
## same times.
func length(of_action: String) -> float:
	var frames := _layers[0].sprite_frames
	var animation := StringName(of_action + "_down")
	var total := 0.0
	for i in frames.get_frame_count(animation):
		total += frames.get_frame_duration(animation, i)
	return total / frames.get_animation_speed(animation)


## The facing row for a heading, seen by a camera with this basis. Across the
## screen wins a tie, so a diagonal shows the side.
static func facing_for(direction: Vector3, view: Basis) -> String:
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var forward := Vector3(-view.z.x, 0.0, -view.z.z).normalized()
	var across := direction.dot(right)
	var along := direction.dot(forward)
	if absf(across) >= absf(along):
		return "right" if across > 0.0 else "left"
	return "up" if along > 0.0 else "down"


# Plays action_facing on every layer. A new facing for the same action keeps
# the frame it was on, so turning doesn't restart a step; a new action starts
# from its first frame.
func _show() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null and heading.length_squared() > 0.0:
		facing = facing_for(heading, camera.global_basis)
	var animation := StringName("%s_%s" % [action, facing])
	if animation == _playing:
		return
	var same_action := _playing.begins_with(action + "_")
	_playing = animation
	for layer in _layers:
		if layer.sprite_frames == null or not layer.sprite_frames.has_animation(animation):
			continue
		var frame := layer.frame
		var progress := layer.frame_progress
		# A speed of -1 plays it backwards; from the end, when it isn't showing.
		layer.play(animation, -1.0 if _backwards else 1.0, _backwards)
		if same_action:
			layer.set_frame_and_progress(frame, progress)
		elif not _backwards:
			layer.set_frame_and_progress(0, 0.0)
