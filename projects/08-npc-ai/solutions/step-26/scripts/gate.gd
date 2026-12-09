# SPDX-License-Identifier: MIT
class_name Gate
extends StaticBody3D
## A gate of iron bars, open by day and shut at night. Its two leaves swing
## on their hinges. Shut, it stops the messenger, whose mask holds its layer,
## 5, and its piece of the navigation mesh, `path`, is off, so guards and
## villagers find their way round. Bars hide no one, so the gate is on no
## layer that sight looks along.

## The navigation mesh piece through the gateway: on while the gate is open.
@export var path: NavigationRegion3D
## How long the leaves take to swing, in seconds.
@export var swing_time := 1.5

## Whether the gate stands open. The scene keeps it shut.
var is_open := false

@onready var _shape: CollisionShape3D = $Shape
@onready var _west: Node3D = $LeafWest
@onready var _east: Node3D = $LeafEast
@onready var _creak: AudioStreamPlayer3D = $Creak


## Opens or shuts the gate, the leaves swinging, or at once, with no sound.
func set_open(open: bool, at_once := false) -> void:
	if open == is_open:
		return
	is_open = open
	_shape.set_deferred(&"disabled", open)
	path.enabled = open
	# Open, both leaves lie back against the outside of the wall, each
	# swinging a quarter turn.
	var west := -90.0 if open else 0.0
	var east := 270.0 if open else 180.0
	if at_once:
		_west.rotation_degrees.y = west
		_east.rotation_degrees.y = east
		return
	_creak.play()
	var tween := create_tween().set_parallel()
	tween.tween_property(_west, "rotation_degrees:y", west, swing_time)
	tween.tween_property(_east, "rotation_degrees:y", east, swing_time)
