# SPDX-License-Identifier: MIT
@tool
class_name LootTable
extends Resource
## A table to draw items from, each line with a weight: a Resource made and
## edited in the Inspector, which shows each line's chance as a percentage
## under Chance. roll() draws a line with the generator it is given, so a
## seeded generator gives the same draws every time.

## The lines. Change a weight and the chances below update at once.
@export var entries: Array[LootEntry] = []:
	set(value):
		for old in entries:
			if old != null and old.changed.is_connected(_on_entry_changed):
				old.changed.disconnect(_on_entry_changed)
		entries = value
		for entry in entries:
			if entry != null:
				entry.changed.connect(_on_entry_changed)
		_on_entry_changed()


## Draws a line and how many of its item come: {"item": ItemData, "count": 2}.
## Empty when nothing can come up (no lines, or every weight 0).
func roll(rng: RandomNumberGenerator) -> Dictionary:
	# rand_weighted() prints an error for an empty list, so no lines is
	# answered first.
	if entries.is_empty():
		return {}
	var index := rng.rand_weighted(weights())
	if index < 0:
		return {}
	var entry := entries[index]
	return {"item": entry.item, "count": rng.randi_range(entry.least, entry.most)}


## Each line's weight, in order: what rand_weighted() takes.
func weights() -> PackedFloat32Array:
	var all := PackedFloat32Array()
	for entry in entries:
		all.append(entry.weight if entry != null else 0.0)
	return all


## A line's chance of coming up in one roll, from 0 to 100.
func chance(index: int) -> float:
	var total := 0.0
	for weight in weights():
		total += weight
	if total <= 0.0:
		return 0.0
	return weights()[index] / total * 100.0


# Extra properties for the Inspector only: a Chance group with one line per
# entry, read-only and never saved (no PROPERTY_USAGE_STORAGE).
func _get_property_list() -> Array[Dictionary]:
	var list: Array[Dictionary] = [{"name": "Chance", "type": TYPE_NIL,
			"usage": PROPERTY_USAGE_GROUP, "hint_string": "chance_"}]
	for index in entries.size():
		list.append({"name": _chance_name(index), "type": TYPE_STRING,
				"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY})
	return list


# What the Inspector reads for those properties: "48.0 %".
func _get(property: StringName) -> Variant:
	for index in entries.size():
		if property == _chance_name(index):
			return "%.1f %%" % chance(index)
	return null


# chance_blackberry, or chance_3 for a line with no item yet.
func _chance_name(index: int) -> StringName:
	var entry := entries[index]
	if entry == null or entry.item == null or entry.item.id == "":
		return StringName("chance_%d" % index)
	return StringName("chance_" + entry.item.id)


func _on_entry_changed() -> void:
	notify_property_list_changed()
	emit_changed()
