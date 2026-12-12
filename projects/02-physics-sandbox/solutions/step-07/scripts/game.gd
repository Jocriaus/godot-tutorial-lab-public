# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the highest level the
## player has unlocked, and the fewest shots each level was cleared in. An
## autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: only level 1 open, and no level cleared yet.
	Saves.defaults = {"unlocked": 1, "best": {}}


## The highest level the player may play, counting from 1.
func unlocked() -> int:
	return int(Saves.state.get("unlocked", 1))


## The fewest shots a level was cleared in, or 0 if it hasn't been cleared.
func best_shots(number: int) -> int:
	var best: Dictionary = Saves.state.get("best", {})
	return int(best.get(str(number), 0))


## Records a clear: keeps the fewest shots for the level, and unlocks the
## level after it. JSON keys are text, so the level number is saved as one.
func record_clear(number: int, shots: int) -> void:
	var best: Dictionary = Saves.state.get("best", {})
	if best_shots(number) == 0 or shots < best_shots(number):
		best[str(number)] = shots
	Saves.state["best"] = best
	Saves.state["unlocked"] = maxi(unlocked(), number + 1)
