# SPDX-License-Identifier: MIT
extends Node
## The records: each minigame's best score, and how many parties a person
## has won. They belong to the players at this computer, not to a save slot:
## they are kept in records.cfg, so New Game in any slot, or a slot saved
## over, leaves them as they are. An autoload, reached as Records.

## Where they are kept: user://records.cfg, or beside a portable build's
## .exe (UserFolder). The tests point it at a file of their own.
var path := UserFolder.path("records.cfg")

# Each minigame's best score, by the minigame's id.
var _best: Dictionary[StringName, int] = {}
# How many parties a person has won.
var _parties_won := 0


func _ready() -> void:
	load_file()


## A minigame's best score, or 0 if it has none yet.
func best(minigame: StringName) -> int:
	return _best.get(minigame, 0)


## Offers a score for a minigame. The first score, or one above the best,
## becomes the new best, saved straight away, and gives true.
func offer(minigame: StringName, score: int) -> bool:
	if _best.has(minigame) and score <= _best[minigame]:
		return false
	_best[minigame] = score
	save_file()
	return true


func parties_won() -> int:
	return _parties_won


## Counts one more party won by a person, saved straight away.
func add_party_won() -> void:
	_parties_won += 1
	save_file()


## Forgets every record, in memory only. The tests start each test from
## here.
func reset() -> void:
	_best.clear()
	_parties_won = 0


## Reads the records from the file, or from its .bak if the file is missing
## or broken. With neither, there are none.
func load_file() -> void:
	reset()
	var config := ConfigFile.new()
	if config.load(path) != OK and config.load(path + ".bak") != OK:
		return
	if config.has_section("best"):
		for id in config.get_section_keys("best"):
			_best[StringName(id)] = int(config.get_value("best", id, 0))
	_parties_won = int(config.get_value("parties", "won", 0))


## Writes the records as the saves are written: to records.cfg.tmp first,
## then renamed over the file, with the good file it replaces kept as
## records.cfg.bak. A crash while writing leaves the old file or its .bak.
func save_file() -> void:
	var config := ConfigFile.new()
	for id in _best:
		config.set_value("best", id, _best[id])
	config.set_value("parties", "won", _parties_won)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if config.save(path + ".tmp") != OK:
		return
	# Only a good file becomes the backup; a broken one is just replaced.
	if ConfigFile.new().load(path) == OK:
		DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.rename_absolute(path + ".tmp", path)
