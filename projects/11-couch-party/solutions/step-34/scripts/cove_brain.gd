# SPDX-License-Identifier: MIT
class_name CoveBrain
extends Brain
## Cannon Cove's CPU, on either side. At the cannon it picks a beach guest
## from its own generator and moves the sight to it, and fires once the
## sight is on it; after each shot it picks again. At Normal it aims ahead
## of where its prey walks; at Easy it aims a little off, and waits a moment
## between shots. On the beach it strolls from spot to spot, and when a shot
## is fired it reacts as a person would, a moment later: if it stands where
## the shot will land, it runs as fast as it can to the farthest of eight
## spots round it.

## How long a beach CPU takes to react to a shot, in seconds, at each
## level, Easy and Normal.
const REACTION_MIN: Array[float] = [0.35, 0.25]
const REACTION_MAX: Array[float] = [0.6, 0.45]
## How far a beach CPU runs from where a shot will land, in pixels: well
## clear of the blast.
const CLEAR := 28.0
## How near the sight must be to its aim before the cannon fires, in
## pixels.
const ON_TARGET := 8.0
## How far off its prey the cannon may aim, at most, at each level, Easy
## and Normal, in pixels: an easy CPU's shots often miss.
const AIM_ERROR: Array[float] = [20.0, 0.0]
## How long the cannon waits after a shot before it aims again, at each
## level, in seconds: an easy CPU takes its time.
const PAUSE_MIN: Array[float] = [1.0, 0.0]
const PAUSE_MAX: Array[float] = [2.0, 0.0]
## Where a beach CPU may walk: the sand, clear of the HUD's corners.
const SAFE := Rect2(48, 76, 224, 72)

## Where the cannon's sight is going, at the cannon.
var aim := Vector2.ZERO

# The beach guest the cannon aims at, until it fires, and how far off it
# this shot aims.
var _prey: Guest
var _error := Vector2.ZERO
# The time left before a beach CPU reacts to the shot in the air; 0 once it
# has.
var _react_in := 0.0
# True while a beach CPU runs from a shot.
var _running := false
# The time left before the cannon aims again after a shot.
var _pause_in := 0.0


func _ready() -> void:
	super()
	(minigame as CannonCove).fired.connect(_on_fired)


func _physics_process(delta: float) -> void:
	_pause_in = maxf(_pause_in - delta, 0.0)
	if _react_in > 0.0:
		_react_in -= delta
		if _react_in <= 0.0:
			_react_in = 0.0
			_run_from_the_shot()
	super(delta)


func think() -> void:
	var cove := minigame as CannonCove
	victim = null
	if seat == cove.solo:
		_think_at_the_cannon(cove)
		return
	if _running and not cove.in_flight:
		_running = false
		goal = guest.position
	# A stroll: on to another spot on the sand once there.
	if not _running and guest.position.distance_to(goal) <= ARRIVED:
		goal = Vector2(rng.randf_range(SAFE.position.x, SAFE.end.x), rng.randf_range(SAFE.position.y, SAFE.end.y))


# At the cannon: aim at a beach guest, at Normal where it will be when the
# shot lands.
func _think_at_the_cannon(cove: CannonCove) -> void:
	if _prey == null:
		var beach: Array[Guest] = []
		for n in Party.SEATS:
			if n != seat:
				beach.append(cove.guests[n])
		_prey = beach[rng.randi_range(0, beach.size() - 1)]
		_error = Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(0.0, AIM_ERROR[Party.cpu_level()])
	aim = _prey.position + _error
	if Party.cpu_level() == Party.CpuLevel.NORMAL:
		aim += _prey.velocity * CannonCove.FLIGHT
	aim = aim.clamp(CannonCove.BEACH.position, CannonCove.BEACH.end)


# At the cannon the stick moves the sight, and Action fires once it is on
# the aim; on the beach, walk as every brain does.
func _act() -> void:
	var cove := minigame as CannonCove
	if seat != cove.solo:
		super()
		# Running from a shot, as fast as it can at any level.
		if _running:
			guest.input.steer = guest.input.steer.normalized()
		return
	if _pause_in > 0.0:
		return
	var to_aim := aim - cove.sight.position
	if to_aim.length() <= ON_TARGET:
		guest.input.press(&"action")
	else:
		guest.input.steer = to_aim.normalized() * STICK[Party.cpu_level()]


# A shot: the cannon picks again after its pause; the beach reacts after a
# moment.
func _on_fired(_target: Vector2) -> void:
	var level := Party.cpu_level()
	if seat == minigame.solo:
		_prey = null
		_pause_in = rng.randf_range(PAUSE_MIN[level], PAUSE_MAX[level])
	else:
		_react_in = rng.randf_range(REACTION_MIN[level], REACTION_MAX[level])


# Runs from where the shot will land, if it stands near it, to the
# farthest of eight spots round it on the sand.
func _run_from_the_shot() -> void:
	var cove := minigame as CannonCove
	if not cove.in_flight or guest.position.distance_to(cove.target) >= CLEAR:
		return
	_running = true
	var best_distance := guest.position.distance_to(cove.target)
	for i in 8:
		var spot := guest.position + Vector2.from_angle(i * TAU / 8.0) * CLEAR
		var distance := spot.distance_to(cove.target)
		if SAFE.has_point(spot) and distance > best_distance:
			goal = spot
			best_distance = distance
