# SPDX-License-Identifier: MIT
extends Node
## The run being played and its three save slots, user://saves/slot_1.json to
## slot_3.json. A save is written to slot_N.json.tmp first and then renamed
## over slot_N.json, and the good save it replaces is kept as slot_N.json.bak.
## A crash while writing never leaves a half-written save, and a slot whose
## main file is missing or broken loads its .bak. An autoload, reached as Game.

## The save format's version. A save from a later version counts as broken.
const VERSION := 1
const SLOTS := 3
## How long a day lasts, in seconds.
const DAY_LENGTH := 180.0

## Where the saves go. The tests point it at a folder of their own.
var save_dir := "user://saves"
## The slot this run saves to, 1 to 3.
var slot := 1
## The run's state, saved and loaded whole.
var state: Dictionary = default_state()
## How the last day ended, for the end screen: "won", "delivered", "total"
## and "time_left". It isn't saved.
var day_result: Dictionary = {}


## A new run's state: no parcels carried ("carried" lists their colours),
## none collected ("collected" lists the parcels' names), and the whole day
## ahead ("time_left", in seconds). A new run has no "courier" position yet,
## so the courier starts where the world scene puts them. A save that is
## missing a key gets the key's value from here when it loads.
static func default_state() -> Dictionary:
	return {"carried": [], "collected": [], "time_left": DAY_LENGTH}


## Starts a new run that will save to a slot.
func new_run(to_slot: int) -> void:
	slot = to_slot
	state = default_state()


func slot_path(n: int) -> String:
	return "%s/slot_%d.json" % [save_dir, n]


## Saves the run to its slot. Returns OK, or the error that stopped it.
func save_run() -> Error:
	DirAccess.make_dir_recursive_absolute(save_dir)
	var path := slot_path(slot)
	var data := {"version": VERSION, "saved_at": Time.get_datetime_string_from_system(), "state": state}
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	# Only a good save becomes the backup; a broken one is just replaced.
	if not _read(path).is_empty():
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".tmp", path)


## Loads a slot, from its .bak if the main file is missing or broken. Returns
## false, and changes nothing, if neither is good.
func load_run(n: int) -> bool:
	var data := _read(slot_path(n))
	if data.is_empty():
		data = _read(slot_path(n) + ".bak")
	if data.is_empty():
		return false
	slot = n
	state = default_state()
	state.merge(data["state"], true)
	return true


## When the slot was last saved, as "2026-12-05T14:03:00", or "" if the slot
## has no good save.
func saved_at(n: int) -> String:
	for path: String in [slot_path(n), slot_path(n) + ".bak"]:
		var data := _read(path)
		if not data.is_empty():
			return str(data.get("saved_at", ""))
	return ""


func has_any_save() -> bool:
	for n in range(1, SLOTS + 1):
		if saved_at(n) != "":
			return true
	return false


# A save file's contents if it is good: JSON holding a version this game
# knows and a state. A missing or broken file gives an empty Dictionary.
func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return {}
	var data: Dictionary = json.data
	var version: Variant = data.get("version")
	if version is not float or version < 1 or version > VERSION:
		return {}
	if data.get("state") is not Dictionary:
		return {}
	return data
