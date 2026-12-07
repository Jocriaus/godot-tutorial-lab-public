# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the coins collected, the
## checkpoint reached, the time the run has taken and the best time for a
## whole run. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## How many coins the workshop holds.
const COINS := 24


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no coins, at the start, no time spent and no best time yet.
	Saves.defaults = {"coins": [], "checkpoint": 0, "time": 0.0, "best_time": 0.0}


## The numbers of the coins collected so far, each from 0 to COINS - 1.
func coins() -> Array[int]:
	var numbers: Array[int] = []
	# JSON has one kind of number, so a loaded save holds 3.0, not 3.
	for number: Variant in Saves.state.get("coins", []):
		numbers.append(int(number))
	return numbers


## Whether the coin with this number has been collected.
func has_coin(number: int) -> bool:
	return number in coins()


## Records a collected coin. Collecting one twice changes nothing.
func collect(number: int) -> void:
	if has_coin(number):
		return
	var numbers := coins()
	numbers.append(number)
	Saves.state["coins"] = numbers


## The last checkpoint reached: 0 is the start of the workshop.
func checkpoint() -> int:
	return int(Saves.state.get("checkpoint", 0))


## Records a checkpoint. An earlier one never replaces a later one.
func reach(number: int) -> void:
	Saves.state["checkpoint"] = maxi(checkpoint(), number)


## The time this run has taken so far, in seconds.
func time() -> float:
	return float(Saves.state.get("time", 0.0))


## Adds to the time this run has taken.
func add_time(seconds: float) -> void:
	Saves.state["time"] = time() + seconds


## The fastest whole run in this save, in seconds, or 0 if none is finished.
func best_time() -> float:
	return float(Saves.state.get("best_time", 0.0))


## Records a finished run: the best time is kept, and the save goes back to
## the start, ready for a new run.
func record_win() -> void:
	var best := best_time()
	if best == 0.0 or time() < best:
		best = time()
	Saves.state = Saves.defaults.duplicate(true)
	Saves.state["best_time"] = best
