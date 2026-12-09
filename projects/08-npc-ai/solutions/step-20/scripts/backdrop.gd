# SPDX-License-Identifier: MIT
extends Node3D
## The village behind the title screen, at dusk, seen from a camera that
## circles it slowly.

## The time of day the title shows: half past seven in the evening.
const DUSK := 19.5

## How fast the camera circles the village, in degrees per second.
@export var turn_speed := 4.0

@onready var _map: Map = $Map
@onready var _pivot: Node3D = $Pivot


func _ready() -> void:
	_map.show_hour(DUSK)


func _process(delta: float) -> void:
	_pivot.rotation_degrees.y += turn_speed * delta
