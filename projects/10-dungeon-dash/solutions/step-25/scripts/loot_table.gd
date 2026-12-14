# SPDX-License-Identifier: MIT
class_name LootTable
extends Resource
## What a foe may leave when it falls: lines drawn by weight, as game 09's
## tables were. roll() draws with the generator it is given, so a seeded
## generator gives the same drops every time.

## The lines.
@export var entries: Array[LootEntry] = []


## Draws a line: {"entry": the line, "pickup": its scene or null, "count":
## how many}. Empty when no line can come up (no lines, or every weight 0).
func roll(rng: RandomNumberGenerator) -> Dictionary:
	# rand_weighted() prints an error for an empty list, so no lines is
	# answered first.
	if entries.is_empty():
		return {}
	var index := rng.rand_weighted(weights())
	if index < 0:
		return {}
	var entry := entries[index]
	return {"entry": entry, "pickup": entry.pickup,
			"count": rng.randi_range(entry.least, entry.most)}


## Each line's weight, in order: what rand_weighted() takes.
func weights() -> PackedFloat32Array:
	var all := PackedFloat32Array()
	for entry in entries:
		all.append(entry.weight if entry != null else 0.0)
	return all
