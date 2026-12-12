# SPDX-License-Identifier: MIT
@tool
class_name LootEntry
extends Resource
## One line of a LootTable: an item, how often it comes up against the
## other lines, and how many of it come at once. @tool so that the table
## can show the chances in the Inspector while you edit the weights.

## What comes out.
@export var item: ItemData:
	set(value):
		item = value
		emit_changed()
## How often, against the other lines' weights: 2 comes up twice as often
## as 1, and 0 never.
@export_range(0.0, 100.0, 0.5) var weight := 1.0:
	set(value):
		weight = value
		emit_changed()
## How many at once: a whole number from least to most.
@export_range(1, 99) var least := 1
@export_range(1, 99) var most := 1
