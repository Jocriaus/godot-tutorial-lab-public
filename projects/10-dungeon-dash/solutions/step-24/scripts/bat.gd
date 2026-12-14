# SPDX-License-Identifier: MIT
class_name Bat
extends Foe
## The cave bat. It flies: no gravity and no navigation mesh, straight over
## water and low props. Its Machine decides what it does: flutter about
## home, circle a hero, swoop down at them and climb back, flinch when hit,
## or drop to the floor on its last hit. What every foe does is in Foe.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")
## How high it flies, in metres.
const FLY_HEIGHT := 1.7
## How high its middle is once it lies on the floor: half its picture's
## height, in metres.
const REST_HEIGHT := 1.15
## How fast it climbs or sinks to the height it wants, in metres a second.
const CLIMB := 2.0

## Speeds, in metres a second: flying about, and diving.
@export var fly_speed := 2.5
@export var swoop_speed := 6.0
## How near a hero must come for the bat to go for them, in metres.
@export var sight := 5.0
## How far from the hero it circles between swoops, in metres.
@export var circle := 2.5

## Where it flutters about: where it started.
var home := Vector3.ZERO

@onready var _picture: AnimatedSprite3D = $Picture
@onready var _shadow: Sprite3D = $Shadow
@onready var _material := ShaderMaterial.new()
@onready var _bite: Hitbox = $Bite


func _ready() -> void:
	super()
	home = global_position
	# The flash shader, as on the blob.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))
	# The shadow stays on the floor, at height 0, however high the bat is.
	_shadow.global_position.y = 0.02


# Foe's, without the gravity: a flyer's states set all of its velocity.
func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	move_and_slide()


## Flies towards `point` at `speed` along the ground, slowing within a
## metre of it, and climbs or sinks to its height on its own, at up to CLIMB.
func fly_to(point: Vector3, speed: float) -> void:
	var gap := point - global_position
	var along := Vector3(gap.x, 0.0, gap.z).limit_length(1.0) * speed
	velocity = Vector3(along.x, clampf(gap.y, -1.0, 1.0) * CLIMB, along.z)


func flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	_picture.play(action)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(action):
		total += frames.get_frame_duration(action, i)
	return total / frames.get_animation_speed(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()
