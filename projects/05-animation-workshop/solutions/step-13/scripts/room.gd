# SPDX-License-Identifier: MIT
extends Node2D
## A room of the workshop. It says which save slot it plays in and how far
## that save has got, and takes away the coins the save has as collected.


func _ready() -> void:
	print("Animation Workshop ready: slot %d, %d of %d coins, checkpoint %d" % [
			Saves.slot, Game.coins().size(), Game.COINS, Game.checkpoint()])
	for coin in get_tree().get_nodes_in_group(&"coins"):
		if is_ancestor_of(coin) and Game.has_coin((coin as Coin).number):
			coin.queue_free()
