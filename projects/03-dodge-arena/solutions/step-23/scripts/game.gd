# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the wave the run is on,
## the fighter's health, the best wave cleared and the number of wins. An
## autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The fighter's full health.
const MAX_HEALTH := 5


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: wave 1 at full health, with nothing cleared or won yet.
	Saves.defaults = {"wave": 1, "health": MAX_HEALTH, "best_wave": 0, "wins": 0}


## The wave the run is on, counting from 1.
func wave() -> int:
	return int(Saves.state.get("wave", 1))


## The fighter's health, from 0 to MAX_HEALTH.
func health() -> int:
	return int(Saves.state.get("health", MAX_HEALTH))


## The highest wave this save has cleared, or 0 if none.
func best_wave() -> int:
	return int(Saves.state.get("best_wave", 0))


## The times this save has cleared the last wave.
func wins() -> int:
	return int(Saves.state.get("wins", 0))


## Sets the fighter's health, kept between 0 and MAX_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MAX_HEALTH)


## Records a cleared wave: the run moves on to the next one, the best wave
## is kept, and the fighter gets one health back.
func record_wave(cleared: int) -> void:
	Saves.state["best_wave"] = maxi(best_wave(), cleared)
	Saves.state["wave"] = cleared + 1
	set_health(health() + 1)


## Records a win, after the last wave: the next run starts again from wave 1
## at full health. The best wave stays.
func record_win() -> void:
	Saves.state["wins"] = wins() + 1
	Saves.state["wave"] = 1
	set_health(MAX_HEALTH)
