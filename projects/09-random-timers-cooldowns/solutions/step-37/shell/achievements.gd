# SPDX-License-Identifier: MIT
extends Node
## The player's achievements: the game's list, the counts they follow, and
## which are unlocked. The game adds to a count on the bus, such as
## Events.stat_added.emit(&"crops_harvested", 1); every achievement that
## follows that count and reaches its goal unlocks, once, with a toast. An
## autoload, reached as Achievements.
##
## They belong to the player, not to a save slot: they are kept in
## user://achievements.cfg, so New Game in any slot, or a slot saved over,
## leaves them as they are.

## Emitted once, when an achievement unlocks.
signal unlocked(achievement: AchievementData)

## The game's achievements, in the order the achievements screen lists
## them.
const LIST: Array[AchievementData] = [
	preload("res://data/achievements/first_harvest.tres"),
	preload("res://data/achievements/green_thumb.tres"),
	preload("res://data/achievements/early_bird.tres"),
	preload("res://data/achievements/night_owl.tres"),
	preload("res://data/achievements/treasure_hunter.tres"),
	preload("res://data/achievements/lucky_find.tres"),
	preload("res://data/achievements/good_neighbour.tres"),
	preload("res://data/achievements/egg_collector.tres"),
	preload("res://data/achievements/rainy_day.tres"),
	preload("res://data/achievements/blue_ribbon.tres"),
]
## The fanfare the unlock toast plays.
const FANFARE := preload("res://assets/audio/sfx_achievement.wav")

## Where they are kept. The tests point it at a file of their own.
var path := "user://achievements.cfg"

# How far each count has got, by its name.
var _counts: Dictionary[StringName, int] = {}
# The ids of the achievements unlocked.
var _unlocked: Array[StringName] = []


func _ready() -> void:
	load_file()
	Events.stat_added.connect(add)


## Adds to a count, and unlocks every achievement that follows it and has
## reached its goal. Saved straight away.
func add(stat: StringName, amount := 1) -> void:
	_counts[stat] = _counts.get(stat, 0) + amount
	for achievement in LIST:
		if achievement.stat == stat and not is_unlocked(achievement) \
				and _counts[stat] >= achievement.goal:
			_unlocked.append(achievement.id)
			Toast.show_message("Achievement: " + achievement.title, achievement.icon, FANFARE)
			unlocked.emit(achievement)
	save_file()


func is_unlocked(achievement: AchievementData) -> bool:
	return _unlocked.has(achievement.id)


## How far an achievement has got, 0 to its goal.
func progress(achievement: AchievementData) -> int:
	return mini(_counts.get(achievement.stat, 0), achievement.goal)


## Forgets every count and unlock, in memory only. The tests start each
## test from here.
func reset() -> void:
	_counts.clear()
	_unlocked.clear()


## Reads the counts and the unlocks from the file, or from its .bak if the
## file is missing or broken. With neither, nothing is unlocked.
func load_file() -> void:
	reset()
	var config := ConfigFile.new()
	if config.load(path) != OK and config.load(path + ".bak") != OK:
		return
	if config.has_section("counts"):
		for stat in config.get_section_keys("counts"):
			_counts[StringName(stat)] = int(config.get_value("counts", stat, 0))
	for achievement in LIST:
		if config.get_value("unlocked", achievement.id, false) == true:
			_unlocked.append(achievement.id)


## Writes the counts and the unlocks, as the saves and the options are
## written: to achievements.cfg.tmp first, then renamed over the file, with
## the good file it replaces kept as achievements.cfg.bak. A crash while
## writing leaves the old file or its .bak, never half of one.
func save_file() -> void:
	var config := ConfigFile.new()
	for stat in _counts:
		config.set_value("counts", stat, _counts[stat])
	for id in _unlocked:
		config.set_value("unlocked", id, true)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if config.save(path + ".tmp") != OK:
		return
	# Only a good file becomes the backup; a broken one is just replaced.
	if ConfigFile.new().load(path) == OK:
		DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.rename_absolute(path + ".tmp", path)
