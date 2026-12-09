# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the adventurer's health,
## the coins they carry, and the room they are in with the way they came in.
## An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The adventurer's health when full, in half hearts: three whole hearts.
const MOST_HEALTH := 6


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, no coins, in the hall by the south wall.
	Saves.defaults = {"health": MOST_HEALTH, "coins": 0, "room": "hall", "entry": "Start"}
	# Listening on the bus: a coin taken in any room is added up here.
	Events.coin_collected.connect(add_coins)


## The adventurer's health in half hearts, from 0 to MOST_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 6.0, not 6.
	return int(Saves.state.get("health", MOST_HEALTH))


## Sets the adventurer's health, kept between 0 and MOST_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MOST_HEALTH)


## The coins the adventurer carries.
func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins to the ones the adventurer carries, and puts the new total
## on the bus.
func add_coins(value: int) -> void:
	Saves.state["coins"] = coins() + value
	Events.coins_changed.emit(coins())


## The room the adventurer is in, by its scene's name: "hall".
func room() -> String:
	return str(Saves.state.get("room", "hall"))


## The marker in that room where they came in: Start, North and the like.
func entry() -> StringName:
	return StringName(str(Saves.state.get("entry", "Start")))


## Records the room the adventurer has come into and the way they came in,
## so a save puts them back there.
func enter(room_name: String, entry_name: StringName) -> void:
	Saves.state["room"] = room_name
	Saves.state["entry"] = String(entry_name)
