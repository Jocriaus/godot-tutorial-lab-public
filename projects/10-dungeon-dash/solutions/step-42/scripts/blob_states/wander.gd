# SPDX-License-Identifier: MIT
extends BlobState
## Hops about near home, resting between hops, until a hero comes in sight.

## How far from home a hop may end, in metres.
const ROAM := 2.0
## The longest a hop may take, in seconds, in case its spot can't be reached.
const HOP_LIMIT := 3.0

var _spot := Vector3.ZERO
var _rest := 0.0
var _hop_time := 0.0


func enter(_previous: StringName) -> void:
	_rest_a_while()


func physics_update(delta: float) -> void:
	var hero := blob.nearest_hero()
	if hero != null and blob.distance_to(hero) <= blob.sight:
		machine.transition_to(&"Chase")
		return
	if _rest > 0.0:
		_rest -= delta
		if _rest <= 0.0:
			_hop_somewhere()
		return
	_hop_time += delta
	if blob.go_to(_spot, blob.wander_speed) or _hop_time > HOP_LIMIT:
		_rest_a_while()


func _rest_a_while() -> void:
	blob.stop()
	blob.show_action(&"idle")
	_rest = randf_range(0.5, 1.5)


# A spot 1 to 2 m from home, any way round.
func _hop_somewhere() -> void:
	var way := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	_spot = blob.home + way * randf_range(1.0, ROAM)
	_hop_time = 0.0
	blob.show_action(&"hop")
