# SPDX-License-Identifier: MIT
class_name Wander
extends VillagerLeaf
## An action, the brain's last resort: strolls near the place of the
## schedule entry. Walks to a spot within `reach` metres of it, stands a
## while, and picks another. Never finished: RUNNING until a branch before
## it takes over.

## How far from the place the villager strolls, in metres.
@export var reach := 2.5
## How long they stand at each spot, in seconds, at least and at most.
@export var rest_min := 2.0
@export var rest_max := 4.0

# Seconds left to stand before the next spot.
var _rest := 0.0
# Seeded with the villager's name, so they stroll the same way every run.
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = hash(villager.name)


func tick(delta: float) -> Status:
	villager.doing = ""
	if villager.is_walking():
		return Status.RUNNING
	_rest -= delta
	if _rest <= 0.0:
		var place := villager.place_of(villager.entry).global_position
		var spot := Vector3(_random.randf_range(-reach, reach), 0.0,
				_random.randf_range(-reach, reach))
		villager.walk_to(place + spot)
		_rest = _random.randf_range(rest_min, rest_max)
	return Status.RUNNING


func interrupt() -> void:
	_rest = 0.0
	villager.stop()
