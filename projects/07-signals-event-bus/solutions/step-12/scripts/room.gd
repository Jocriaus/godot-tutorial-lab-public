# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children.
	for coin: Coin in find_children("*", "Coin"):
		coin.collected.connect(_on_coin_collected)
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


func _on_coin_collected(_value: int) -> void:
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()
