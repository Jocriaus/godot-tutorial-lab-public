# SPDX-License-Identifier: MIT
class_name TowerBrain
extends Brain
## A CPU player for Tower Hop: standing on a level, it looks for the nearest
## spot it can jump up from, straight up where the level above has a plank
## overhead or running across a gap to one, walks there and jumps, holding
## the stick the way it jumps until it lands. It waits a moment before each
## jump, as a person takes a moment to see where they are, drawn from its
## own generator at Go! and each time it lands: longer at Easy.

## How long a CPU waits before a jump, in seconds, at Easy and Normal:
## between x and y.
const WAIT: Array[Vector2] = [Vector2(0.75, 1.15), Vector2(0.4, 0.7)]
## How far away a plank a running jump lands on can start, in pixels: two
## tiles, as a jump runs 34 px before it comes down.
const ACROSS := 32.0

## The way the guest jumps: -1 left, 1 right, or 0 straight up.
var way := 0.0
## True if it found a spot to jump from.
var found := false

# How much longer it waits to jump, and whether its guest was in the air:
# at Go! it starts as if it had just landed, so it waits before its first
# jump too.
var _wait := 0.0
var _in_air := true


func think() -> void:
	# In the air it keeps the jump it made.
	if not guest.is_on_floor():
		return
	var tower := minigame as TowerHop
	var level := TowerHop.level_at(guest.position.y)
	goal = guest.position
	way = 0.0
	found = false
	var best := INF
	for cell in 20:
		var x := cell * 16.0 + 8.0
		if not tower.can_stand(level, x) or not tower.can_walk(level, guest.position.x, x):
			continue
		for to: float in [0.0, -1.0, 1.0]:
			if tower.can_stand(level + 1, x + to * ACROSS) and absf(x - guest.position.x) < best:
				best = absf(x - guest.position.x)
				goal = Vector2(x, guest.position.y)
				way = to
				found = true


func _act() -> void:
	if not guest.is_on_floor():
		_in_air = true
		guest.input.steer = Vector2(way * STICK[Party.cpu_level()], 0.0)
		return
	# Landed: it looks again at once, and waits a moment before it jumps.
	if _in_air:
		_in_air = false
		think()
		_wait = rng.randf_range(WAIT[Party.cpu_level()].x, WAIT[Party.cpu_level()].y)
	var to_goal := goal.x - guest.position.x
	if absf(to_goal) > ARRIVED:
		guest.input.steer = Vector2(signf(to_goal) * STICK[Party.cpu_level()], 0.0)
		return
	_wait -= get_physics_process_delta_time()
	if found and _wait <= 0.0:
		guest.input.press(&"action")
		_wait = INF
