# SPDX-License-Identifier: MIT
class_name LootEntry
extends Resource
## One line of a LootTable: what a foe leaves, how often against the other
## lines, and how many at once. A line with no pickup leaves nothing.

## The pickup's scene, or none for a line that leaves nothing.
@export var pickup: PackedScene
## How often, against the other lines' weights: 2 comes up twice as often
## as 1, and 0 never.
@export_range(0.0, 100.0, 0.5) var weight := 1.0
## How many at once: a whole number from least to most.
@export_range(1, 9) var least := 1
@export_range(1, 9) var most := 1
