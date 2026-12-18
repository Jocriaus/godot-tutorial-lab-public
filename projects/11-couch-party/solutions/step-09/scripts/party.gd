# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the party's seed and
## turn, and its four seats. A seat has a character, a colour, a person or a
## CPU playing it, coins, trophies and a space on the board. An autoload,
## reached as Party.

## The save format's version. Raise it only when a key changes meaning: a
## key that is new gets its default when an older save loads.
const SAVE_VERSION := 1
## The seats round the board. Seats count from 0: seat 0 is player 1.
const SEATS := 4


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new party: no seed until the party starts, the first turn, and four
	# seats.
	Saves.defaults = {"seed": 0, "turn": 1, "seats": new_seats()}


## Four seats as a new party has them: each a CPU in a colour of its own,
## with no character chosen, no coins or trophies, on the start space.
func new_seats() -> Array:
	var seats: Array = []
	for n in SEATS:
		seats.append({"character": "", "colour": n, "cpu": true,
				"coins": 0, "trophies": 0, "space": 0})
	return seats


## The party's seed: the same seed, the same dice, events and minigames.
func party_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The turn being played, from 1.
func turn() -> int:
	return int(Saves.state.get("turn", 1))


## The id of the character seat n plays, such as "fox"; "" until one is
## chosen.
func character(n: int) -> String:
	return str(_seat(n)["character"])


## Seat n's colour, as a number from 0.
func colour(n: int) -> int:
	return int(_seat(n)["colour"])


## True if a CPU plays seat n, false if a person does.
func is_cpu(n: int) -> bool:
	return bool(_seat(n)["cpu"])


func coins(n: int) -> int:
	return int(_seat(n)["coins"])


## Adds coins to seat n, or takes some away with a negative amount, never
## below none.
func add_coins(n: int, amount: int) -> void:
	_seat(n)["coins"] = maxi(coins(n) + amount, 0)


func trophies(n: int) -> int:
	return int(_seat(n)["trophies"])


## Adds trophies to seat n, or takes some away, never below none.
func add_trophies(n: int, amount: int) -> void:
	_seat(n)["trophies"] = maxi(trophies(n) + amount, 0)


## The space seat n stands on, counted round the board from the start.
func space(n: int) -> int:
	return int(_seat(n)["space"])


# Seat n's values in the run's state. A state with no seats yet, before any
# run has started, gets a new party's.
func _seat(n: int) -> Dictionary:
	if not Saves.state.has("seats"):
		Saves.state["seats"] = new_seats()
	return Saves.state["seats"][n]
