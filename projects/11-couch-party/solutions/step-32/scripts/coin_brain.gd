# SPDX-License-Identifier: MIT
class_name CoinBrain
extends Brain
## Coin Grab's CPU: walks to the nearest coin it knows of, and shoves a guest
## beside it who has coins to drop. A normal CPU sees where a falling coin
## will land, by its shadow; an easy one only goes for coins on the ground.

var _coins: Node2D


func _init(coins: Node2D) -> void:
	_coins = coins


func think() -> void:
	var best: Coin = null
	for coin: Coin in _coins.get_children():
		if coin.is_queued_for_deletion():
			continue
		if Party.cpu_level() == Party.CpuLevel.EASY and not coin.monitoring:
			continue
		if best == null or _closer(coin.position, best.position):
			best = coin
	goal = best.position if best != null else guest.position
	var rich: Array[Guest] = []
	for other in others():
		if minigame.scores[minigame.guests.find(other)] > 0:
			rich.append(other)
	victim = nearest(rich, REACH)


func _closer(a: Vector2, b: Vector2) -> bool:
	return guest.position.distance_to(a) < guest.position.distance_to(b)
