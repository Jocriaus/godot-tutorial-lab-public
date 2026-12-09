# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the adventurer's health,
## the coins they carry, the room they are in with the way they came in, the
## channels that levers have turned on, and the things in the rooms that were
## taken, opened, broken or pulled. An autoload, reached as Game.

## The save format's version. A new key doesn't need a new version: a save
## without it gets the key's default when it loads. Raise it only when an old
## save can't be read the new way, such as a key whose meaning changed.
const SAVE_VERSION := 1
## The adventurer's health when full, in half hearts: three whole hearts.
const MOST_HEALTH := 6


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, no coins, in the hall by the south wall.
	Saves.defaults = {"health": MOST_HEALTH, "coins": 0, "room": "hall", "entry": "Start",
			"channels": [], "marked": []}
	# Listening on the bus: a coin taken in any room is added up here, and
	# every lever's channel is remembered, for doors in rooms not loaded yet.
	Events.coin_collected.connect(add_coins)
	Events.channel_changed.connect(_on_channel_changed)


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


## Whether a channel is on: the last lever pulled on it was pulled on.
func is_channel_on(channel: StringName) -> bool:
	# The names are kept as text: a save is JSON, and loads back "vault".
	var names: Array = Saves.state.get("channels", [])
	return names.has(String(channel))


## A name for a thing in a room that no other thing in the dungeon has: the
## room's file name, then the thing's path in that room, as
## "hall/Coins/Coin1". Nobody has to type an id. A thing made in code, such
## as a coin out of a pot, belongs to no scene file and gets "".
func id_of(node: Node) -> String:
	if node.owner == null:
		return ""
	var room_name := node.owner.scene_file_path.get_file().get_basename()
	return "%s/%s" % [room_name, node.owner.get_path_to(node)]


## Whether a thing was marked: a coin taken, a chest opened, a pot broken, a
## lever left on.
func is_marked(id: String) -> bool:
	var marked: Array = Saves.state.get("marked", [])
	return marked.has(id)


## Marks a thing, or unmarks it with on false: a lever pulled back off.
func mark(id: String, on := true) -> void:
	if id.is_empty():
		return
	var marked: Array = Saves.state.get("marked", [])
	marked.erase(id)
	if on:
		marked.append(id)
	Saves.state["marked"] = marked


## Records the room the adventurer has come into and the way they came in,
## so a save puts them back there.
func enter(room_name: String, entry_name: StringName) -> void:
	Saves.state["room"] = room_name
	Saves.state["entry"] = String(entry_name)


# Listening on the bus: a lever with a channel was pulled somewhere.
func _on_channel_changed(channel: StringName, on: bool) -> void:
	var names: Array = Saves.state.get("channels", [])
	names.erase(String(channel))
	if on:
		names.append(String(channel))
	Saves.state["channels"] = names
