# SPDX-License-Identifier: MIT
class_name Brain
extends Node
## A CPU player for one minigame. While the minigame plays and nobody holds
## its seat, it works its guest's PlayerInput as a pair of hands would: it
## points the stick at a goal and presses Action to shove. So a CPU's guest
## walks and shoves as fast as a person's, and no faster. Each minigame's
## brain extends this one: its think() says where to go and whom to shove.

## How often a brain thinks again, in seconds, and how far it pushes the
## stick, at each level, Easy and Normal: an easy CPU is slow to notice and
## walks more slowly.
const THINK_TIME: Array[float] = [0.6, 0.2]
const STICK: Array[float] = [0.7, 1.0]
## How near another guest must be for a shove to reach it, in pixels.
const REACH := 18.0
## How near the goal is near enough to stand still, in pixels.
const ARRIVED := 3.0

## The guest it plays, the minigame and the seat.
var guest: Guest
var minigame: Minigame
var seat := 0
## Its own random numbers, from the party's seed: the same party, the same
## choices.
var rng: RandomNumberGenerator
## Where the guest is walking to, and the guest it means to shove, if any.
var goal := Vector2.ZERO
var victim: Guest

var _think_in := 0.0


func _ready() -> void:
	# Before the guests in each physics step, so a press counts on the step
	# it is made.
	process_physics_priority = -1
	goal = guest.position
	# A first thought at a moment of its own, so the CPUs don't all act on
	# the same step, and the seat that comes first doesn't always win.
	_think_in = rng.randf_range(0.0, THINK_TIME[Party.cpu_level()])


func _physics_process(delta: float) -> void:
	# A person holds the seat: their device moves the guest.
	if guest.input.device != PlayerInput.NOBODY:
		return
	guest.input.steer = Vector2.ZERO
	if not minigame.playing or guest.in_water:
		return
	_think_in -= delta
	if _think_in <= 0.0:
		# Added on, not set: what is left over carries to the next thought.
		# Set afresh, 0.2 s less twelve steps of 1/60 s leaves a hair above
		# 0, and every thought would wait for a thirteenth step.
		_think_in += THINK_TIME[Party.cpu_level()]
		think()
	_act()


## Decides goal and victim. Each minigame's brain gives its own.
func think() -> void:
	pass


## The guests other than its own still in the game.
func others() -> Array[Guest]:
	var out: Array[Guest] = []
	for other in minigame.guests:
		if other != guest and not other.in_water:
			out.append(other)
	return out


## The nearest of some guests within a distance of its own, or null.
func nearest(among: Array[Guest], within: float) -> Guest:
	var best: Guest = null
	var best_distance := within
	for other in among:
		var distance := guest.position.distance_to(other.position)
		if distance <= best_distance:
			best = other
			best_distance = distance
	return best


# A victim in reach: turn to face it, then shove. Otherwise walk to the goal.
func _act() -> void:
	var stick := STICK[Party.cpu_level()]
	if victim != null and not victim.in_water:
		var way := victim.position - guest.position
		if way.length() <= REACH:
			if guest.facing == facing_for(way):
				guest.input.press(&"action")
			else:
				guest.input.steer = way.normalized() * stick
			return
	var to_goal := goal - guest.position
	if to_goal.length() > ARRIVED:
		guest.input.steer = to_goal.normalized() * stick


## The facing a guest takes walking along a direction, by the guest's own
## rule: the longer of its two parts.
static func facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


## The same facing as a direction: the way a shove along it goes.
static func facing_vector(direction: Vector2) -> Vector2:
	if absf(direction.x) >= absf(direction.y):
		return Vector2.RIGHT if direction.x > 0.0 else Vector2.LEFT
	return Vector2.DOWN if direction.y > 0.0 else Vector2.UP
