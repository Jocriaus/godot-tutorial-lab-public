# SPDX-License-Identifier: MIT
class_name PotatoBrain
extends Brain
## Hot Potato's CPU. Holding the parcel, it goes after the nearest guest
## still in and shoves it. Otherwise it keeps away from the holder: of eight
## spots round it, it walks to the one farthest from the holder, inside the
## middle of the lawn, clear of the HUD's corners.

## How far away the spots it looks at are, in pixels.
const FLEE := 40.0
## Where it may run to: the lawn's middle, clear of the HUD's corners.
const FIELD := Rect2(72, 56, 176, 112)


func think() -> void:
	var potato := minigame as HotPotato
	victim = null
	goal = guest.position
	if potato.holder < 0 or not potato.in_play.has(seat):
		return
	if potato.holder == seat:
		var rivals: Array[Guest] = []
		for n in potato.in_play:
			if n != seat:
				rivals.append(potato.guests[n])
		victim = nearest(rivals, INF)
		goal = victim.position
		return
	var holder := potato.guests[potato.holder]
	var best_distance := guest.position.distance_to(holder.position)
	for i in 8:
		var spot := guest.position + Vector2.from_angle(i * TAU / 8.0) * FLEE
		var distance := spot.distance_to(holder.position)
		if FIELD.has_point(spot) and distance > best_distance:
			goal = spot
			best_distance = distance
