# SPDX-License-Identifier: MIT
extends Node
## Measures the AI, for the debugger's Monitors tab. Guards and villagers
## tell it how long they spend thinking and when they get a new path; it adds
## that up each physics frame and, once a second, works out what the AI
## monitors show: how many people there are, how many paths they got that
## second, how long thinking took in an average frame and in the busiest
## one, and how many brains ticked in the busiest frame and in the second.

## How long each set of numbers is gathered over, in seconds.
const WINDOW := 1.0

## The numbers for the last WINDOW. Paths found, each second:
var paths_per_second := 0
## The time spent thinking in an average physics frame, and in the busiest
## one, in seconds:
var think_time := 0.0
var think_time_peak := 0.0
## The most villager brains that ticked in one physics frame:
var brains_peak := 0
## Villager brain ticks, each second:
var brains_per_second := 0

# This physics frame so far: microseconds spent thinking, and brain ticks.
var _frame_usec := 0
var _frame_brains := 0
# This WINDOW so far.
var _elapsed := 0.0
var _frames := 0
var _usec := 0
var _peak_usec := 0
var _peak_brains := 0
var _brains := 0
var _paths := 0


func _ready() -> void:
	# Last in each physics frame, after everyone has thought, to add it up.
	process_physics_priority = 100
	# Monitors lists these under the part before the slash, every word with a
	# capital ("Paths Per Second"), which is why the group isn't AI: it would
	# show as "Ai".
	Performance.add_custom_monitor(&"Village/People", _people)
	Performance.add_custom_monitor(&"Village/Paths per second",
			func() -> int: return paths_per_second)
	Performance.add_custom_monitor(&"Village/Thinking per frame",
			func() -> float: return think_time, [], Performance.MONITOR_TYPE_TIME)
	Performance.add_custom_monitor(&"Village/Thinking peak",
			func() -> float: return think_time_peak, [], Performance.MONITOR_TYPE_TIME)
	Performance.add_custom_monitor(&"Village/Brains peak", func() -> int: return brains_peak)
	Performance.add_custom_monitor(&"Village/Brains per second",
			func() -> int: return brains_per_second)


# The monitors go when AiStats does. Left in Performance, they would outlive
# this script, and the game would crash as it quits.
func _exit_tree() -> void:
	for id in Performance.get_custom_monitor_names():
		if String(id).begins_with("Village/"):
			Performance.remove_custom_monitor(id)


## Adds the time a guard spent looking and choosing what to do, in
## microseconds.
func add_thinking(usec: int) -> void:
	_frame_usec += usec


## Counts a villager's brain tick, and the time it took in microseconds.
func add_brain(usec: int) -> void:
	_frame_brains += 1
	_frame_usec += usec


## Counts a new path, found for a guard or a villager.
func add_path() -> void:
	_paths += 1


func _physics_process(delta: float) -> void:
	_frames += 1
	_usec += _frame_usec
	_peak_usec = maxi(_peak_usec, _frame_usec)
	_peak_brains = maxi(_peak_brains, _frame_brains)
	_brains += _frame_brains
	_frame_usec = 0
	_frame_brains = 0
	_elapsed += delta
	if _elapsed >= WINDOW:
		paths_per_second = roundi(_paths / _elapsed)
		think_time = _usec / 1e6 / _frames
		think_time_peak = _peak_usec / 1e6
		brains_peak = _peak_brains
		brains_per_second = roundi(_brains / _elapsed)
		_elapsed = 0.0
		_frames = 0
		_usec = 0
		_peak_usec = 0
		_peak_brains = 0
		_brains = 0
		_paths = 0


# The guards and villagers in the scene tree.
func _people() -> int:
	var tree := get_tree()
	return tree.get_node_count_in_group(&"guards") + tree.get_node_count_in_group(&"villagers")
