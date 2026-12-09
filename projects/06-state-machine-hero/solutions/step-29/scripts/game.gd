# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the hero's health, the
## level reached and the checkpoint reached in it, and whether the hermit
## has healed the hero. An autoload, reached as Game.

## Emitted when the hero's health changes, with the new health.
signal health_changed(health: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hero's hearts when full.
const MAX_HEALTH := 5
## How many levels the forest has.
const LEVELS := 3


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, at the start of the first level.
	Saves.defaults = {"health": MAX_HEALTH, "level": 1, "checkpoint": 0, "healed": false}


## The hero's hearts, from 0 to MAX_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 5.0, not 5.
	return int(Saves.state.get("health", MAX_HEALTH))


## Sets the hero's hearts, kept between 0 and MAX_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MAX_HEALTH)
	health_changed.emit(health())


## The level reached: 1 to LEVELS.
func level() -> int:
	return int(Saves.state.get("level", 1))


## The checkpoint reached in that level: 0 is the level's start.
func checkpoint() -> int:
	return int(Saves.state.get("checkpoint", 0))


## Records a checkpoint. A later level always counts; in the same level, an
## earlier checkpoint never replaces a later one.
func reach(level_number: int, checkpoint_number: int) -> void:
	if level_number > level() or (level_number == level() and checkpoint_number > checkpoint()):
		Saves.state["level"] = level_number
		Saves.state["checkpoint"] = checkpoint_number


## Whether the hermit has healed the hero yet: he does it once a run. A save
## from before the hermit has no "healed", and reads as false, so the
## save's version can stay 1.
func healed() -> bool:
	return bool(Saves.state.get("healed", false))


## Records that the hermit's heal is used.
func use_heal() -> void:
	Saves.state["healed"] = true
