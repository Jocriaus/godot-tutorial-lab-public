# SPDX-License-Identifier: MIT
extends Node
## The three save slots, saves/slot_1.json to slot_3.json, and the run
## being played. A save is written to slot_N.json.tmp first and then renamed
## over slot_N.json, and the good save it replaces is kept as slot_N.json.bak.
## The backups roll: the .bak before it becomes .bak2, and that one .bak3. A
## crash while writing never leaves a half-written save, and a slot whose
## main file is missing or broken loads the newest backup that is good. An
## autoload, reached as Saves.
##
## Saves knows nothing about the game. The game says what a new run holds
## (defaults) and which save format it writes (version), and keeps its own
## values in state.

## Emitted just before a slot is written, so the game can put anything it
## keeps elsewhere into state first.
signal saving
## Emitted when autosave() is done, the slot written and the icon gone, with
## OK or the error that stopped the save.
signal autosaved(error: Error)

const SLOTS := 3
## The backups kept of each slot's file, newest first.
const BACKUPS: Array[String] = [".bak", ".bak2", ".bak3"]
## The spinning icon and "Saving... Do not turn off" that autosave() shows.
const SAVING_ICON := preload("res://shell/saving_icon.tscn")
## The least time the icon stays up, in seconds, so it can be read.
const SAVING_SHOWN := 2.0

## Where the saves go: user://saves, or beside a portable build's .exe
## (UserFolder). The tests point it at a folder of their own.
var save_dir := UserFolder.path("saves")
## The save format's version. A save from a later version counts as broken.
var version := 1
## A new run's state. A save that is missing a key gets the key's value from
## here when it loads.
var defaults: Dictionary = {}
## The slot this run saves to, 1 to 3.
var slot := 1
## The run's name, typed at New Game; "" for a run with none.
var slot_name := ""
## The run's state, saved and loaded whole.
var state: Dictionary = {}

# The saving icon, a child of this autoload, so it shows over every scene.
var _icon: CanvasLayer
# How many autosaves are running: the icon stays up until the last one ends.
var _autosaves := 0


func _ready() -> void:
	_icon = SAVING_ICON.instantiate()
	_icon.hide()
	add_child(_icon)


## Starts a new run, with a name, that will save to a slot.
func new_run(to_slot: int, run_name := "") -> void:
	slot = to_slot
	slot_name = run_name
	state = defaults.duplicate(true)


func slot_path(n: int) -> String:
	return "%s/slot_%d.json" % [save_dir, n]


## Saves the run as save_run() does, with the saving icon up: on screen before
## the file is written, and for SAVING_SHOWN seconds at least. The game plays
## on meanwhile. Emits autosaved at the end, and returns OK or the error.
func autosave() -> Error:
	_autosaves += 1
	_icon.show()
	# Two frames, so the icon is drawn before the save starts: a button press
	# or a physics step comes before its frame is processed, so one wait
	# could still end before that frame is drawn.
	await get_tree().process_frame
	await get_tree().process_frame
	var error := save_run()
	# Process Always, so it counts down in the pause menu too; real seconds,
	# so fast_forward doesn't shorten it.
	await get_tree().create_timer(SAVING_SHOWN, true, false, true).timeout
	_autosaves -= 1
	if _autosaves == 0:
		_icon.hide()
	autosaved.emit(error)
	return error


## Saves the run to its slot. Returns OK, or the error that stopped it.
func save_run() -> Error:
	saving.emit()
	DirAccess.make_dir_recursive_absolute(save_dir)
	var path := slot_path(slot)
	var data := {"version": version, "saved_at": Time.get_datetime_string_from_system(),
			"name": slot_name, "state": state}
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	# Only a good save becomes a backup; a broken one is just replaced.
	if not _read(path).is_empty():
		_roll_backups(path)
	return DirAccess.rename_absolute(path + ".tmp", path)


## Loads a slot, from its newest good backup if the main file is missing or
## broken. Returns false, and changes nothing, if none is good.
func load_run(n: int) -> bool:
	var data := _good_save(n)
	if data.is_empty():
		return false
	slot = n
	# A save made before saves had names has no "name": get() gives the
	# default instead, so old saves still load.
	slot_name = str(data.get("name", ""))
	state = defaults.duplicate(true)
	state.merge(data["state"], true)
	return true


## When the slot was last saved, as "2026-12-05T14:03:00", or "" if the slot
## has no good save.
func saved_at(n: int) -> String:
	return str(_good_save(n).get("saved_at", ""))


## The name the slot was saved with, or "" if it has none: an empty slot, or
## a save from before names.
func name_of(n: int) -> String:
	return str(_good_save(n).get("name", ""))


func has_any_save() -> bool:
	for n in range(1, SLOTS + 1):
		if saved_at(n) != "":
			return true
	return false


# A slot's save: its main file, or if that is missing or broken the newest
# backup that is good, or an empty Dictionary if none is.
func _good_save(n: int) -> Dictionary:
	var data := _read(slot_path(n))
	for backup in BACKUPS:
		if not data.is_empty():
			break
		data = _read(slot_path(n) + backup)
	return data


# Makes room for a new backup: each one moves down a place, oldest first, the
# last dropping out, and the file at `path` becomes the newest.
func _roll_backups(path: String) -> void:
	for i in range(BACKUPS.size() - 1, 0, -1):
		if FileAccess.file_exists(path + BACKUPS[i - 1]):
			DirAccess.rename_absolute(path + BACKUPS[i - 1], path + BACKUPS[i])
	DirAccess.rename_absolute(path, path + BACKUPS[0])


# A save file's contents if it is good: JSON holding a version this game
# knows and a state. A missing or broken file gives an empty Dictionary.
func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return {}
	var data: Dictionary = json.data
	var saved_version: Variant = data.get("version")
	if saved_version is not float or saved_version < 1 or saved_version > version:
		return {}
	if data.get("state") is not Dictionary:
		return {}
	return data
