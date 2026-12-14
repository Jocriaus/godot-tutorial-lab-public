# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the hero's hearts, coins and keys, and
## where they stand. An autoload, reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet, floor 1, the middle room, full hearts, empty
	# pockets, and the hero where the room puts them ("spot" empty), facing
	# the camera.
	Saves.defaults = {"seed": 0, "floor": 1, "room": START_ROOM, "hearts": MAX_HEARTS,
			"coins": 0, "keys": 0, "spot": [], "heading": [0.0, 1.0]}


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]
