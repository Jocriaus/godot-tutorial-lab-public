# SPDX-License-Identifier: MIT
class_name FollowCamera
extends Camera3D
## The dungeon's camera. It drifts after `target`, or after the middle of
## `target` and `partner` while two play, never turning, and moves only in
## whole texels: steps of exactly one pixel of the 3D picture at the
## spot it looks at, so the blocks' pixels move together instead of
## crawling as it goes. It shakes when Feel asks, by whole texels too.

## The 3D picture is 180 pixels tall (step 5).
const ROWS := 180.0

## What the camera follows.
@export var target: Node3D
## The spot the camera looks at where the scene places it: the room's middle.
@export var centre := Vector3(6.5, 0, 4.5)
## How far the spot looked at may drift from `centre`, in metres: x east and
## west, y north and south.
@export var reach := Vector2(1.5, 1.0)
## How quickly the camera catches up with the target: higher is quicker.
@export var speed := 4.0
## How fast a shake dies away, in texels a second.
@export var shake_fade := 16.0

## The second hero while two play, or null. The camera then looks at the
## middle of the two.
var partner: Node3D = null

var _home := Vector3.ZERO
var _focus := Vector3.ZERO
var _texel := 0.0
# How far the shake throws the picture now, in texels.
var _shake := 0.0


func _ready() -> void:
	_home = position
	# One pixel of the picture, in metres, at the spot looked at: the
	# picture's height at that distance over its rows.
	var depth := _home.distance_to(centre)
	_texel = 2.0 * depth * tan(deg_to_rad(fov) / 2.0) / ROWS
	Feel.shaken.connect(_on_shaken)
	jump()


## Looks at the target's spot at once, without gliding there: for a loaded
## game or a new room.
func jump() -> void:
	_focus = _aim()
	_place()


func _process(delta: float) -> void:
	_focus = _focus.lerp(_aim(), 1.0 - exp(-speed * delta))
	_place()
	_shake = move_toward(_shake, 0.0, shake_fade * delta)
	_jolt()


# Where the camera wants to look: at the target, or the middle of the target
# and the partner, no further than `reach` from the room's middle.
func _aim() -> Vector3:
	if target == null:
		return centre
	var spot := target.global_position
	if partner != null:
		spot = (spot + partner.global_position) / 2.0
	spot -= centre
	return centre + Vector3(clampf(spot.x, -reach.x, reach.x), 0.0,
			clampf(spot.z, -reach.y, reach.y))


# Slides the camera across its own view, never toward the room or away from
# it, so everything keeps its distance in the picture, and only by whole
# texels, so the picture moves by whole pixels.
func _place() -> void:
	var drift := _focus - centre
	# East and west is the camera's own X. Its own Y climbs as it leans back,
	# so to look a metre further south it slides sin(30°) = 0.5 m down that
	# Y; basis.z.y is that sine.
	var across := snappedf(drift.x, _texel)
	var up := snappedf(-drift.z * basis.z.y, _texel)
	position = _home + basis.x * across + basis.y * up


# A bigger shake takes over from a smaller one; a smaller one adds nothing.
func _on_shaken(texels: float) -> void:
	_shake = maxf(_shake, texels)


# Throws the picture a whole number of texels each way, up to the shake's
# size. The offsets move the camera along its own X and Y, as _place() does,
# without touching its position.
func _jolt() -> void:
	var most := roundi(_shake)
	h_offset = randi_range(-most, most) * _texel
	v_offset = randi_range(-most, most) * _texel
