# SPDX-License-Identifier: MIT
class_name TowerGuest
extends Guest
## A guest seen from the side, for Tower Hop. Gravity pulls it down, its
## stick walks it left and right at the same speed as above, Action jumps a
## level high, and Down with Action drops it through the plank underfoot.
## It faces right or left. Guests pass through one another, so Action is
## only ever the jump.

## The guest came down on a plank or the floor.
signal landed

## Gravity, in pixels a second each second.
const GRAVITY := 900.0
## The jump's speed upwards, in pixels a second: it rises about 43 px, so
## the feet clear the plank a level (32 px) up and come down on it.
const JUMP_SPEED := 268.0
## How long the planks let a guest fall through after Down and Action.
const DROP_TIME := 0.25
## The physics layer the planks are on: "planks", layer 3.
const PLANKS_LAYER := 3
## How long the landing frame shows, in seconds.
const LAND_TIME := 0.12
## The jump's frames: rising, at the top, falling and landing. Its first
## frame, the crouch, shows only in the editor.
const RISE := 1
const TOP := 2
const FALL := 3
const LAND := 4
## How slow a guest in the air must be to show the top frame.
const TOP_SPEED := 60.0

# How much longer the planks let the guest through, after a drop.
var _drop := 0.0
# How much longer the landing frame shows.
var _land := 0.0

@onready var _jump_sound: AudioStreamPlayer2D = $JumpSound
@onready var _land_sound: AudioStreamPlayer2D = $LandSound


func _ready() -> void:
	super()
	facing = "right"


func _physics_process(delta: float) -> void:
	var was_on_floor := is_on_floor()
	_drop = maxf(_drop - delta, 0.0)
	_land = maxf(_land - delta, 0.0)
	set_collision_mask_value(PLANKS_LAYER, _drop == 0.0)
	var way := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity.x = signf(way.x) * SPEED if absf(way.x) > 0.3 else 0.0
	velocity.y += GRAVITY * delta
	if was_on_floor and input.is_action_just_pressed(&"action"):
		# Down with Action drops through a plank; on the floor it jumps.
		if way.y > 0.5 and on_plank():
			_drop = DROP_TIME
			set_collision_mask_value(PLANKS_LAYER, false)
		else:
			velocity.y = -JUMP_SPEED
			_jump_sound.play()
	move_and_slide()
	if is_on_floor() and not was_on_floor:
		_land = LAND_TIME
		_land_sound.play()
		landed.emit()
	if velocity.x != 0.0:
		facing = "right" if velocity.x > 0.0 else "left"
	_show_pose()


## True while the guest stands on a plank, not the floor: a drop then takes
## it through.
func on_plank() -> bool:
	if not is_on_floor():
		return false
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_collider() is TileMapLayer:
			return true
	return false


# Walk or idle on the ground; in the air, the jump's frame for the way it
# moves: rising, at the top, or falling; and the landing for a moment.
func _show_pose() -> void:
	if not is_on_floor():
		var frame := TOP
		if velocity.y < -TOP_SPEED:
			frame = RISE
		elif velocity.y > TOP_SPEED:
			frame = FALL
		hold_pose(StringName("jump_" + facing), frame)
	elif _land > 0.0:
		hold_pose(StringName("jump_" + facing), LAND)
	elif velocity.x != 0.0:
		_doll.play("walk_" + facing)
	else:
		_doll.play("idle_" + facing)
