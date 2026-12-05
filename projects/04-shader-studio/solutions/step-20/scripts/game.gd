# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: which spirits have been
## collected, the light left in the lantern, the time the hunt has taken and
## the best time for a whole hunt. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The lantern's full light.
const MAX_LIGHT := 5
## How many spirits the garden holds.
const SPIRITS := 12


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new hunt: nothing collected, a full lantern, no time spent and no
	# best time yet.
	Saves.defaults = {"collected": [], "light": MAX_LIGHT, "time": 0.0, "best_time": 0.0}


## The numbers of the spirits collected so far, each from 0 to SPIRITS - 1.
func collected() -> Array[int]:
	var numbers: Array[int] = []
	# JSON has one kind of number, so a loaded save holds 3.0, not 3.
	for number: Variant in Saves.state.get("collected", []):
		numbers.append(int(number))
	return numbers


## Whether the spirit with this number has been collected.
func is_collected(number: int) -> bool:
	return number in collected()


## Records a collected spirit. Collecting one twice changes nothing.
func collect(number: int) -> void:
	if is_collected(number):
		return
	var numbers := collected()
	numbers.append(number)
	Saves.state["collected"] = numbers


## The light left in the lantern, from 0 to MAX_LIGHT.
func light() -> int:
	return int(Saves.state.get("light", MAX_LIGHT))


## Sets the light left, kept between 0 and MAX_LIGHT.
func set_light(value: int) -> void:
	Saves.state["light"] = clampi(value, 0, MAX_LIGHT)


## The time this hunt has taken so far, in seconds.
func time() -> float:
	return float(Saves.state.get("time", 0.0))


## Adds to the time this hunt has taken.
func add_time(seconds: float) -> void:
	Saves.state["time"] = time() + seconds


## The fastest whole hunt in this save, in seconds, or 0 if none is finished.
func best_time() -> float:
	return float(Saves.state.get("best_time", 0.0))


## Records a finished hunt: the best time is kept, and the save goes back to
## the start, ready for a new hunt.
func record_win() -> void:
	var best := best_time()
	if best == 0.0 or time() < best:
		best = time()
	Saves.state = Saves.defaults.duplicate(true)
	Saves.state["best_time"] = best
