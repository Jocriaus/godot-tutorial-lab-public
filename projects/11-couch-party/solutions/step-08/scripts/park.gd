# SPDX-License-Identifier: MIT
extends Node2D
## The park: the scene the game plays in. For now it says which party it
## holds.


func _ready() -> void:
	var coins := 0
	for n in Party.SEATS:
		coins += Party.coins(n)
	print("Couch Party ready: slot %d, turn %d, %d seats, %d coins in all, parties won: %d" % [
			Saves.slot, Party.turn(), Party.SEATS, coins, Records.parties_won()])
