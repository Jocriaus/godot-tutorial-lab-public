# SPDX-License-Identifier: MIT
class_name FoeTable
extends Resource
## Which foes a floor's fight rooms hold: each foe's scene with a weight,
## and how many a room holds. Lower floors have tables of their own, with
## more foes and other weights. roll() draws with the generator it is
## given, so a room's own seeded generator fills it the same way every time.

## The foes' scenes.
@export var foes: Array[PackedScene] = []
## How often each foe comes up against the others, in the order of foes:
## 2 twice as often as 1, and 0 never.
@export var weights := PackedFloat32Array()
## How many foes a fight room holds: a whole number from least to most.
@export_range(1, 4) var least := 2
@export_range(1, 4) var most := 3


## Draws a room's foes: their scenes, as many as the room holds.
func roll(rng: RandomNumberGenerator) -> Array[PackedScene]:
	var drawn: Array[PackedScene] = []
	if foes.is_empty():
		return drawn
	for i in rng.randi_range(least, most):
		var index := rng.rand_weighted(weights)
		if index >= 0:
			drawn.append(foes[index])
	return drawn
