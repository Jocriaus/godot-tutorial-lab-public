# SPDX-License-Identifier: MIT
extends BatState
## Up in the air, bobbing: round and round its home, or round the nearest
## hero in sight. It swoops once its last swoop is rested off.

## How fast it goes round, in turns a second.
const TURNS := 0.15
## How far round home it flutters, and how much it bobs, in metres.
const FLUTTER := 0.6
const BOB := 0.1

var _angle := 0.0


func enter(_previous: StringName) -> void:
	bat.show_action(&"fly")
	_angle = randf() * TAU


func physics_update(delta: float) -> void:
	_angle += TAU * TURNS * delta
	var height := Bat.FLY_HEIGHT + sin(_angle * 3.0) * BOB
	var hero := bat.nearest_hero()
	if hero != null and bat.distance_to(hero) <= bat.sight:
		# May say no, while its Cooldown runs: then it circles.
		machine.transition_to(&"Swoop")
		if machine.state != self:
			return
		var spot := hero.global_position + Vector3.RIGHT.rotated(Vector3.UP, _angle) * bat.circle
		bat.fly_to(Vector3(spot.x, height, spot.z), bat.fly_speed)
	else:
		var spot := bat.home + Vector3.RIGHT.rotated(Vector3.UP, _angle) * FLUTTER
		bat.fly_to(Vector3(spot.x, height, spot.z), bat.fly_speed * 0.5)
